variable "subscription_id" {
  description = "Die Azure Subscription ID"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
  default     = "germanywestcentral"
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

variable "sku_name" {
  description = "SKU des App Service Plans (z.B. B1, S1, P1v3)"
  type        = string
  default     = "B1"
}

variable "docker_image_name" {
  description = "Docker Image für den App Service"
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "health_check_path" {
  description = "Pfad für den Health Check (leer = deaktiviert)"
  type        = string
  default     = ""
}

variable "enable_monitoring" {
  description = "Log Analytics und Application Insights erstellen"
  type        = bool
  default     = false
}

variable "enable_autoscaling" {
  description = "Autoscaling für den App Service Plan aktivieren"
  type        = bool
  default     = false
}

variable "autoscale_min_count" {
  description = "Minimale Instanzen bei Autoscaling"
  type        = number
  default     = 1
}

variable "autoscale_max_count" {
  description = "Maximale Instanzen bei Autoscaling"
  type        = number
  default     = 3
}

variable "ip_restrictions" {
  description = "Map von IP-Restrictions für den App Service"
  type = map(object({
    ip_address = string
    action     = string
    name       = string
  }))
  default = {}
}

variable "common_tags" {
  description = "Zusätzliche Tags"
  type        = map(string)
  default     = {}
}
