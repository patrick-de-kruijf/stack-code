# stack-code

The central code repository from the talk **Scaling Infrastructure as Code: Separating
Configuration from Code**. It holds the *how*: a web app stack that the platform team
writes once, tests, versions and releases. Teams only bring the *what*.

The [presentation slides](Scaling%20Infrastructure%20as%20Code%20-%20Session%20at%20CloudBrew%202026.pdf) are available as a PDF.

| Repository | Role |
| --- | --- |
| **stack-code** (this repository) | modules, the `webapp` stack, a schema for the configuration, a reusable deploy workflow, tests |
| [stack-config1](https://github.com/patrick-de-kruijf/stack-config1) | a team (think `team-a`): `dev` and `prd` in West Europe |
| [stack-config2](https://github.com/patrick-de-kruijf/stack-config2) | a customer (think `customer-x`): `prd` in Sweden Central, zone redundant |

Both configuration repositories deploy **this** code. They differ only in values and in the version they pin.

## The stack

```
webapp stack
├─ resource group, virtual network (app subnet + private endpoint subnet)
├─ Log Analytics + Application Insights
├─ Key Vault          (Azure Verified Module, pinned inside the stack)
├─ storage account
├─ App Service plan + Linux web app (+ staging slot)
├─ identity and RBAC  (the web app reads Key Vault secrets and blobs)
└─ switches, all off by default
   ├─ enable_private_endpoints   Key Vault and storage behind private endpoints
   ├─ enable_zone_redundancy     plan and storage over availability zones
   ├─ enable_front_door_waf      Azure Front Door with a WAF policy
   └─ enable_staging_slot        staging deployment slot
```

Cheap to try: the whole stack with `app_sku = "B1"` and every switch off costs roughly 15 USD
per month and can be destroyed when you are done. Private endpoints, zone redundancy, Premium v3
SKUs and Front Door are what make it expensive, which is exactly why they are switches.

## Layout

```
stack-code/
├─ modules/            building blocks of our own
│  ├─ network/  monitoring/  storage/  app_service/
│  └─ private_endpoint/  front_door/
├─ stacks/webapp/      the stack: composes the modules and AVM Key Vault, owns naming and defaults
├─ schemas/            JSON schema of what a team may write
├─ scripts/            validate_config.py, next-version.ps1, backfill-releases.ps1
├─ tests/              sample configurations (never edited) and schema tests
├─ docs/upgrade-guides/
└─ .github/workflows/
   ├─ deploy-stack.yaml   reusable: validate, plan, approve, apply the saved plan
   ├─ pr.yaml             fmt, validate, tests, plan against the sample configs
   └─ release.yaml        version from the merge, test tenant, tag, release, release branch
```

GitHub only runs reusable workflows from `.github/workflows`, so the pipeline template that
the talk shows as `pipelines/deploy-stack.yaml` lives there.

Scripts and workflow steps are PowerShell 7 (`pwsh`), so they run the same on Windows, macOS, Linux
and GitHub-hosted runners. `scripts/validate_config.py` needs Python 3 and `jsonschema`.

## How a team uses it

A team repository contains one values file per environment and a tiny workflow:

```yaml
jobs:
  prd:
    uses: patrick-de-kruijf/stack-code/.github/workflows/deploy-stack.yaml@vX.Y.Z
    with:
      stack: webapp
      environment: prd
      stack_version: vX.Y.Z
    secrets: inherit
```

Upgrading is one line: bump the version, plan, read, apply.

## Releases

| Line | Branch | Tags |
| --- | --- | --- |
| 2.x | `main`, `release/2.0` | `v2.0.0` |
| 1.4 | `release/1.4` | `v1.4.0`, `v1.4.1` |
| 1.3 | `release/1.3` | `v1.3.0`, `v1.3.1` |
| 1.0 to 1.2 | closed (out of the support window) | `v1.0.0`, `v1.1.0`, `v1.2.0` |

- Minor releases are compatible: new features are switches that default to off, new variables have defaults.
- `v1.3.1` and `v1.4.1` are the same fix (blob soft delete), cherry-picked from `main`.
- `v2.0.0` is breaking and comes with an [upgrade guide](docs/upgrade-guides/v2.0.md).
- See [CHANGELOG.md](CHANGELOG.md).

## Setting this up for real

The repositories are written to be read in a talk, and to run. To deploy:

1. Create a storage account and container for Terraform state, and a service principal or
   managed identity with federated credentials for this repository and every config repository.
   Give it Contributor and User Access Administrator (or Role Based Access Control Administrator) on the subscription,
   and Storage Blob Data Contributor on the state container.
2. In each repository set the secrets `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`
   and the variables `TFSTATE_RESOURCE_GROUP`, `TFSTATE_STORAGE_ACCOUNT`, `TFSTATE_CONTAINER`.
3. Create the GitHub environments `dev` and `prd`; add required reviewers to `prd`.
   The federated credential subjects are `repo:<owner>/<repo>:environment:<env>` (apply)
   and `repo:<owner>/<repo>:ref:refs/heads/main` (plan).
4. In this repository set the variable `AZURE_TEST_ENABLED=true` to switch on the test tenant jobs
   (plan against the samples on pull requests, deploy `team-a-dev` on releases).
5. Run `terraform providers lock` in `stacks/webapp` once and commit `.terraform.lock.hcl`.

`scripts/backfill-releases.ps1` (PowerShell 7) creates a GitHub Release for every tag.
