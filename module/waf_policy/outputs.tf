output "waf_policy_ids" {
  description = "Web Application Firewall policy IDs keyed by the input map keys."
  value       = { for key, policy in azurerm_web_application_firewall_policy.policy : key => policy.id }
}
