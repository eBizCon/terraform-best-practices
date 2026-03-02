variable "resource_group_name" {
  description = "Name der Resource Group"
  type        = string
}

variable "location" {
  description = "Azure Region"
  type        = string
}

variable "service_plan_name" {
  description = "Name des App Service Plans"
  type        = string
}

variable "sku_name" {
  description = "SKU des App Service Plans (z.B. B1, S1, P1v3)"
  type        = string
  default     = "B1"

  validation {
    condition     = can(regex("^(F1|B[1-3]|S[1-3]|P[1-3]v[2-3])$", var.sku_name))
    error_message = "SKU muss ein gültiger App Service Plan SKU sein (z.B. F1, B1, S1, P1v3)."
  }
}

variable "app_name" {
  description = "Name des App Service (muss global eindeutig sein)"
  type        = string
}

variable "docker_image_name" {
  description = "Docker Image für den App Service"
  type        = string
  default     = "mcr.microsoft.com/k8se/quickstart:latest"
}

variable "minimum_tls_version" {
  description = "Minimale TLS-Version"
  type        = string
  default     = "1.3"
}

variable "health_check_path" {
  description = "Pfad für den Health Check (leer = deaktiviert)"
  type        = string
  default     = ""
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

variable "app_settings" {
  description = "Zusätzliche App Settings für den App Service"
  type        = map(string)
  default     = {}
}

variable "enable_monitoring" {
  description = "Ob Log Analytics und Application Insights erstellt werden sollen"
  type        = bool
  default     = false
}

variable "log_analytics_workspace_name" {
  description = "Name des Log Analytics Workspace"
  type        = string
  default     = ""
}

variable "application_insights_name" {
  description = "Name der Application Insights Ressource"
  type        = string
  default     = ""
}

variable "log_retention_days" {
  description = "Aufbewahrungsdauer für Logs in Tagen"
  type        = number
  default     = 30
}

variable "enable_autoscaling" {
  description = "Ob Autoscaling aktiviert werden soll"
  type        = bool
  default     = false
}

variable "autoscale_name" {
  description = "Name der Autoscale-Einstellung"
  type        = string
  default     = ""
}

variable "autoscale_min_count" {
  description = "Minimale Anzahl von Instanzen"
  type        = number
  default     = 1
}

variable "autoscale_max_count" {
  description = "Maximale Anzahl von Instanzen"
  type        = number
  default     = 3
}

variable "autoscale_default_count" {
  description = "Standard-Anzahl von Instanzen"
  type        = number
  default     = 1
}

variable "autoscale_cpu_threshold_up" {
  description = "CPU-Schwellenwert für Scale-Out (in Prozent)"
  type        = number
  default     = 70
}

variable "autoscale_cpu_threshold_down" {
  description = "CPU-Schwellenwert für Scale-In (in Prozent)"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags für alle Ressourcen"
  type        = map(string)
  default     = {}
}
