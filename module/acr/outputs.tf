output "acr_ids" {
  description = "Azure Container Registry IDs keyed by the input map keys."
  value       = { for key, acr in azurerm_container_registry.acr : key => acr.id }
}

output "acr_login_servers" {
  description = "Azure Container Registry login servers keyed by the input map keys."
  value       = { for key, acr in azurerm_container_registry.acr : key => acr.login_server }
}
