# Providers live in the stack, never in a team configuration.
# Authentication comes from the environment (ARM_* variables / OIDC in the pipeline, az login locally).
provider "azurerm" {
  features {}

  storage_use_azuread = true
}
