locals {
  backend_pools = merge({}, [
    for lb_key, lb in var.load_balancer : {
      for pool_key, pool in lb.backend_pools :
      jsonencode([lb_key, pool_key]) => {
        load_balancer_key = lb_key
        key               = pool_key
        name              = pool.name
      }
    }
  ]...)

  probes = merge({}, [
    for lb_key, lb in var.load_balancer : {
      for probe_key, probe in lb.probes :
      jsonencode([lb_key, probe_key]) => {
        load_balancer_key = lb_key
        key               = probe_key
        name              = probe.name
        protocol          = probe.protocol
        port              = probe.port
        request_path      = probe.request_path
        interval          = probe.interval_in_seconds
        number_of_probes  = probe.number_of_probes
      }
    }
  ]...)

  rules = merge({}, [
    for lb_key, lb in var.load_balancer : {
      for rule_key, rule in lb.rules :
      jsonencode([lb_key, rule_key]) => {
        load_balancer_key     = lb_key
        key                   = rule_key
        name                  = rule.name
        protocol              = rule.protocol
        frontend_port         = rule.frontend_port
        backend_port          = rule.backend_port
        frontend_key          = rule.frontend_key
        backend_pool_key      = rule.backend_pool_key
        probe_key             = rule.probe_key
        enable_floating_ip    = rule.enable_floating_ip
        enable_tcp_reset      = rule.enable_tcp_reset
        idle_timeout          = rule.idle_timeout_in_minutes
        disable_outbound_snat = rule.disable_outbound_snat
        load_distribution     = rule.load_distribution
      }
    }
  ]...)
}

resource "azurerm_lb" "load_balancer" {
  for_each = var.load_balancer

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = each.value.sku
  sku_tier            = each.value.sku_tier

  dynamic "frontend_ip_configuration" {
    for_each = each.value.frontends

    content {
      name                          = frontend_ip_configuration.value.name
      subnet_id                     = frontend_ip_configuration.value.subnet_id
      public_ip_address_id          = frontend_ip_configuration.value.public_ip_address_id
      private_ip_address            = frontend_ip_configuration.value.private_ip_address
      private_ip_address_allocation = frontend_ip_configuration.value.private_ip_address_allocation
      zones                         = frontend_ip_configuration.value.zones
    }
  }

  tags = each.value.tags
}

resource "azurerm_lb_backend_address_pool" "pool" {
  for_each = local.backend_pools

  name            = each.value.name
  loadbalancer_id = azurerm_lb.load_balancer[each.value.load_balancer_key].id
}

resource "azurerm_lb_probe" "probe" {
  for_each = local.probes

  name                = each.value.name
  loadbalancer_id     = azurerm_lb.load_balancer[each.value.load_balancer_key].id
  protocol            = each.value.protocol
  port                = each.value.port
  request_path        = each.value.request_path
  interval_in_seconds = each.value.interval
  number_of_probes    = each.value.number_of_probes
}

resource "azurerm_lb_rule" "rule" {
  for_each = local.rules

  name                           = each.value.name
  loadbalancer_id                = azurerm_lb.load_balancer[each.value.load_balancer_key].id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  frontend_ip_configuration_name = var.load_balancer[each.value.load_balancer_key].frontends[each.value.frontend_key].name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.pool[jsonencode([each.value.load_balancer_key, each.value.backend_pool_key])].id]
  probe_id                       = each.value.probe_key == null ? null : azurerm_lb_probe.probe[jsonencode([each.value.load_balancer_key, each.value.probe_key])].id
  floating_ip_enabled            = each.value.enable_floating_ip
  tcp_reset_enabled              = each.value.enable_tcp_reset
  idle_timeout_in_minutes        = each.value.idle_timeout
  disable_outbound_snat          = each.value.disable_outbound_snat
  load_distribution              = each.value.load_distribution
}
