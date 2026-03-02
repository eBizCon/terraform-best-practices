variable "resource_group_name" {
  description = "Name der Resource Group, in der die Netzwerk-Ressourcen erstellt werden"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "vnet_name" {
  description = "Name des Virtual Networks"
  type        = string
}

variable "address_space" {
  description = "Adressraum des Virtual Networks in CIDR-Notation"
  type        = list(string)
}

variable "subnet_prefixes" {
  description = "Map der Subnet-Namen zu ihren CIDR-Bereichen"
  type        = map(string)
}

variable "nsg_name" {
  description = "Name der Network Security Group"
  type        = string
}

variable "nsg_rules" {
  description = "Map der NSG-Regeln"
  type = map(object({
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
    description                = string
  }))
  default = {}
}

variable "nsg_subnet_associations" {
  description = "Map von Bezeichnern zu Subnet-Keys, denen die NSG zugewiesen werden soll"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags für alle Netzwerk-Ressourcen"
  type        = map(string)
  default     = {}
}
