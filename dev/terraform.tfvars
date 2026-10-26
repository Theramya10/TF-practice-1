rg = {
  rg1 = {
    name     = "dev"
    location = "centralindia"
  }
}
vnet = {
  vnet1 = {
    name                = "dev-vnet"
    location            = "centralindia"
    resource_group_name = "dev"
    address_space       = ["10.0.0.0/16"]
  }
}

subnet = {
  subnet1 = {
    name                 = "dev-subnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet"
    address_prefixes     = ["10.0.1.0/24"]
  }
}

nic = {
  nic1 = {
    name                = "dev-nic"
    location            = "centralindia"
    resource_group_name = "dev"
    ip_configuration = {
      name                          = "dev-ipconfig"
      subnet_name                   = "dev-subnet"
      virtual_network_name          = "dev-vnet"
      private_ip_address_allocation = "Dynamic"
    }
  }
}

vm = {
  vm1 = {
    name                = "vm1"
    location            = "centralindia"
    resource_group_name = "dev"
    admin_username      = "adminuser"
    admin_password      = "ReplaceWithYourStrongPassword!"
    size                = "Standard_D2as_v5"
    nic_name            = "dev-nic"
  }
}