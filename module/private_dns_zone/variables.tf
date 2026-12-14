variable "private_dns_zones" {
  description = "Private DNS zones and their virtual network links, keyed by stable map keys."
  type = map(object({
    name                = string
    resource_group_name = string
    virtual_network_links = optional(map(object({
      name                 = string
      virtual_network_id   = string
      registration_enabled = optional(bool, false)
    })), {})
    tags = optional(map(string), {})
  }))
}
