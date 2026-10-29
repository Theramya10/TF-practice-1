data "azurerm_subnet" "aks_subnet" {
  for_each             = var.aks
  name                 = each.value.subnet_name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name

}
resource "azurerm_kubernetes_cluster" "aks" {
  for_each            = var.aks
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  dns_prefix          = each.value.dns_prefix

  default_node_pool {
    node_count     = each.value.default_node_pool.node_count
    name           = each.value.default_node_pool.name      
    vm_size        = each.value.default_node_pool.vm_size   
    vnet_subnet_id = data.azurerm_subnet.aks_subnet[each.key].id
  }

node_provisioning_profile {
    mode = "Manual"
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    load_balancer_sku = "standard"
  }

}