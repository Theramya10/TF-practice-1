output "firewall_policy_ids" {
  description = "Azure Firewall Policy IDs keyed by the input map keys."
  value       = { for key, policy in azurerm_firewall_policy.policy : key => policy.id }
}

output "rule_collection_group_ids" {
  description = "Firewall Policy rule collection group IDs keyed by the input map keys."
  value       = { for key, group in azurerm_firewall_policy_rule_collection_group.group : key => group.id }
}
