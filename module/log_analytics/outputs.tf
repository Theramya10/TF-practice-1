output "workspace_ids" {
  description = "Log Analytics workspace IDs keyed by the input map keys."
  value       = { for key, workspace in azurerm_log_analytics_workspace.workspace : key => workspace.id }
}

output "workspace_customer_ids" {
  description = "Log Analytics workspace customer IDs keyed by the input map keys."
  value       = { for key, workspace in azurerm_log_analytics_workspace.workspace : key => workspace.workspace_id }
}
