# App Service Modul

Erstellt einen Azure App Service (Linux) mit optionalem Monitoring und Autoscaling.

## Ressourcen

- `azurerm_service_plan` – App Service Plan (Linux)
- `azurerm_linux_web_app` – Linux Web App mit Container-Image
- `azurerm_log_analytics_workspace` – Log Analytics (optional)
- `azurerm_application_insights` – Application Insights (optional)
- `azurerm_monitor_autoscale_setting` – Autoscaling-Regeln (optional)

## Verwendung

```hcl
module "appservice" {
  source = "../modules/appservice"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  service_plan_name   = "plan-workshop-dev"
  app_name            = "app-workshop-dev"
  sku_name            = "B1"
  docker_image_name   = "mcr.microsoft.com/k8se/quickstart:latest"

  enable_monitoring            = true
  log_analytics_workspace_name = "log-workshop-dev"
  application_insights_name    = "appi-workshop-dev"

  enable_autoscaling  = true
  autoscale_name      = "autoscale-workshop-dev"
  autoscale_min_count = 1
  autoscale_max_count = 3

  tags = { Environment = "dev" }
}
```

## Inputs

| Name | Beschreibung | Typ | Default |
|------|-------------|-----|---------|
| `resource_group_name` | Name der Resource Group | `string` | – |
| `location` | Azure Region | `string` | – |
| `service_plan_name` | Name des App Service Plans | `string` | – |
| `sku_name` | SKU (z.B. B1, S1, P1v3) | `string` | `"B1"` |
| `app_name` | Name des App Service | `string` | – |
| `docker_image_name` | Container Image | `string` | `"mcr.microsoft.com/k8se/quickstart:latest"` |
| `minimum_tls_version` | Minimale TLS-Version | `string` | `"1.3"` |
| `health_check_path` | Health Check Pfad | `string` | `""` |
| `ip_restrictions` | IP-Restrictions | `map(object)` | `{}` |
| `app_settings` | App Settings | `map(string)` | `{}` |
| `enable_monitoring` | Monitoring aktivieren | `bool` | `false` |
| `enable_autoscaling` | Autoscaling aktivieren | `bool` | `false` |
| `autoscale_min_count` | Min. Instanzen | `number` | `1` |
| `autoscale_max_count` | Max. Instanzen | `number` | `3` |

## Outputs

| Name | Beschreibung |
|------|-------------|
| `app_url` | URL des App Service |
| `app_name` | Name des App Service |
| `service_plan_id` | ID des App Service Plans |
| `application_insights_connection_string` | Connection String (falls Monitoring aktiviert) |
| `log_analytics_workspace_id` | Log Analytics Workspace ID (falls Monitoring aktiviert) |
