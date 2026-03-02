output "vnet_id" {
  description = "ID des Virtual Networks"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name des Virtual Networks"
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map der Subnet-Namen zu ihren IDs"
  value       = { for k, v in azurerm_subnet.this : k => v.id }
}

output "nsg_id" {
  description = "ID der Network Security Group"
  value       = azurerm_network_security_group.this.id
}
