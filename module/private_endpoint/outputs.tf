output "private_endpoint_ids" {
  description = "Private Endpoint IDs keyed by the input map keys."
  value       = { for key, endpoint in azurerm_private_endpoint.pe : key => endpoint.id }
}

output "private_endpoint_dns_zone_ids" {
  description = "Private DNS zone IDs associated with each Private Endpoint."
  value = {
    for key, endpoint in var.private_endpoints : key =>
    endpoint.private_dns_zone_ids != null ? endpoint.private_dns_zone_ids : [azurerm_private_dns_zone.pe_dns[key].id]
  }
}
