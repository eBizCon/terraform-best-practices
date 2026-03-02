# Storage Modul

Erstellt einen Azure Storage Account mit optionalen Blob-Containern und Versionierung.

## Ressourcen

- `azurerm_storage_account` – Storage Account mit konfigurierbarer Replikation und TLS
- `azurerm_storage_container` – Blob-Container (via `for_each`)

## Verwendung

```hcl
module "storage" {
  source = "../modules/storage"

  resource_group_name  = azurerm_resource_group.main.name
  location             = azurerm_resource_group.main.location
  storage_account_name = "stworkshopdev"
  account_tier         = "Standard"
  enable_versioning    = true

  containers = {
    "data"   = { access_type = "private" }
    "public" = { access_type = "blob" }
  }

  tags = { Environment = "dev" }
}
```

## Inputs

| Name | Beschreibung | Typ | Default |
|------|-------------|-----|---------|
| `resource_group_name` | Name der Resource Group | `string` | – |
| `location` | Azure Region | `string` | – |
| `storage_account_name` | Name (3-24 Zeichen, Kleinbuchstaben/Zahlen) | `string` | – |
| `account_tier` | Performance-Tier (Standard, Premium) | `string` | `"Standard"` |
| `account_replication_type` | Replikation (LRS, GRS, RAGRS, ZRS) | `string` | `"LRS"` |
| `containers` | Map von Blob-Containern | `map(object)` | `{}` |
| `enable_versioning` | Blob-Versionierung aktivieren | `bool` | `false` |
| `enable_https_only` | Nur HTTPS erlauben | `bool` | `true` |
| `min_tls_version` | Minimale TLS-Version | `string` | `"TLS1_2"` |
| `tags` | Tags | `map(string)` | `{}` |

## Outputs

| Name | Beschreibung |
|------|-------------|
| `storage_account_id` | ID des Storage Accounts |
| `storage_account_name` | Name des Storage Accounts |
| `primary_blob_endpoint` | Primärer Blob-Endpoint |
| `primary_access_key` | Primärer Zugriffsschlüssel (sensitive) |
| `container_ids` | Map der Container-IDs |
