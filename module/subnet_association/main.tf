locals {
  network_security_group_associations = {
    for key, association in var.subnet_associations : key => association
    if association.associate_nsg
  }

  route_table_associations = {
    for key, association in var.subnet_associations : key => association
    if association.associate_route_table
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