variable "role_assignments" {
  description = "Azure RBAC assignments keyed by stable map keys. Grant only the roles each principal requires."
  type = map(object({
    scope                            = string
    role_definition_name             = string
    principal_id                     = string
    principal_type                   = optional(string)
    description                      = optional(string)
    condition                        = optional(string)
    condition_version                = optional(string)
    skip_service_principal_aad_check = optional(bool, false)
  }))
}
