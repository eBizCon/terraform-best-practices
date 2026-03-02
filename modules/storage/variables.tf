variable "resource_group_name" {
  description = "Name der Resource Group"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "storage_account_name" {
  description = "Name des Storage Accounts (3-24 Zeichen, nur Kleinbuchstaben und Zahlen)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "Storage Account Name darf nur Kleinbuchstaben und Zahlen enthalten (3-24 Zeichen)."
  }
}

variable "account_tier" {
  description = "Performance-Tier des Storage Accounts (Standard oder Premium)"
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.account_tier)
    error_message = "Account Tier muss 'Standard' oder 'Premium' sein."
  }
}

variable "account_replication_type" {
  description = "Replikationstyp (LRS, GRS, RAGRS, ZRS)"
  type        = string
  default     = "LRS"

  validation {
    condition     = contains(["LRS", "GRS", "RAGRS", "ZRS"], var.account_replication_type)
    error_message = "Replikationstyp muss LRS, GRS, RAGRS oder ZRS sein."
  }
}

variable "containers" {
  description = "Map von Blob-Containern die erstellt werden sollen"
  type = map(object({
    access_type = string
  }))
  default = {}
}

variable "enable_versioning" {
  description = "Ob Blob-Versionierung aktiviert werden soll"
  type        = bool
  default     = false
}

variable "enable_https_only" {
  description = "Ob nur HTTPS-Zugriff erlaubt ist"
  type        = bool
  default     = true
}

variable "min_tls_version" {
  description = "Minimale TLS-Version"
  type        = string
  default     = "TLS1_2"
}

variable "tags" {
  description = "Tags für alle Ressourcen"
  type        = map(string)
  default     = {}
}
