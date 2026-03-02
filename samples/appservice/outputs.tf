output "resource_group_name" {
  description = "Name der Resource Group"
  value       = azurerm_resource_group.main.name
}

output "app_url" {
  description = "URL des App Service – im Browser öffnen!"
  value       = module.appservice.app_url
}

output "app_name" {
  description = "Name des App Service"
  value       = module.appservice.app_name
}

output "service_plan_id" {
  description = "ID des App Service Plans"
  value       = module.appservice.service_plan_id
}

output "log_analytics_workspace_id" {
  description = "ID des Log Analytics Workspace (falls Monitoring aktiviert)"
  value       = module.appservice.log_analytics_workspace_id
}

output "environment" {
  description = "Aktives Environment"
  value       = local.environment
}
