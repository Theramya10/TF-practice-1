output "bastion_ids" {
  description = "Bastion host IDs keyed by the input map keys."
  value       = { for key, bastion in azurerm_bastion_host.bastion : key => bastion.id }
}

output "public_ip_ids" {
  description = "Bastion public IP IDs keyed by the input map keys."
  value       = { for key, public_ip in azurerm_public_ip.bastion : key => public_ip.id }
}
