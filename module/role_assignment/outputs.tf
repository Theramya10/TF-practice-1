output "role_assignment_ids" {
  description = "Role assignment IDs keyed by the input map keys."
  value       = { for key, assignment in azurerm_role_assignment.assignment : key => assignment.id }
}
