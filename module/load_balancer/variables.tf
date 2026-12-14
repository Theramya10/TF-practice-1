variable "load_balancer" {
  description = "Standard Azure Load Balancers, frontends, backend pools, probes, and rules keyed by stable map keys."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    sku                 = optional(string, "Standard")
    sku_tier            = optional(string, "Regional")
    frontends = map(object({
      name                          = string
      subnet_id                     = optional(string)
      public_ip_address_id          = optional(string)
      private_ip_address            = optional(string)
      private_ip_address_allocation = optional(string)
      zones                         = optional(list(string))
    }))
    backend_pools = optional(map(object({
      name = string
    })), {})
    probes = optional(map(object({
      name                = string
      protocol            = string
      port                = number
      request_path        = optional(string)
      interval_in_seconds = optional(number, 15)
      number_of_probes    = optional(number, 2)
    })), {})
    rules = optional(map(object({
      name                    = string
      protocol                = string
      frontend_port           = number
      backend_port            = number
      frontend_key            = string
      backend_pool_key        = string
      probe_key               = optional(string)
      enable_floating_ip      = optional(bool, false)
      enable_tcp_reset        = optional(bool, false)
      idle_timeout_in_minutes = optional(number, 4)
      disable_outbound_snat   = optional(bool, false)
      load_distribution       = optional(string, "Default")
    })), {})
    tags = optional(map(string), {})
  }))

  validation {
    condition     = alltrue([for load_balancer in values(var.load_balancer) : load_balancer.sku == "Standard" && length(load_balancer.frontends) > 0])
    error_message = "New Load Balancers must use the Standard SKU and define at least one frontend."
  }

  validation {
    condition     = alltrue([for load_balancer in values(var.load_balancer) : contains(["Regional", "Global"], load_balancer.sku_tier)])
    error_message = "Load Balancer sku_tier must be Regional or Global."
  }

  validation {
    condition = alltrue(flatten([
      for load_balancer in values(var.load_balancer) : [
        for frontend in values(load_balancer.frontends) :
        (frontend.subnet_id != null) != (frontend.public_ip_address_id != null)
      ]
    ]))
    error_message = "Each Load Balancer frontend must specify exactly one of subnet_id or public_ip_address_id."
  }

  validation {
    condition = alltrue(flatten([
      for load_balancer in values(var.load_balancer) : [
        for rule in values(load_balancer.rules) :
        contains(keys(load_balancer.frontends), rule.frontend_key) &&
        contains(keys(load_balancer.backend_pools), rule.backend_pool_key) &&
        (rule.probe_key == null || contains(keys(load_balancer.probes), rule.probe_key))
      ]
    ]))
    error_message = "Each Load Balancer rule must reference existing frontend, backend pool, and optional probe map keys."
  }

  validation {
    condition = alltrue(flatten([
      for load_balancer in values(var.load_balancer) : [
        for probe in values(load_balancer.probes) :
        contains(["Tcp", "Http", "Https"], probe.protocol) &&
        (probe.protocol == "Tcp" || probe.request_path != null)
      ]
    ]))
    error_message = "HTTP and HTTPS probes require request_path; probe protocols must be Tcp, Http, or Https."
  }
}
