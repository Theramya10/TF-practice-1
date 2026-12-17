output "subnet_ids" {
  description = "Subnet IDs keyed by the input map keys."
  value       = { for k, v in azurerm_subnet.subnet : k => v.id }
}