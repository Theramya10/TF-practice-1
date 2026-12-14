output "diagnostic_setting_ids" {
  description = "Diagnostic setting IDs keyed by the input map keys."
  value       = { for key, setting in azurerm_monitor_diagnostic_setting.setting : key => setting.id }
}
