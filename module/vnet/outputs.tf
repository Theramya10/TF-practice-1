output "vnet_ids" {
  description = "Virtual network IDs keyed by the input map keys."
  value       = { for key, vnet in azurerm_virtual_network.vnet : key => vnet.id }
}

output "vnet_names" {
  description = "Virtual network names keyed by the input map keys."
  value       = { for key, vnet in azurerm_virtual_network.vnet : key => vnet.name }
}
