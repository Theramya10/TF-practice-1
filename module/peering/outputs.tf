output "vnet_peering_ids" {
  description = "Virtual network peering IDs keyed by the input map keys."
  value       = { for key, peering in azurerm_virtual_network_peering.peering : key => peering.id }
}
