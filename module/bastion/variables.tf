variable "bastion" {
  description = "Bastion hosts keyed by a stable environment-specific map key."
  type = map(object({
    name                   = string
    public_ip_name         = string
    location               = string
    resource_group_name    = string
    subnet_id              = string
    sku                    = optional(string, "Standard")
    scale_units            = optional(number, 2)
    copy_paste_enabled     = optional(bool, true)
    file_copy_enabled      = optional(bool, false)
    ip_connect_enabled     = optional(bool, false)
    shareable_link_enabled = optional(bool, false)
    tunneling_enabled      = optional(bool, false)
    zones                  = optional(list(string))
    tags                   = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for bastion in values(var.bastion) : contains(["Basic", "Standard", "Premium"], bastion.sku)])
    error_message = "Bastion SKU must be Basic, Standard, or Premium."
  }

  validation {
    condition     = alltrue([for bastion in values(var.bastion) : bastion.scale_units >= 2 && bastion.scale_units <= 50])
    error_message = "Bastion scale_units must be between 2 and 50."
  }
}
