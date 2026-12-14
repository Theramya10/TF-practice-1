variable "application_gateway" {
  description = "Application Gateways keyed by stable map keys. TLS certificates should be read from Key Vault."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    subnet_id           = string
    sku_name            = optional(string, "Standard_v2")
    sku_tier            = optional(string, "Standard_v2")
    capacity            = optional(number, 2)
    autoscale_configuration = optional(object({
      min_capacity = number
      max_capacity = number
    }))
    enable_http2       = optional(bool, true)
    firewall_policy_id = optional(string)
    identity_ids       = optional(list(string), [])
    frontend_ip_configurations = map(object({
      name                          = string
      public_ip_address_id          = optional(string)
      subnet_id                     = optional(string)
      private_ip_address            = optional(string)
      private_ip_address_allocation = optional(string)
    }))
    frontend_ports = map(object({
      name = string
      port = number
    }))
    backend_address_pools = map(object({
      name         = string
      fqdns        = optional(list(string))
      ip_addresses = optional(list(string))
    }))
    backend_http_settings = map(object({
      name                                = string
      cookie_based_affinity               = optional(string, "Disabled")
      port                                = number
      protocol                            = string
      path                                = optional(string)
      request_timeout                     = optional(number, 30)
      probe_name                          = optional(string)
      host_name                           = optional(string)
      pick_host_name_from_backend_address = optional(bool, false)
      trusted_root_certificate_names      = optional(list(string))
    }))
    http_listeners = map(object({
      name                           = string
      frontend_ip_configuration_name = string
      frontend_port_name             = string
      protocol                       = string
      host_name                      = optional(string)
      ssl_certificate_name           = optional(string)
      require_sni                    = optional(bool)
    }))
    request_routing_rules = map(object({
      name                        = string
      rule_type                   = string
      priority                    = number
      http_listener_name          = string
      backend_address_pool_name   = optional(string)
      backend_http_settings_name  = optional(string)
      url_path_map_name           = optional(string)
      redirect_configuration_name = optional(string)
    }))
    url_path_maps = optional(map(object({
      name                               = string
      default_backend_address_pool_name  = string
      default_backend_http_settings_name = string
      path_rules = map(object({
        name                       = string
        paths                      = list(string)
        backend_address_pool_name  = string
        backend_http_settings_name = string
      }))
    })), {})
    redirect_configurations = optional(map(object({
      name                 = string
      redirect_type        = string
      target_listener_name = optional(string)
      target_url           = optional(string)
      include_path         = optional(bool, true)
      include_query_string = optional(bool, true)
    })), {})
    probes = optional(map(object({
      name                                      = string
      protocol                                  = string
      path                                      = optional(string)
      host                                      = optional(string)
      interval                                  = optional(number, 30)
      timeout                                   = optional(number, 30)
      unhealthy_threshold                       = optional(number, 3)
      port                                      = optional(number)
      pick_host_name_from_backend_http_settings = optional(bool, false)
      match = optional(object({
        body        = optional(string)
        status_code = optional(list(string))
      }))
    })), {})
    ssl_certificates = optional(map(object({
      name                = string
      key_vault_secret_id = string
    })), {})
    tags = optional(map(string), {})
  }))

  validation {
    condition = alltrue([
      for gateway in values(var.application_gateway) :
      gateway.autoscale_configuration != null || gateway.capacity != null
    ])
    error_message = "Set capacity when autoscale_configuration is not provided."
  }

  validation {
    condition = alltrue([
      for gateway in values(var.application_gateway) :
      length(gateway.ssl_certificates) == 0 || length(gateway.identity_ids) > 0
    ])
    error_message = "Application Gateway Key Vault certificates require a user-assigned managed identity."
  }

  validation {
    condition = alltrue([
      for gateway in values(var.application_gateway) :
      gateway.sku_tier != "WAF_v2" || gateway.firewall_policy_id != null
    ])
    error_message = "WAF_v2 Application Gateways require an explicit Web Application Firewall policy ID."
  }

  validation {
    condition = alltrue([
      for gateway in values(var.application_gateway) :
      length(distinct([for rule in values(gateway.request_routing_rules) : rule.priority])) == length(gateway.request_routing_rules) &&
      alltrue([for rule in values(gateway.request_routing_rules) : rule.priority >= 1 && rule.priority <= 20000])
    ])
    error_message = "Application Gateway routing rule priorities must be unique and between 1 and 20000."
  }

  validation {
    condition = alltrue(flatten([
      for gateway in values(var.application_gateway) : [
        for frontend in values(gateway.frontend_ip_configurations) :
        (frontend.subnet_id != null) != (frontend.public_ip_address_id != null)
      ]
    ]))
    error_message = "Each Application Gateway frontend must specify exactly one of subnet_id or public_ip_address_id."
  }

  validation {
    condition = alltrue([
      for gateway in values(var.application_gateway) :
      length(gateway.frontend_ip_configurations) > 0 &&
      length(gateway.frontend_ports) > 0 &&
      length(gateway.backend_address_pools) > 0 &&
      length(gateway.backend_http_settings) > 0 &&
      length(gateway.http_listeners) > 0 &&
      length(gateway.request_routing_rules) > 0
    ])
    error_message = "Each Application Gateway must define frontends, ports, backend pools/settings, listeners, and routing rules."
  }

  validation {
    condition = alltrue(flatten([
      for gateway in values(var.application_gateway) : [
        for listener in values(gateway.http_listeners) :
        contains(
          [for frontend in values(gateway.frontend_ip_configurations) : frontend.name],
          listener.frontend_ip_configuration_name
        ) &&
        contains([for port in values(gateway.frontend_ports) : port.name], listener.frontend_port_name)
      ]
    ]))
    error_message = "Application Gateway listeners must reference existing frontend IP configurations and frontend ports."
  }

  validation {
    condition = alltrue(flatten([
      for gateway in values(var.application_gateway) : [
        for rule in values(gateway.request_routing_rules) :
        contains(["Basic", "PathBasedRouting"], rule.rule_type) &&
        contains([for listener in values(gateway.http_listeners) : listener.name], rule.http_listener_name) &&
        (
          rule.redirect_configuration_name != null
          ? contains([for redirect in values(gateway.redirect_configurations) : redirect.name], rule.redirect_configuration_name)
          : rule.rule_type == "PathBasedRouting"
          ? contains([for path_map in values(gateway.url_path_maps) : path_map.name], rule.url_path_map_name)
          : contains([for pool in values(gateway.backend_address_pools) : pool.name], rule.backend_address_pool_name) &&
          contains([for setting in values(gateway.backend_http_settings) : setting.name], rule.backend_http_settings_name)
        )
      ]
    ]))
    error_message = "Application Gateway routing rules must reference existing listeners and backend, path-map, or redirect configuration names."
  }
}
