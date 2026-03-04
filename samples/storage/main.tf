resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}

module "storage" {
  source = "../../modules/storage"

  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  storage_account_name     = local.storage_account_name
  account_replication_type = var.account_replication_type
  containers               = var.containers
  enable_versioning        = var.enable_versioning

  tags = local.tags
}
