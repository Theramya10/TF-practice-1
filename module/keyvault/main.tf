data "azurerm_client_config" "current" {}

resource "azurerm_key_vault" "keyvault" {
  for_each = var.keyvault

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = each.value.sku

  rbac_authorization_enabled    = each.value.rbac_authorization_enabled
  soft_delete_retention_days    = each.value.soft_delete_retention_days
  purge_protection_enabled      = each.value.purge_protection_enabled
  public_network_access_enabled = each.value.public_network_access_enabled

  enabled_for_deployment          = false
  enabled_for_disk_encryption     = false
  enabled_for_template_deployment = false

  network_acls {
    bypass                     = each.value.network_acls.bypass
    default_action             = each.value.network_acls.default_action
    ip_rules                   = each.value.network_acls.ip_rules
    virtual_network_subnet_ids = each.value.network_acls.virtual_network_subnet_ids
  }

  tags = each.value.tags
}

locals {
  keyvault_role_assignments = merge({}, [
    for keyvault_key, keyvault_value in var.keyvault : {
      for role_key, role_value in keyvault_value.role_assignments :
      "${keyvault_key}-${role_key}" => {
        keyvault_id          = azurerm_key_vault.keyvault[keyvault_key].id
        principal_id         = role_value.principal_id
        role_definition_name = role_value.role_definition_name
      }
    }
  ]...)
}

resource "azurerm_role_assignment" "keyvault" {
  for_each = local.keyvault_role_assignments

  scope                = each.value.keyvault_id
  principal_id         = each.value.principal_id
  role_definition_name = each.value.role_definition_name
}
