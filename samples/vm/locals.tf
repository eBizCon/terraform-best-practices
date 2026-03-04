locals {
  environment = terraform.workspace != "default" ? terraform.workspace : var.environment
  suffix      = random_string.suffix.result
  name_prefix = "${var.project_name}-${local.environment}-${local.suffix}"

  default_tags = {
    Environment = local.environment
    Project     = var.project_name
    Workspace   = terraform.workspace
    ManagedBy   = "Terraform"
  }

  tags = merge(local.default_tags, var.common_tags)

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
      description                = "SSH-Zugriff aus dem VNet erlauben"
    }
    deny_all_inbound = {
      priority                   = 4096
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "*"
      source_port_range          = "*"
      destination_port_range     = "*"
      source_address_prefix      = "*"
      destination_address_prefix = "*"
      description                = "Allen eingehenden Traffic blockieren"
    }
  }
}
