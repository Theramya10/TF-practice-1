# data "azurerm_network_interface" "dev-nic" {
#   for_each            = var.vm
#   name                = each.value.nic_name
#   resource_group_name = each.value.resource_group_name
# }

# resource "azurerm_linux_virtual_machine" "vm" {
#   for_each                        = var.vm
#   name                            = each.value.name
#   location                        = each.value.location
#   resource_group_name             = each.value.resource_group_name
#   size                            = each.value.size
#   admin_username                  = each.value.admin_username
#   admin_password                  = each.value.admin_password
#   disable_password_authentication = false

#   network_interface_ids = [data.azurerm_network_interface.dev-nic[each.key].id]
#   os_disk {
#     caching              = "ReadWrite"
#     storage_account_type = "Standard_LRS"
#   }
#   source_image_reference {
#     publisher = "Canonical"
#     offer     = "ubuntu-24_04-lts"
#     sku       = "server"
#     version   = "latest"

#   }
# }

resource "azurerm_public_ip" "pip" {
  for_each = {
    for key, vm in var.windows_vms : key => vm
    if vm.public_ip_enabled
  }

  name                = "${each.value.vm_name}-pip"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_network_interface" "nic" {
  for_each            = var.windows_vms
  name                = "${each.value.vm_name}-nic"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = each.value.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = try(azurerm_public_ip.pip[each.key].id, null)
  }
}

resource "azurerm_windows_virtual_machine" "vm" {
  for_each            = var.windows_vms
  name                = each.value.vm_name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  size                = each.value.vm_size
  admin_username      = each.value.admin_username
  admin_password      = try(var.admin_passwords[each.key], each.value.admin_password)

  network_interface_ids = [
    azurerm_network_interface.nic[each.key].id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}