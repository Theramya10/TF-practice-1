output "resource_group_ids" {
  description = "Existing resource group IDs keyed by the input map keys."
  value       = { for key, resource_group in data.azurerm_resource_group.rg : key => resource_group.id }
}

output "resource_group_names" {
  description = "Existing resource group names keyed by the input map keys."
  value       = { for key, resource_group in data.azurerm_resource_group.rg : key => resource_group.name }
}
