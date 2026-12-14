output "firewall_ids" {
  description = "Azure Firewall IDs keyed by the input map keys."
  value       = { for key, firewall in azurerm_firewall.firewall : key => firewall.id }
}

output "firewall_private_ip_addresses" {
  description = "Azure Firewall private IP addresses keyed by the input map keys."
  value       = { for key, firewall in azurerm_firewall.firewall : key => firewall.ip_configuration[0].private_ip_address }
}
