output "route_table_ids" {
  description = "Route table IDs keyed by the input map keys."
  value       = { for key, route_table in azurerm_route_table.route_table : key => route_table.id }
}
