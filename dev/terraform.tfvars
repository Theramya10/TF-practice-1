rg = {
  rg1 = {
    name     = "dev"
    location = "centralindia"
  }
}
vnet = {
  vnet1 = {
    name                = "dev-vnet1"
    location            = "centralindia"
    resource_group_name = "dev"
    address_space       = ["10.0.0.0/16"]
  }
  vnet2 = {
    name                = "dev-vnet2"
    location            = "centralindia"
    resource_group_name = "dev"
    address_space       = ["10.1.0.0/16"]
  }
}

vnet_peering = {
  hubtospoke = {
    name                        = "hubtospoke"
    resource_group_name         = "dev"
    virtual_network_name        = "dev-vnet1"
    remote_virtual_network_name = "dev-vnet2"
  }
  spoketohub = {
    name                        = "spoketohub"
    resource_group_name         = "dev"
    virtual_network_name        = "dev-vnet2"
    remote_virtual_network_name = "dev-vnet1"
  }
}

subnet = {
  subnet1 = {
    name                 = "dev-subnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet1"
    address_prefixes     = ["10.0.1.0/24"]
  }
  firewall_subnet = {
    name                 = "AzureFirewallSubnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet1"
    address_prefixes     = ["10.0.2.0/26"]
  }
  aks_subnet = {
    name                 = "aks-subnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet2"
    address_prefixes     = ["10.1.1.0/26"]
  }
  bastion_subnet = {
    name                 = "AzureBastionSubnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet1"
    address_prefixes     = ["10.0.3.0/26"]
  }
  pep_subnet = {
    name                 = "dev-peering-subnet"
    resource_group_name  = "dev"
    virtual_network_name = "dev-vnet2"
    address_prefixes     = ["10.1.3.0/26"]
  }
}

# firewall = {
#   fw1 = {
#     name                 = "dev-fw"
#     location             = "centralindia"
#     resource_group_name  = "dev"
#     public_ip_name       = "dev-fw-pip"
#     virtual_network_name = "dev-vnet1"
#     subnet_name          = "AzureFirewallSubnet"
#     ip_configuration = {
#       name                          = "dev-fw-ipconfig"
#       subnet_name                   = "AzureFirewallSubnet"
#       virtual_network_name          = "dev-vnet1"
#       private_ip_address_allocation = "Dynamic"
#     }
#   }
# }

nic = {
  nic1 = {
    name                = "dev-nic"
    location            = "centralindia"
    resource_group_name = "dev"
    ip_configuration = {
      name                          = "dev-ipconfig"
      subnet_name                   = "dev-subnet"
      virtual_network_name          = "dev-vnet1"
      private_ip_address_allocation = "Dynamic"
    }
  }
}

vm = {
  vm1 = {
    name                = "dev-vm"
    location            = "centralindia"
    resource_group_name = "dev"
    admin_username      = "adminuser"
    admin_password      = "P@ssw0rd1234"
    size                = "Standard_D2as_v5"
    nic_name            = "dev-nic"
  }
}
acr = {
  acr1 = {
    name                = "theramya10"
    location            = "centralindia"
    resource_group_name = "dev"
    sku                 = "Premium"
  }
}

aks = {
  cluster1 = {
    name                 = "dev-aks"
    location             = "centralindia"
    resource_group_name  = "dev"
    subnet_name          = "aks-subnet"
    virtual_network_name = "dev-vnet2"
    dns_prefix           = "devaks"
    default_node_pool = {
      name       = "default"
      node_count = 2
      vm_size    = "Standard_D2as_v5"
    }
  }
}