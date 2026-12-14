variable "route_table" {
  description = "Route tables and their routes, keyed by stable map keys."
  type = map(object({
    name                          = string
    location                      = string
    resource_group_name           = string
    disable_bgp_route_propagation = optional(bool, false)
    routes = optional(map(object({
      name                   = string
      address_prefix         = string
      next_hop_type          = string
      next_hop_in_ip_address = optional(string)
    })), {})
    tags = optional(map(string), {})
  }))

  validation {
    condition = alltrue(flatten([
      for table in values(var.route_table) : [
        for route in values(table.routes) :
        contains(
          ["VirtualNetworkGateway", "VnetLocal", "Internet", "VirtualAppliance", "None"],
          route.next_hop_type
        ) && (route.next_hop_type == "VirtualAppliance" ? route.next_hop_in_ip_address != null : route.next_hop_in_ip_address == null)
      ]
    ]))
    error_message = "Routes must use a supported next_hop_type and set next_hop_in_ip_address only for VirtualAppliance routes."
  }
}
