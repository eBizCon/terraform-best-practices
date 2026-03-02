output "storage_account_id" {
  description = "ID des Storage Accounts"
  value       = azurerm_storage_account.this.id
}

output "storage_account_name" {
  description = "Name des Storage Accounts"
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Primärer Blob-Endpoint"
  value       = azurerm_storage_account.this.primary_blob_endpoint
}

output "primary_access_key" {
  description = "Primärer Zugriffsschlüssel"
  value       = azurerm_storage_account.this.primary_access_key
  sensitive   = true
}

output "container_ids" {
  description = "Map der Container-Namen zu ihren IDs"
  value       = { for k, v in azurerm_storage_container.this : k => v.id }
}
