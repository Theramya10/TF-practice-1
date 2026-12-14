variable "firewall" {
  description = "Azure Firewalls keyed by stable map keys."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    public_ip_name      = string
    subnet_id           = string
    firewall_policy_id  = string
    ip_configuration = object({
      name = string
    })
  }))
}
