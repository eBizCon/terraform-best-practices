output "vm_id" {
  description = "ID der Virtual Machine"
  value       = azurerm_linux_virtual_machine.this.id
}

output "vm_name" {
  description = "Name der Virtual Machine"
  value       = azurerm_linux_virtual_machine.this.name
}

output "vm_private_ip" {
  description = "Private IP-Adresse der VM"
  value       = azurerm_network_interface.this.private_ip_address
}

output "vm_public_ip" {
  description = "Öffentliche IP-Adresse (falls aktiviert)"
  value       = var.enable_public_ip ? azurerm_public_ip.this[0].ip_address : null
}

output "nic_id" {
  description = "ID der Network Interface Card"
  value       = azurerm_network_interface.this.id
}
