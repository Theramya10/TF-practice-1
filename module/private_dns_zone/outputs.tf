output "private_dns_zone_ids" {
  description = "Private DNS zone IDs keyed by the input map keys."
  value       = { for key, zone in azurerm_private_dns_zone.zone : key => zone.id }
}

output "private_dns_zone_virtual_network_link_ids" {
  description = "Private DNS zone VNet link IDs keyed by zone and link map keys."
  value = {
    for zone_key, zone in var.private_dns_zones : zone_key => {
      for link_key, link in zone.virtual_network_links :
      link_key => azurerm_private_dns_zone_virtual_network_link.link[jsonencode([zone_key, link_key])].id
    }
  }
}
