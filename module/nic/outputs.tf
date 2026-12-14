output "nic_ids" {
  description = "Network interface IDs keyed by the input map keys."
  value       = { for key, nic in azurerm_network_interface.nic : key => nic.id }
}

output "nic_private_ip_addresses" {
  description = "Primary private IP addresses keyed by the input map keys."
  value       = { for key, nic in azurerm_network_interface.nic : key => nic.private_ip_address }
}
