variable "subnet_associations" {
  description = "Optional network security group and route table associations keyed by subnet."
  type = map(object({
    subnet_id                 = string
    network_security_group_id = optional(string)
    route_table_id            = optional(string)
  }))
}
