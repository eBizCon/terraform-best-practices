terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.14"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

variable "subscription_id" {
  description = "Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
  default     = "germanywestcentral"
}

variable "project_name" {
  description = "Projektname für Ressourcen-Benennung"
  type        = string
  default     = "workshop"
}

provider "azurerm" {
  subscription_id = var.subscription_id

  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
}

resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

locals {
  name_prefix = "${var.project_name}-${random_string.suffix.result}"
  tags = {
    Environment = "dev"
    ManagedBy   = "Terraform"
    Project     = var.project_name
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}

resource "azurerm_service_plan" "main" {
  name                = "plan-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  os_type             = "Linux"
  sku_name            = "B1"
  tags                = local.tags
}

resource "azurerm_linux_web_app" "main" {
  name                = "app-${local.name_prefix}"
  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  service_plan_id     = azurerm_service_plan.main.id
  https_only          = true
  tags                = local.tags

  site_config {
    minimum_tls_version = "1.3"

    application_stack {
      docker_image_name = "mcr.microsoft.com/k8se/quickstart:latest"
    }
  }
}

output "resource_group_name" {
  value = azurerm_resource_group.main.name
}

output "app_url" {
  description = "URL des App Service – im Browser öffnen!"
  value       = "https://${azurerm_linux_web_app.main.default_hostname}"
}

output "app_name" {
  value = azurerm_linux_web_app.main.name
}
