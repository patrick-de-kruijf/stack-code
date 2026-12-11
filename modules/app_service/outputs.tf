output "principal_id" {
  description = "Object ID of the system-assigned managed identity of the web app."
  value       = azurerm_linux_web_app.this.identity[0].principal_id
}

output "default_hostname" {
  value = azurerm_linux_web_app.this.default_hostname
}

output "id" {
  value = azurerm_linux_web_app.this.id
}
