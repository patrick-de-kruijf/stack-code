# Changelog

Every release says what changed, whether anything is needed from a team, and which versions
it applies to. Teams read this before they bump their pin.

## 1.4.1

- Fix: blob and container soft delete (7 days) on the storage account. Cherry-picked from main.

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
