variable "public_ip" {
  description = "Standard static public IP addresses keyed by stable map keys."
  type = map(object({
    name                    = string
    location                = string
    resource_group_name     = string
    allocation_method       = optional(string, "Static")
    sku                     = optional(string, "Standard")
    sku_tier                = optional(string, "Regional")
    ip_version              = optional(string, "IPv4")
    zones                   = optional(list(string))
    domain_name_label       = optional(string)
    idle_timeout_in_minutes = optional(number, 4)
    ip_tags                 = optional(map(string), {})
    tags                    = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for public_ip in values(var.public_ip) :
      public_ip.sku == "Standard" && public_ip.allocation_method == "Static"
    ])
    error_message = "Public IPs must use the Standard SKU and Static allocation."
  }

  validation {
    condition = alltrue([
      for public_ip in values(var.public_ip) :
      public_ip.idle_timeout_in_minutes >= 4 && public_ip.idle_timeout_in_minutes <= 30
    ])
    error_message = "Public IP idle_timeout_in_minutes must be between 4 and 30."
  }
}
