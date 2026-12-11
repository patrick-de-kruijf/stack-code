data "azurerm_client_config" "current" {}

locals {
  name_base = "${var.workload}-${var.environment}"

  # Short hash to make globally unique names (Key Vault, storage, web app) deterministic.
  suffix = substr(sha1("${data.azurerm_client_config.current.subscription_id}/${var.workload}/${var.environment}"), 0, 4)

  tenant_id = lower(data.azurerm_client_config.current.tenant_id)
  rg_id     = azurerm_resource_group.this.id

  # Naming is an opinion: it lives here, not in team configuration.
  names = {
    resource_group      = "rg-${local.name_base}"
    vnet                = "vnet-${local.name_base}"
    log_analytics       = "log-${local.name_base}"
    app_insights        = "appi-${local.name_base}"
    app_service_plan    = "asp-${local.name_base}"
    app_service         = "app-${local.name_base}-${local.suffix}"
    key_vault           = "kv-${local.name_base}-${local.suffix}"
    storage_account     = "st${var.workload}${var.environment}${local.suffix}"
    front_door          = "afd-${local.name_base}"
    front_door_endpoint = "fde-${local.name_base}-${local.suffix}"
    waf_policy          = "waf${var.workload}${var.environment}"
  }

  required_tags = merge(var.tags, {
    workload     = var.workload
    environment  = var.environment
    stack        = "webapp"
    "managed-by" = "terraform"
  })
}
