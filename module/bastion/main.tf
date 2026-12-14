resource "azurerm_public_ip" "bastion" {
  for_each = var.bastion

  name                = each.value.public_ip_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = each.value.zones

  tags = each.value.tags
}

resource "azurerm_bastion_host" "bastion" {
  for_each = var.bastion

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  scale_units         = each.value.scale_units

  copy_paste_enabled     = each.value.copy_paste_enabled
  file_copy_enabled      = each.value.file_copy_enabled
  ip_connect_enabled     = each.value.ip_connect_enabled
  shareable_link_enabled = each.value.shareable_link_enabled
  tunneling_enabled      = each.value.tunneling_enabled

  ip_configuration {
    name                 = "bastion-ip-configuration"
    subnet_id            = each.value.subnet_id
    public_ip_address_id = azurerm_public_ip.bastion[each.key].id
  }

  tags = each.value.tags
}