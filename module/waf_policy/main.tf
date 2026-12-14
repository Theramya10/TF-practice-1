resource "azurerm_web_application_firewall_policy" "policy" {
  for_each = var.waf_policy

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name

  policy_settings {
    enabled = each.value.enabled
    mode    = each.value.mode
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = each.value.rule_set_version
    }
  }

  tags = each.value.tags
}
