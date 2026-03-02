variable "subscription_id" {
  description = "Die Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
  default     = "westeurope"
}

variable "environment" {
  description = "Umgebungsname (z.B. dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Environment muss 'dev', 'staging' oder 'prod' sein."
  }
}

variable "project_name" {
  description = "Projektname für die Ressourcen-Benennung"
  type        = string
  default     = "workshop"

  validation {
    condition     = can(regex("^[a-z0-9]{3,12}$", var.project_name))
    error_message = "Projektname: nur Kleinbuchstaben und Zahlen (3-12 Zeichen)."
  }
}

variable "address_space" {
  description = "Adressraum des Virtual Networks in CIDR-Notation"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_prefixes" {
  description = "Map der Subnet-Namen zu ihren CIDR-Bereichen"
  type        = map(string)
  default = {
    "workload"   = "10.0.1.0/24"
    "management" = "10.0.2.0/24"
  }
}

variable "vm_size" {
  description = "Größe der Azure Virtual Machine"
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Administrator-Benutzername für die VM"
  type        = string
  default     = "azureadmin"
}

variable "admin_ssh_public_key" {
  description = "Öffentlicher SSH-Schlüssel für den VM-Zugang"
  type        = string
  sensitive   = true
}

variable "enable_public_ip" {
  description = "Ob eine öffentliche IP-Adresse für die VM erstellt werden soll"
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Zusätzliche Tags"
  type        = map(string)
  default     = {}
}
