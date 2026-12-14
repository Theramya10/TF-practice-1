variable "identity" {
  description = "User-assigned managed identities keyed by stable map keys."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    tags                = optional(map(string), {})
  }))
}
