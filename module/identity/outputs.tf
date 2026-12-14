output "identity_ids" {
  description = "Managed identity resource IDs keyed by the input map keys."
  value       = { for key, identity in azurerm_user_assigned_identity.identity : key => identity.id }
}

output "identity_principal_ids" {
  description = "Managed identity principal IDs keyed by the input map keys."
  value       = { for key, identity in azurerm_user_assigned_identity.identity : key => identity.principal_id }
}

output "identity_client_ids" {
  description = "Managed identity client IDs keyed by the input map keys."
  value       = { for key, identity in azurerm_user_assigned_identity.identity : key => identity.client_id }
}
