variable "diagnostic_settings" {
  description = "Diagnostic settings keyed by stable map keys. At least one destination is required."
  type = map(object({
    name                           = string
    target_resource_id             = string
    log_analytics_workspace_id     = optional(string)
    storage_account_id             = optional(string)
    eventhub_authorization_rule_id = optional(string)
    eventhub_name                  = optional(string)
    log_analytics_destination_type = optional(string, "Dedicated")
    log_categories                 = optional(set(string), [])
    metric_categories              = optional(set(string), [])
  }))

  validation {
    condition = alltrue([
      for setting in values(var.diagnostic_settings) :
      setting.log_analytics_workspace_id != null ||
      setting.storage_account_id != null ||
      setting.eventhub_authorization_rule_id != null
    ])
    error_message = "Each diagnostic setting must configure at least one destination."
  }

  validation {
    condition = alltrue([
      for setting in values(var.diagnostic_settings) :
      contains(["Dedicated", "AzureDiagnostics"], setting.log_analytics_destination_type)
    ])
    error_message = "log_analytics_destination_type must be Dedicated or AzureDiagnostics."
  }
}
