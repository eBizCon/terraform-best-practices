output "resource_group_name" {
  description = "Name der Resource Group"
  value       = azurerm_resource_group.main.name
}

output "storage_account_name" {
  description = "Name des Storage Accounts"
  value       = module.storage.storage_account_name
}

output "primary_blob_endpoint" {
  description = "Primärer Blob-Endpoint"
  value       = module.storage.primary_blob_endpoint
}

output "container_ids" {
  description = "Map der Container-IDs"
  value       = module.storage.container_ids
}

output "environment" {
  description = "Aktives Environment"
  value       = local.environment
}
