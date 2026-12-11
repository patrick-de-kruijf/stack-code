output "resource_group_name" {
  description = "Name of the resource group that holds the stack."
  value       = azurerm_resource_group.this.name
}

output "web_app_hostname" {
  description = "Default host name of the web app."
  value       = module.app_service.default_hostname
}

output "key_vault_uri" {
  description = "URI of the Key Vault."
  value       = module.key_vault.uri
}

output "front_door_hostname" {
  description = "Host name of the Front Door endpoint, or null when the switch is off."
  value       = one(module.front_door[*].endpoint_hostname)
}
