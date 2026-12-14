resource "azurerm_firewall_policy" "policy" {
  for_each = var.firewall_policies

  name                     = each.value.name
  location                 = each.value.location
  resource_group_name      = each.value.resource_group_name
  sku                      = each.value.sku
  threat_intelligence_mode = each.value.threat_intelligence_mode
  tags                     = each.value.tags
}

resource "azurerm_firewall_policy_rule_collection_group" "group" {
  for_each = var.rule_collection_groups

  name               = each.value.name
  firewall_policy_id = azurerm_firewall_policy.policy[each.value.firewall_policy_key].id
  priority           = each.value.priority

  dynamic "network_rule_collection" {
    for_each = each.value.network_rule_collections

    content {
      name     = network_rule_collection.value.name
      priority = network_rule_collection.value.priority
      action   = network_rule_collection.value.action

      dynamic "rule" {
        for_each = network_rule_collection.value.rules

        content {
          name                  = rule.value.name
          protocols             = rule.value.protocols
          source_addresses      = rule.value.source_addresses
          destination_addresses = rule.value.destination_addresses
          destination_ports     = rule.value.destination_ports
        }
      }
    }
  }
}
