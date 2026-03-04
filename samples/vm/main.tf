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

module "networking" {
  source = "../../modules/networking"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  vnet_name           = "vnet-${local.name_prefix}"
  address_space       = var.address_space
  subnet_prefixes     = var.subnet_prefixes
  nsg_name            = "nsg-${local.name_prefix}"
  nsg_rules           = local.nsg_rules

  nsg_subnet_associations = {
    workload = "workload"
  }

  tags = local.tags
}

module "compute" {
  source = "../../modules/compute"

  resource_group_name  = azurerm_resource_group.main.name
  location             = azurerm_resource_group.main.location
  vm_name              = "vm-${local.name_prefix}"
  vm_size              = var.vm_size
  admin_username       = var.admin_username
  admin_ssh_public_key = var.admin_ssh_public_key
  subnet_id            = module.networking.subnet_ids["workload"]
  nic_name             = "nic-vm-${local.name_prefix}"
  enable_public_ip     = var.enable_public_ip
  public_ip_name       = "pip-vm-${local.name_prefix}"

  tags = local.tags
}
