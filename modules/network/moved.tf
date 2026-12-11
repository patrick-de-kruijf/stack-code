# Refactor without a destroy: the two separate subnet resources became one for_each.
moved {
  from = azurerm_subnet.app
  to   = azurerm_subnet.this["app"]
}

moved {
  from = azurerm_subnet.private_endpoints
  to   = azurerm_subnet.this["pe"]
}
