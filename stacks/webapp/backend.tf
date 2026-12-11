# Partial backend configuration: the reusable deploy workflow passes the storage account and
# a key of <config repo>/<stack>/<environment>.tfstate, so every stack and environment
# gets its own small state file.
terraform {
  backend "azurerm" {
    use_azuread_auth = true
  }
}
