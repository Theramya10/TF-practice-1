output "keyvault_ids" {
  description = "Key Vault IDs keyed by the input map keys."
  value       = { for key, keyvault in azurerm_key_vault.keyvault : key => keyvault.id }
}

output "keyvault_uris" {
  description = "Key Vault URIs keyed by the input map keys."
  value       = { for key, keyvault in azurerm_key_vault.keyvault : key => keyvault.vault_uri }
}
