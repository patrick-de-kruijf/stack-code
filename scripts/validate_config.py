#!/usr/bin/env python3
"""Validate stack configuration files against a stack's JSON schema.

Teams write plain .tfvars files. This script reads the small subset of HCL that a
configuration file may use (attributes, strings, numbers, booleans, lists and one
level of maps) and checks it against schemas/<stack>.schema.json before any plan runs.

    validate_config.py --schema schemas/webapp.schema.json dev/webapp.tfvars prd/webapp.tfvars
"""
import argparse
import json
import re
import sys
from pathlib import Path

try:
    from jsonschema import Draft202012Validator
except ImportError:  # pragma: no cover
    sys.exit("jsonschema is not installed: pip install jsonschema")

class ConfigError(Exception):
    pass

TOKEN = re.compile(
    r"""[ \t\r]*(?:
        (?P<nl>\n)
      | (?P<str>"(?:[^"\\]|\\.)*")
      | (?P<num>-?\d+(?:\.\d+)?)
      | (?P<id>[A-Za-z_][\w\-]*)
      | (?P<sym>[={}\[\],:])
    )""",
    re.VERBOSE,
)

def strip_comments(text):
    out, in_str, i = [], False, 0
    while i < len(text):
        c = text[i]
        if in_str:
            out.append(c)
            if c == "\\" and i + 1 < len(text):
                out.append(text[i + 1])
                i += 1
            elif c == '"':
                in_str = False
        elif c == '"':
            in_str = True
            out.append(c)
        elif c == "#" or text.startswith("//", i):
            while i < len(text) and text[i] != "\n":
                i += 1
            continue
        else:
            out.append(c)
        i += 1
    return "".join(out)

def tokenize(text):
    text = strip_comments(text).strip() + "\n"
    pos, tokens = 0, []
    while pos < len(text):
        m = TOKEN.match(text, pos)
        if not m:
            line = text.count("\n", 0, pos) + 1
            raise ConfigError(f"line {line}: unsupported syntax near {text[pos:pos + 20]!r}")
        pos = m.end()
        tokens.append((m.lastgroup, m.group(m.lastgroup)))
    return tokens

class Parser:
    def __init__(self, tokens):
        self.t, self.i = tokens, 0

    def peek(self):
        return self.t[self.i] if self.i < len(self.t) else (None, None)

    def skip_separators(self):
        while self.peek()[0] == "nl" or self.peek() == ("sym", ","):
            self.i += 1

    def body(self, closer=None):
        result = {}
        while True:
            self.skip_separators()
            kind, val = self.peek()
            if kind is None:
                if closer:
                    raise ConfigError(f"missing closing {closer!r}")
                return result
            if kind == "sym" and val == closer:
                self.i += 1
                return result
            if kind not in ("id", "str"):
                raise ConfigError(f"unexpected {val!r}, expected an attribute name")
            key = val if kind == "id" else json.loads(val)
            self.i += 1
            if self.peek() not in (("sym", "="), ("sym", ":")):
                raise ConfigError(f"expected '=' after {key!r}")
            self.i += 1
            if key in result:
                raise ConfigError(f"{key!r} is set twice")
            result[key] = self.value()

    def value(self):
        kind, val = self.peek()
        self.i += 1
        if kind == "str":
            if "${" in val:
                raise ConfigError("string interpolation is not allowed in a configuration file")
            return json.loads(val)
        if kind == "num":
            return float(val) if "." in val else int(val)
        if kind == "id" and val in ("true", "false", "null"):
            return {"true": True, "false": False, "null": None}[val]
        if kind == "sym" and val == "[":
            items = []
            while True:
                self.skip_separators()
                if self.peek() == ("sym", "]"):
                    self.i += 1
                    return items
                items.append(self.value())
        if kind == "sym" and val == "{":
            return self.body("}")
        raise ConfigError(f"expressions are not allowed in a configuration file (found {val!r})")

def load_config(path):
    text = Path(path).read_text(encoding="utf-8")
    if str(path).endswith(".json"):
        return json.loads(text)
    return Parser(tokenize(text)).body()

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--schema", required=True, help="path to the JSON schema of the stack")
    ap.add_argument("--print-json", action="store_true", help="print the parsed configuration as JSON")
    ap.add_argument("configs", nargs="+")
    args = ap.parse_args()

    validator = Draft202012Validator(json.loads(Path(args.schema).read_text(encoding="utf-8")))
    failed = 0
    for path in args.configs:
        try:
            config = load_config(path)
        except (ConfigError, json.JSONDecodeError) as exc:
            print(f"FAIL {path}: {exc}")
            failed += 1
            continue
        if args.print_json:
            print(json.dumps(config, indent=2))
        errors = sorted(validator.iter_errors(config), key=lambda e: list(e.path))
        if errors:
            failed += 1
            print(f"FAIL {path}")
            for err in errors:
                where = ".".join(str(p) for p in err.path) or "(root)"
                print(f"  - {where}: {err.message}")
        else:
            print(f"ok   {path}")
    return 1 if failed else 0

if __name__ == "__main__":
    sys.exit(main())
