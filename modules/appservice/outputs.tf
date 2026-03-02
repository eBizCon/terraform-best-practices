output "service_plan_id" {
  description = "ID des App Service Plans"
  value       = azurerm_service_plan.this.id
}

output "service_plan_name" {
  description = "Name des App Service Plans"
  value       = azurerm_service_plan.this.name
}

output "app_id" {
  description = "ID des App Service"
  value       = azurerm_linux_web_app.this.id
}

output "app_name" {
  description = "Name des App Service"
  value       = azurerm_linux_web_app.this.name
}

output "app_url" {
  description = "URL des App Service"
  value       = "https://${azurerm_linux_web_app.this.default_hostname}"
}

output "app_default_hostname" {
  description = "Default Hostname des App Service"
  value       = azurerm_linux_web_app.this.default_hostname
}

output "application_insights_connection_string" {
  description = "Connection String von Application Insights (falls aktiviert)"
  value       = var.enable_monitoring ? azurerm_application_insights.this[0].connection_string : null
  sensitive   = true
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation Key von Application Insights (falls aktiviert)"
  value       = var.enable_monitoring ? azurerm_application_insights.this[0].instrumentation_key : null
  sensitive   = true
}

output "log_analytics_workspace_id" {
  description = "ID des Log Analytics Workspace (falls aktiviert)"
  value       = var.enable_monitoring ? azurerm_log_analytics_workspace.this[0].id : null
}
