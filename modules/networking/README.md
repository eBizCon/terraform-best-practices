# Networking Module

Erstellt die Netzwerk-Infrastruktur: Virtual Network, Subnets, Network Security Group mit Regeln.

## Verwendung

```hcl
module "networking" {
  source = "../modules/networking"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  vnet_name           = "vnet-workshop-dev"
  address_space       = ["10.0.0.0/16"]

  subnet_prefixes = {
    "workload"   = "10.0.1.0/24"
    "management" = "10.0.2.0/24"
  }

  nsg_name = "nsg-workshop-dev"

  nsg_rules = {
    allow_ssh = {
      priority                   = 100
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "22"
      source_address_prefix      = "VirtualNetwork"
      destination_address_prefix = "*"
      description                = "SSH aus VNet erlauben"
    }
  }

  nsg_subnet_associations = {
    workload = "workload"
  }

  tags = { Environment = "dev" }
}
```

## Inputs

| Name | Beschreibung | Typ | Default |
|------|-------------|-----|---------|
| `resource_group_name` | Resource Group Name | `string` | – |
| `location` | Azure Region | `string` | – |
| `vnet_name` | Name des VNets | `string` | – |
| `address_space` | CIDR des VNets | `list(string)` | – |
| `subnet_prefixes` | Subnets als Map | `map(string)` | – |
| `nsg_name` | Name der NSG | `string` | – |
| `nsg_rules` | NSG-Regeln | `map(object)` | `{}` |
| `nsg_subnet_associations` | NSG-Zuweisungen | `map(string)` | `{}` |
| `tags` | Tags | `map(string)` | `{}` |

## Outputs

| Name | Beschreibung |
|------|-------------|
| `vnet_id` | ID des Virtual Networks |
| `vnet_name` | Name des Virtual Networks |
| `subnet_ids` | Map der Subnet-IDs |
| `nsg_id` | ID der NSG |
