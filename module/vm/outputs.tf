output "vm_ids" {
  description = "Windows virtual machine IDs keyed by the input map keys."
  value       = { for key, vm in azurerm_windows_virtual_machine.vm : key => vm.id }
}

output "vm_public_ip_addresses" {
  description = "Public IP addresses assigned to Windows VMs keyed by the input map keys."
  value       = { for key, public_ip in azurerm_public_ip.pip : key => public_ip.ip_address }
}

output "vm_network_interface_ids" {
  description = "Network interface IDs attached to Windows VMs keyed by the input map keys."
  value       = { for key, nic in azurerm_network_interface.nic : key => nic.id }
}

output "vm_private_ip_addresses" {
  description = "Private IP addresses assigned to Windows VMs keyed by the input map keys."
  value       = { for key, nic in azurerm_network_interface.nic : key => nic.ip_configuration[0].private_ip_address }
}
