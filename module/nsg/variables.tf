variable "nsg" {
  description = "Network security groups and their ordered security rules."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    security_rules = optional(map(object({
      name                                       = string
      priority                                   = number
      direction                                  = string
      access                                     = string
      protocol                                   = string
      source_port_range                          = optional(string)
      source_port_ranges                         = optional(list(string))
      destination_port_range                     = optional(string)
      destination_port_ranges                    = optional(list(string))
      source_address_prefix                      = optional(string)
      source_address_prefixes                    = optional(list(string))
      source_application_security_group_ids      = optional(list(string))
      destination_address_prefix                 = optional(string)
      destination_address_prefixes               = optional(list(string))
      destination_application_security_group_ids = optional(list(string))
      description                                = optional(string)
    })), {})
    tags = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for security_group in values(var.nsg) :
      length(distinct([for rule in values(security_group.security_rules) : rule.priority])) == length(security_group.security_rules)
    ])
    error_message = "Security rule priorities must be unique within each network security group."
  }

  validation {
    condition = alltrue(flatten([
      for security_group in values(var.nsg) : [
        for rule in values(security_group.security_rules) : rule.priority >= 100 && rule.priority <= 4096
      ]
    ]))
    error_message = "Security rule priorities must be between 100 and 4096."
  }

  validation {
    condition = alltrue(flatten([
      for security_group in values(var.nsg) : [
        for rule in values(security_group.security_rules) :
        contains(["Inbound", "Outbound"], rule.direction) &&
        contains(["Allow", "Deny"], rule.access) &&
        contains(["*", "Tcp", "Udp", "Icmp", "Esp", "Ah"], rule.protocol) &&
        (rule.source_port_range != null) != (rule.source_port_ranges != null) &&
        (rule.destination_port_range != null) != (rule.destination_port_ranges != null)
      ]
    ]))
    error_message = "Each NSG rule must use valid direction, access, and protocol values, and exactly one source and destination port range form."
  }
}
