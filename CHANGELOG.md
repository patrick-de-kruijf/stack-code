# Changelog

Every release says what changed, whether anything is needed from a team, and which versions
it applies to. Teams read this before they bump their pin.

## 1.1.0

- New switch `enable_private_endpoints` (default `false`): private endpoints and private DNS for Key Vault and the storage account.

## 1.0.0

- First release of the `webapp` stack: resource group, virtual network, Log Analytics and Application Insights, Key Vault (AVM 0.13.2), storage account, App Service plan and web app, identity and RBAC.
- Reusable deploy workflow, pull request checks, release workflow, sample configurations.
