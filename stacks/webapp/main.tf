# The webapp stack: a group of resources that is deployed, changed and owned together.
# Teams never edit this file. They provide values (see variables.tf) and pin a version.

resource "azurerm_resource_group" "this" {
  name     = local.names.resource_group
  location = var.location
  tags     = local.required_tags
}

module "network" {
  source = "../../modules/network"

  name                = local.names.vnet
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = var.address_space
  tags                = local.required_tags
}

module "monitoring" {
  source = "../../modules/monitoring"

  log_analytics_name  = local.names.log_analytics
  app_insights_name   = local.names.app_insights
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.required_tags
}

# AVM is a building block inside the stack. The stack pins the version and sets the defaults.
module "key_vault" {
  source  = "Azure/avm-res-keyvault-vault/azurerm"
  version = "0.13.2"

  name      = local.names.key_vault
  location  = var.location
  parent_id = local.rg_id
  tenant_id = local.tenant_id

  sku_name                      = "standard"
  public_network_access_enabled = false
  purge_protection_enabled      = var.key_vault_purge_protection
  network_acls = {
    bypass         = "AzureServices"
    default_action = "Deny"
  }

  diagnostic_settings = {
    to_log_analytics = {
      name                  = "to-log-analytics"
      workspace_resource_id = module.monitoring.log_analytics_workspace_id
    }
  }

  tags = local.required_tags
}

module "storage" {
  source = "../../modules/storage"

  name                       = local.names.storage_account
  location                   = var.location
  resource_group_name        = azurerm_resource_group.this.name
  zone_redundant             = var.enable_zone_redundancy
  log_analytics_workspace_id = module.monitoring.log_analytics_workspace_id
  tags                       = local.required_tags
}

module "app_service" {
  source = "../../modules/app_service"

  plan_name           = local.names.app_service_plan
  app_name            = local.names.app_service
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  sku                 = var.app_sku
  worker_count        = var.instance_count
  zone_redundant      = var.enable_zone_redundancy
  enable_staging_slot = var.enable_staging_slot

  subnet_id                      = module.network.app_subnet_id
  app_insights_connection_string = module.monitoring.app_insights_connection_string
  log_analytics_workspace_id     = module.monitoring.log_analytics_workspace_id

  app_settings = {
    KEY_VAULT_URI        = module.key_vault.uri
    STORAGE_ACCOUNT_NAME = module.storage.name
  }

  tags = local.required_tags
}

# Identity and RBAC: the web app reads Key Vault secrets and blobs, nothing else.
resource "azurerm_role_assignment" "app_key_vault" {
  scope                = module.key_vault.resource_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = module.app_service.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "app_storage" {
  scope                = module.storage.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.app_service.principal_id
  principal_type       = "ServicePrincipal"
}

module "pe_key_vault" {
  count  = var.enable_private_endpoints ? 1 : 0
  source = "../../modules/private_endpoint"

  name                = "pe-${local.names.key_vault}"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.network.private_endpoint_subnet_id
  virtual_network_id  = module.network.vnet_id
  target_resource_id  = module.key_vault.resource_id
  subresource_name    = "vault"
  dns_zone_name       = "privatelink.vaultcore.azure.net"
  tags                = local.required_tags
}

module "pe_storage_blob" {
  count  = var.enable_private_endpoints ? 1 : 0
  source = "../../modules/private_endpoint"

  name                = "pe-${local.names.storage_account}-blob"
  location            = var.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = module.network.private_endpoint_subnet_id
  virtual_network_id  = module.network.vnet_id
  target_resource_id  = module.storage.id
  subresource_name    = "blob"
  dns_zone_name       = "privatelink.blob.core.windows.net"
  tags                = local.required_tags
}

module "front_door" {
  count  = var.enable_front_door_waf ? 1 : 0
  source = "../../modules/front_door"

  profile_name        = local.names.front_door
  endpoint_name       = local.names.front_door_endpoint
  waf_policy_name     = local.names.waf_policy
  resource_group_name = azurerm_resource_group.this.name
  origin_host_name    = module.app_service.default_hostname
  tags                = local.required_tags
}
