"""Tests for the configuration schema. Run with: python -m unittest discover -s tests"""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SCRIPT = ROOT / "scripts" / "validate_config.py"
SCHEMA = ROOT / "schemas" / "webapp.schema.json"
SAMPLES = sorted((ROOT / "tests" / "sample-configs").glob("*.tfvars"))

VALID = """
workload    = "shop"
environment = "dev"
location    = "westeurope"
tags = {
  owner      = "team-a"
  costcentre = "cc-4711"
}
"""

def validate(text, suffix=".tfvars"):
    with tempfile.NamedTemporaryFile("w", suffix=suffix, delete=False) as f:
        f.write(text)
    proc = subprocess.run(
        [sys.executable, str(SCRIPT), "--schema", str(SCHEMA), f.name],
        capture_output=True,
        text=True,
    )
    Path(f.name).unlink()
    return proc.returncode, proc.stdout

class SampleConfigs(unittest.TestCase):
    def test_there_are_samples(self):
        self.assertGreaterEqual(len(SAMPLES), 2)

    def test_every_sample_is_valid(self):
        for sample in SAMPLES:
            with self.subTest(sample=sample.name):
                proc = subprocess.run(
                    [sys.executable, str(SCRIPT), "--schema", str(SCHEMA), str(sample)],
                    capture_output=True,
                    text=True,
                )
                self.assertEqual(proc.returncode, 0, proc.stdout)

class BadConfigs(unittest.TestCase):
    def test_minimal_config_is_valid(self):
        code, out = validate(VALID)
        self.assertEqual(code, 0, out)

    def test_unknown_attribute_is_rejected(self):
        # A typo would otherwise be a silent warning in Terraform.
        code, out = validate(VALID + 'app_skuu = "P1v3"\n')
        self.assertEqual(code, 1)
        self.assertIn("app_skuu", out)

    def test_resources_are_not_configuration(self):
        code, out = validate(VALID + 'resource "azurerm_storage_account" "x" {}\n')
        self.assertEqual(code, 1)

    def test_unsupported_region_is_rejected(self):
        code, out = validate(VALID.replace("westeurope", "eastus"))
        self.assertEqual(code, 1)
        self.assertIn("location", out)

    def test_owner_tag_is_required(self):
        code, out = validate(VALID.replace('  owner      = "team-a"\n', ""))
        self.assertEqual(code, 1)
        self.assertIn("owner", out)

    def test_expressions_are_rejected(self):
        code, out = validate(VALID + "app_sku = var.sku\n")
        self.assertEqual(code, 1)

    def test_json_format_works_too(self):
        config = {
            "workload": "shop",
            "environment": "dev",
            "location": "westeurope",
            "tags": {"owner": "team-a", "costcentre": "cc-4711"},
        }
        code, out = validate(json.dumps(config), suffix=".tfvars.json")
        self.assertEqual(code, 0, out)

    def test_renamed_attribute_is_caught(self):
        # v2.0.0 renamed instance_count to worker_count. Terraform only warns about
        # undeclared variables in a tfvars file; the schema stops the pipeline.
        code, out = validate(VALID + "instance_count = 2\n")
        self.assertEqual(code, 1)
        self.assertIn("instance_count", out)

    def test_new_attribute_name_is_accepted(self):
        code, out = validate(VALID + "worker_count = 2\n")
        self.assertEqual(code, 0, out)

if __name__ == "__main__":
    unittest.main()
