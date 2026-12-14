variable "keyvault" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku                 = string

    rbac_authorization_enabled    = optional(bool, true)
    soft_delete_retention_days    = optional(number, 90)
    purge_protection_enabled      = optional(bool, true)
    public_network_access_enabled = optional(bool, false)

    network_acls = optional(object({
      bypass                     = optional(string, "AzureServices")
      default_action             = optional(string, "Deny")
      ip_rules                   = optional(set(string), [])
      virtual_network_subnet_ids = optional(set(string), [])
    }), {})

    role_assignments = optional(map(object({
      principal_id         = string
      role_definition_name = string
    })), {})

    tags = optional(map(string), {})
  }))
}
