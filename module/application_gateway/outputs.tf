output "application_gateway_ids" {
  description = "Application Gateway IDs keyed by the input map keys."
  value       = { for key, gateway in azurerm_application_gateway.gateway : key => gateway.id }
}

output "application_gateway_identity_ids" {
  description = "Application Gateway identity IDs keyed by the input map keys."
  value       = { for key, gateway in azurerm_application_gateway.gateway : key => try(gateway.identity[0].identity_ids, []) }
}
