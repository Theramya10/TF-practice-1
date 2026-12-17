variable "subnet_associations" {
  description = "Network security group and route table associations keyed by stable subnet keys."
  type = map(object({
    subnet_id                 = string
    network_security_group_id = optional(string)
    route_table_id            = optional(string)
    associate_nsg             = optional(bool, true)
    associate_route_table     = optional(bool, true)
  }))
}