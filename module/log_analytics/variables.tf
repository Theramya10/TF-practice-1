variable "log_analytics" {
  description = "Log Analytics workspaces keyed by stable map keys."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku                 = optional(string, "PerGB2018")
    retention_in_days   = optional(number, 90)
    daily_quota_gb      = optional(number, -1)
    tags                = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for workspace in values(var.log_analytics) :
      workspace.retention_in_days >= 30 && workspace.retention_in_days <= 730
    ])
    error_message = "Log Analytics retention_in_days must be between 30 and 730."
  }
}
