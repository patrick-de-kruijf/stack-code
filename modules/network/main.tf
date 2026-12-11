resource "azurerm_virtual_network" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  tags                = var.tags
}

locals {
  # One /24 for regional VNet integration of the web app, one /24 for private endpoints.
  subnets = {
    app = { index = 0, delegated = true }
    pe  = { index = 1, delegated = false }
  }
}

resource "azurerm_subnet" "this" {
  for_each = local.subnets

  name                              = "snet-${each.key}"
  resource_group_name               = var.resource_group_name
  virtual_network_name              = azurerm_virtual_network.this.name
  address_prefixes                  = [cidrsubnet(var.address_space[0], 2, each.value.index)]
  private_endpoint_network_policies = "Disabled"

  dynamic "delegation" {
    for_each = each.value.delegated ? [1] : []

    content {
      name = "web"

      service_delegation {
        name    = "Microsoft.Web/serverFarms"
        actions = ["Microsoft.Network/virtualNetworks/subnets/action"]
      }
    }
  }
}
