variable "private_endpoints" {
  description = "Private Endpoints and their linked Private DNS zones keyed by stable map keys."
  type = map(object({
    pe_name              = string
    location             = string
    resource_group_name  = string
    subnet_id            = string
    target_resource_id   = string
    subresource_name     = string
    dns_zone_name        = optional(string)
    vnet_links           = optional(map(string), {})
    private_dns_zone_ids = optional(list(string))
  }))

  validation {
    condition = alltrue([
      for endpoint in values(var.private_endpoints) :
      endpoint.private_dns_zone_ids != null
      ? length(endpoint.private_dns_zone_ids) > 0
      : (
        endpoint.dns_zone_name != null &&
        endpoint.dns_zone_name != "" &&
        (endpoint.vnet_links != null ? length(endpoint.vnet_links) > 0 : false)
      )
    ])
    error_message = "Each Private Endpoint must use external Private DNS zone IDs or define a DNS zone name and VNet links."
  }
}
