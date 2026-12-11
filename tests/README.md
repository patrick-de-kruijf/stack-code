# Tests

| What | How | Where it runs |
| --- | --- | --- |
| Formatting and `terraform validate` | `terraform fmt -check -recursive`, `terraform init -backend=false && terraform validate` | every pull request |
| Schema of the configuration | `python -m unittest discover -s tests` | every pull request |
| Sample configurations are valid | `scripts/validate_config.py` on `tests/sample-configs/*.tfvars` | every pull request |
| **Unchanged sample configs plan clean** | `terraform plan -detailed-exitcode` per sample, against the state of the previous release | every pull request, when a test tenant is connected |
| Deploy to a test tenant | reusable deploy workflow with `team-a-dev` | every release, when a test tenant is connected |

## Sample configurations

The files in `sample-configs/` are the contract with every team. They are only ever
changed by adding a new one, never by editing an existing one, because the pull request
pipeline plans the stack against them and expects **no changes**:

| Sample | Looks like | Costs |
| --- | --- | --- |
| `team-a-dev` | a small dev environment | cheap (B1) |
| `team-a-prd` | production with private endpoints | expensive (3 x P1v3) |
| `edge-prd` | Front Door with WAF | medium |
| `customer-x-prd` | zone redundant, other region | expensive (3 x P2v3) |

The repository variable `SAMPLE_CONFIGS` decides which samples are kept running in the
test tenant, for example `["team-a-dev","edge-prd"]`. It defaults to `["team-a-dev"]`.
