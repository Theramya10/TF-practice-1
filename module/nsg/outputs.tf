output "nsg_ids" {
  description = "Network security group IDs keyed by the input map keys."
  value       = { for key, nsg in azurerm_network_security_group.nsg : key => nsg.id }
}
