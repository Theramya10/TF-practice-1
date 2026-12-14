variable "resource_group" {
  description = "Azure Resource Groups keyed by stable map keys."
  type = map(object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  }))
}
