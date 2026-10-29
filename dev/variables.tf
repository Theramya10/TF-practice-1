variable "rg" {
  type = map(object({
    name     = string
    location = string
  }))
}
variable "vnet" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
}

variable "vnet_peering" {
  type = map(object({
    name                        = string
    resource_group_name         = string
    virtual_network_name        = string
    remote_virtual_network_name = string
  }))
}

variable "subnet" {
  type = map(object({
    name                 = string
    resource_group_name  = string
    virtual_network_name = string
    address_prefixes     = list(string)
  }))

}

# variable "firewall" {
#   type = map(object({
#     name                 = string
#     location             = string
#     resource_group_name  = string
#     public_ip_name       = string
#     virtual_network_name = string
#     subnet_name          = string
#     ip_configuration = object({
#       name                          = string
#       subnet_name                   = string
#       virtual_network_name          = string
#       private_ip_address_allocation = string
#     })
# #   }))

# }

variable "nic" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string

    ip_configuration = object({
      name                          = string
      subnet_name                   = string
      virtual_network_name          = string
      private_ip_address_allocation = string
    })
  }))
}
variable "vm" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    admin_username      = string
    admin_password      = string
    size                = string
    nic_name            = string
  }))
}
variable "acr" {
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku                 = string
  }))

}
variable "aks" {
  type = map(object({
    name                 = string
    location             = string
    resource_group_name  = string
    subnet_name          = string
    virtual_network_name = string
    dns_prefix           = string
    default_node_pool = object({
      name       = string
      node_count = number
      vm_size    = string
    })
  }))

}