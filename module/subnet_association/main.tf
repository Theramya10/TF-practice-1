locals {
  network_security_group_associations = {
    for key, association in var.subnet_associations : key => association
    if association.network_security_group_id != null
  }

  route_table_associations = {
    for key, association in var.subnet_associations : key => association
    if association.route_table_id != null
  }
}

resource "azurerm_subnet_network_security_group_association" "subnet" {
  for_each = local.network_security_group_associations

  subnet_id                 = each.value.subnet_id
  network_security_group_id = each.value.network_security_group_id
}

resource "azurerm_subnet_route_table_association" "subnet" {
  for_each = local.route_table_associations

  subnet_id      = each.value.subnet_id
  route_table_id = each.value.route_table_id
}
