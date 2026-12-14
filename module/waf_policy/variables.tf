variable "waf_policy" {
  description = "Application Gateway WAF policies keyed by stable map keys."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    enabled             = optional(bool, true)
    mode                = optional(string, "Prevention")
    rule_set_version    = optional(string, "3.2")
    tags                = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for policy in values(var.waf_policy) :
      contains(["Detection", "Prevention"], policy.mode)
    ])
    error_message = "WAF policy mode must be Detection or Prevention."
  }
}
