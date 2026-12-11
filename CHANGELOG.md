# Changelog

Every release says what changed, whether anything is needed from a team, and which versions
it applies to. Teams read this before they bump their pin.

## 2.0.0 (breaking)

Read the [upgrade guide](docs/upgrade-guides/v2.0.md) first.

- **Breaking:** `instance_count` is renamed to `worker_count`.
- **Breaking:** `key_vault_purge_protection` now defaults to `true`. Purge protection cannot be turned off again.
- Subnets in the network module are now one `for_each`. A `moved` block keeps this a no-op.
- Includes the blob soft delete fix that was released as 1.4.1 and 1.3.1.

## 1.4.0

- New switch `enable_staging_slot` (default `false`). Needs a Standard or Premium SKU.

## 1.3.0

- New switch `enable_front_door_waf` (default `false`): Azure Front Door Standard with a WAF policy and a rate limit rule.

## 1.2.0

- New switch `enable_zone_redundancy` (default `false`): zone balanced App Service plan and ZRS storage. Needs Premium v3 and at least two instances.

## 1.1.0

- New switch `enable_private_endpoints` (default `false`): private endpoints and private DNS for Key Vault and the storage account.

## 1.0.0

- First release of the `webapp` stack: resource group, virtual network, Log Analytics and Application Insights, Key Vault (AVM 0.13.2), storage account, App Service plan and web app, identity and RBAC.
- Reusable deploy workflow, pull request checks, release workflow, sample configurations.
