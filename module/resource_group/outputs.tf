output "resource_group_ids" {
  description = "Resource Group IDs keyed by the input map keys."
  value       = { for key, resource_group in azurerm_resource_group.resource_group : key => resource_group.id }
}

output "resource_group_names" {
  description = "Resource Group names keyed by the input map keys."
  value       = { for key, resource_group in azurerm_resource_group.resource_group : key => resource_group.name }
}
