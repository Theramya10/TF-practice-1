locals {
  managed_dns_zones = {
    for key, endpoint in var.private_endpoints : key => endpoint
    if endpoint.private_dns_zone_ids == null
  }

  flat_dns_links = flatten([
    for pe_key, pe_config in local.managed_dns_zones : [
      for vnet_key, vnet_id in pe_config.vnet_links : {
        link_key = "${pe_key}-${vnet_key}"
        vnet_id  = vnet_id
        pe_key   = pe_key
      }
    ]
  ])

  dns_links_map = { for link in local.flat_dns_links : link.link_key => link }
}

resource "azurerm_private_dns_zone" "pe_dns" {
  for_each = local.managed_dns_zones

  name                = each.value.dns_zone_name
  resource_group_name = each.value.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "dns_links" {
  for_each = local.dns_links_map

  name                 = "${each.value.link_key}-link"
  private_dns_zone_id  = azurerm_private_dns_zone.pe_dns[each.value.pe_key].id
  virtual_network_id   = each.value.vnet_id
  registration_enabled = false
}

resource "azurerm_private_endpoint" "pe" {
  for_each = var.private_endpoints

  name                = each.value.pe_name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  subnet_id           = each.value.subnet_id

  private_service_connection {
    name                           = "${each.value.pe_name}-psc"
    private_connection_resource_id = each.value.target_resource_id
    is_manual_connection           = false
    subresource_names              = [each.value.subresource_name]
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = each.value.private_dns_zone_ids != null ? each.value.private_dns_zone_ids : [azurerm_private_dns_zone.pe_dns[each.key].id]
  }
}
