# variable "vm" {
#   type = map(object({
#     name                = string
#     location            = string
#     resource_group_name = string
#     size                = string
#     admin_username      = string
#     admin_password      = string
#     nic_name            = string
#   }))

# }

variable "windows_vms" {
  type = map(object({
    vm_name             = string
    location            = string
    resource_group_name = string
    subnet_id           = string
    vm_size             = string
    admin_username      = string
    admin_password      = optional(string)
    public_ip_enabled   = optional(bool, true)
  }))
}

variable "admin_passwords" {
  description = "Optional per-VM administrator passwords keyed like windows_vms."
  type        = map(string)
  sensitive   = true
  default     = {}

  validation {
    condition     = alltrue([for password in values(var.admin_passwords) : length(password) >= 12])
    error_message = "Each supplied Windows administrator password must be at least 12 characters."
  }
}