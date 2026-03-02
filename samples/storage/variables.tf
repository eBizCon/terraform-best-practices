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

variable "account_replication_type" {
  description = "Replikationstyp (LRS, GRS, RAGRS, ZRS)"
  type        = string
  default     = "LRS"
}

variable "containers" {
  description = "Map von Blob-Containern"
  type = map(object({
    access_type = string
  }))
  default = {
    "data" = { access_type = "private" }
  }
}

variable "enable_versioning" {
  description = "Blob-Versionierung aktivieren"
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Zusätzliche Tags"
  type        = map(string)
  default     = {}
}
