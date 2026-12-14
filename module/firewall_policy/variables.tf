variable "firewall_policies" {
  description = "Azure Firewall Policies keyed by stable map keys."
  type = map(object({
    name                     = string
    location                 = string
    resource_group_name      = string
    sku                      = optional(string, "Standard")
    threat_intelligence_mode = optional(string, "Alert")
    tags                     = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for policy in values(var.firewall_policies) :
      contains(["Basic", "Standard", "Premium"], policy.sku) &&
      contains(["Alert", "Deny", "Off"], policy.threat_intelligence_mode)
    ])
    error_message = "Firewall Policies must use a supported SKU and threat intelligence mode."
  }
}

variable "rule_collection_groups" {
  description = "Firewall Policy rule collection groups keyed by stable map keys."
  type = map(object({
    firewall_policy_key = string
    name                = string
    priority            = number
    network_rule_collections = map(object({
      name     = string
      priority = number
      action   = string
      rules = map(object({
        name                  = string
        protocols             = list(string)
        source_addresses      = list(string)
        destination_addresses = list(string)
        destination_ports     = list(string)
      }))
    }))
  }))

  validation {
    condition = alltrue([
      for group in values(var.rule_collection_groups) :
      contains(keys(var.firewall_policies), group.firewall_policy_key) &&
      group.priority >= 100 && group.priority <= 65000 &&
      length(distinct([
        for collection in values(group.network_rule_collections) : collection.priority
      ])) == length(group.network_rule_collections) &&
      alltrue([
        for collection in values(group.network_rule_collections) :
        collection.priority >= 100 && collection.priority <= 65000 &&
        contains(["Allow", "Deny"], collection.action) &&
        alltrue(flatten([
          for rule in values(collection.rules) : [
            for protocol in rule.protocols : contains(["Any", "TCP", "UDP", "ICMP"], protocol)
          ]
        ]))
      ])
    ])
    error_message = "Rule groups, collection priorities, actions, and network protocols must be valid."
  }
}
