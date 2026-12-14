resource "azurerm_public_ip" "fir_pip" {
  for_each            = var.firewall
  name                = each.value.public_ip_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "firewall" {
  for_each            = var.firewall
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"
  firewall_policy_id  = each.value.firewall_policy_id

  ip_configuration {
    name                 = each.value.ip_configuration.name
    subnet_id            = each.value.subnet_id
    public_ip_address_id = azurerm_public_ip.fir_pip[each.key].id
  }
}

