data "azurerm_virtual_network" "remote_vnet" {
  for_each            = var.vnet_peering
  name                = each.value.remote_virtual_network_name
  resource_group_name = each.value.resource_group_name

}

resource "azurerm_virtual_network_peering" "peering" {
  for_each                  = var.vnet_peering
  name                      = each.value.name
  resource_group_name       = each.value.resource_group_name
  virtual_network_name      = each.value.virtual_network_name
  remote_virtual_network_id = data.azurerm_virtual_network.remote_vnet[each.key].id
  #remote_virtual_network_id    = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/virtualNetworks/${each.value.remote_virtual_network_name}"
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}