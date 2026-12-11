# AGENTS.md: stack-code

This repository is the **central code** of the platform team. It describes *how* a group of
Azure resources is built. Teams describe *what* they want in their own configuration
repositories (`stack-config1`, `stack-config2`, ...) and pin a version of this repository.
Read this file before you change anything.

## How we work

- Code and config are separate. This repository has no team values; config repositories have no `.tf` files.
- Teams never add resources in config. If it needs new Terraform, it is a code change here.
- Teams pin a version (a tag), never `main`.
- Differences between teams are values or switches, never a fork of the code.
- Opinions live in code (naming, TLS, no public access, diagnostics, identity, required tags). Choices live in config (workload, environment, region, SKU, address ranges, switches).

## Rules for every change

- New variable: add a default, and add it to `schemas/webapp.schema.json`.
- New feature: a switch that defaults to **off**, so teams that did not ask see no change.
- Refactor: add a `moved` block so no team plans a destroy.
- Changed a default, renamed or removed a variable: that is a **major** version. Write `docs/upgrade-guides/vN.0.md` first.
- `for_each` keys change: add a migration flag that keeps the old keys by default.
- Pin module versions (AVM or otherwise) inside the stack. A breaking module change is absorbed in a stack release; teams must not see it in their config.
- Do not edit an existing file in `tests/sample-configs/`. Add a new sample instead.

## Versions and branches

- `main` is the next minor or major. The merge message decides the version: `+semver: major`, `+semver: minor` or `+semver: patch` (the pull request title or description must contain one).
- Tag `vX.Y.0` on `main`, then cut `release/X.Y`. Fixes land on `main` first, then are cherry-picked (`git cherry-pick -x`) to every supported `release/X.Y` branch and tagged `vX.Y.Z`. No features on release branches.
- Support window: the current major plus the two latest minors of the previous major. Close older release branches on purpose.

## Before you finish

- `terraform fmt -recursive`, then `terraform validate` in `stacks/webapp`.
- `python -m unittest discover -s tests`.
- Plan against the sample configs. Unchanged configs: no diff. A diff is only acceptable in a major version.
- Write the release notes (`CHANGELOG.md`) and, for a major version, the upgrade guide.
