output "network_security_group_association_ids" {
  description = "Subnet network security group association IDs keyed by the input map keys."
  value       = { for key, association in azurerm_subnet_network_security_group_association.subnet : key => association.id }
}

output "route_table_association_ids" {
  description = "Subnet route table association IDs keyed by the input map keys."
  value       = { for key, association in azurerm_subnet_route_table_association.subnet : key => association.id }
}
