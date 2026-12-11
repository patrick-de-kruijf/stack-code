resource "azurerm_service_plan" "this" {
  name                = var.plan_name
  location            = var.location
  resource_group_name = var.resource_group_name

  os_type                = "Linux"
  sku_name               = var.sku
  worker_count           = var.worker_count
  zone_balancing_enabled = var.zone_redundant

  lifecycle {
    precondition {
      condition     = !var.zone_redundant || (can(regex("^P[0-9]v3$", var.sku)) && var.worker_count >= 2)
      error_message = "Zone redundancy needs a Premium v3 SKU (P0v3 to P3v3) and at least two instances."
    }
  }

  tags = var.tags
}

locals {
  app_settings = merge(
    { APPLICATIONINSIGHTS_CONNECTION_STRING = var.app_insights_connection_string },
    var.app_settings,
  )
}

resource "azurerm_linux_web_app" "this" {
  name                = var.app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = azurerm_service_plan.this.id

  https_only                = true
  virtual_network_subnet_id = var.subnet_id
  app_settings              = local.app_settings

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on              = true
    ftps_state             = "Disabled"
    http2_enabled          = true
    minimum_tls_version    = "1.2"
    vnet_route_all_enabled = true

    application_stack {
      node_version = "22-lts"
    }
  }

  tags = var.tags
}

resource "azurerm_linux_web_app_slot" "staging" {
  count = var.enable_staging_slot ? 1 : 0

  name           = "staging"
  app_service_id = azurerm_linux_web_app.this.id

  https_only                = true
  virtual_network_subnet_id = var.subnet_id
  app_settings              = local.app_settings

  identity {
    type = "SystemAssigned"
  }

  site_config {
    always_on              = true
    ftps_state             = "Disabled"
    http2_enabled          = true
    minimum_tls_version    = "1.2"
    vnet_route_all_enabled = true

    application_stack {
      node_version = "22-lts"
    }
  }

  lifecycle {
    precondition {
      condition     = can(regex("^[SP]", var.sku))
      error_message = "Deployment slots need a Standard or Premium SKU."
    }
  }

  tags = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "web_app" {
  name                       = "to-log-analytics"
  target_resource_id         = azurerm_linux_web_app.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = ["AppServiceHTTPLogs", "AppServiceConsoleLogs", "AppServiceAppLogs", "AppServiceAuditLogs"]

    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
