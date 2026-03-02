# Compute Module

Erstellt eine Linux Virtual Machine mit Network Interface und optionaler öffentlicher IP-Adresse.

## Verwendung

```hcl
module "compute" {
  source = "../modules/compute"

  resource_group_name  = azurerm_resource_group.main.name
  location             = azurerm_resource_group.main.location
  vm_name              = "vm-workshop-dev"
  vm_size              = "Standard_B2s"
  admin_username       = "azureadmin"
  admin_ssh_public_key = var.admin_ssh_public_key
  subnet_id            = module.networking.subnet_ids["workload"]
  nic_name             = "nic-vm-workshop-dev"
  enable_public_ip     = false

  tags = { Environment = "dev" }
}
```

## Inputs

| Name | Beschreibung | Typ | Default |
|------|-------------|-----|---------|
| `resource_group_name` | Resource Group Name | `string` | – |
| `location` | Azure Region | `string` | – |
| `vm_name` | Name der VM | `string` | – |
| `vm_size` | VM-Größe | `string` | `"Standard_B2s"` |
| `admin_username` | Admin-User | `string` | – |
| `admin_ssh_public_key` | SSH Public Key | `string` | – |
| `subnet_id` | Subnet ID | `string` | – |
| `nic_name` | NIC Name | `string` | – |
| `enable_public_ip` | Public IP erstellen? | `bool` | `false` |
| `public_ip_name` | Public IP Name | `string` | `""` |
| `os_disk_type` | Disk-Typ | `string` | `"Premium_LRS"` |
| `source_image` | VM Image | `object` | Ubuntu 24.04 LTS |
| `tags` | Tags | `map(string)` | `{}` |

## Outputs

| Name | Beschreibung |
|------|-------------|
| `vm_id` | ID der VM |
| `vm_name` | Name der VM |
| `vm_private_ip` | Private IP |
| `vm_public_ip` | Public IP (oder null) |
| `nic_id` | ID der NIC |
