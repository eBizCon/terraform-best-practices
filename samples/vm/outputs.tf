output "resource_group_name" {
  description = "Name der Resource Group"
  value       = azurerm_resource_group.main.name
}

output "vnet_name" {
  description = "Name des Virtual Networks"
  value       = module.networking.vnet_name
}

output "vnet_id" {
  description = "ID des Virtual Networks"
  value       = module.networking.vnet_id
}

output "subnet_ids" {
  description = "Map der Subnet-IDs"
  value       = module.networking.subnet_ids
}

output "vm_name" {
  description = "Name der VM"
  value       = module.compute.vm_name
}

output "vm_private_ip" {
  description = "Private IP-Adresse der VM"
  value       = module.compute.vm_private_ip
}

output "vm_public_ip" {
  description = "Öffentliche IP-Adresse der VM (falls aktiviert)"
  value       = module.compute.vm_public_ip
}

output "environment" {
  description = "Aktives Environment"
  value       = local.environment
}
