variable "rg" {
  type = map(object({
    name     = string
    location = string
  }))

}

variable "vnet" {
  type = map(object({
    name                = string
    address_space       = list(string)
    location            = string
    resource_group_name = string
  }))

}

variable "subnet" {
  type = map(object({
    name                 = string
    address_prefixes     = list(string)
    resource_group_name  = string
    virtual_network_name = string
  }))

}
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
