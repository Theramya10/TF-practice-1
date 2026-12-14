output "public_ip_ids" {
  description = "Public IP resource IDs keyed by the input map keys."
  value       = { for key, public_ip in azurerm_public_ip.public_ip : key => public_ip.id }
}

output "public_ip_addresses" {
  description = "Public IP addresses keyed by the input map keys."
  value       = { for key, public_ip in azurerm_public_ip.public_ip : key => public_ip.ip_address }
}

output "public_ip_fqdns" {
  description = "Public IP DNS names keyed by the input map keys."
  value       = { for key, public_ip in azurerm_public_ip.public_ip : key => public_ip.fqdn }
}
