resource "random_string" "suffix" {
  length  = 4
  special = false
  upper   = false
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.name_prefix}"
  location = var.location
  tags     = local.tags
}

module "appservice" {
  source = "../../modules/appservice"

  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  service_plan_name   = "plan-${local.name_prefix}"
  app_name            = "app-${local.name_prefix}"
  sku_name            = local.sku_name
  docker_image_name   = var.docker_image_name
  health_check_path   = var.health_check_path
  ip_restrictions     = var.ip_restrictions

  enable_monitoring            = var.enable_monitoring
  log_analytics_workspace_name = "log-${local.name_prefix}"
  application_insights_name    = "appi-${local.name_prefix}"

  enable_autoscaling      = var.enable_autoscaling
  autoscale_name          = "autoscale-${local.name_prefix}"
  autoscale_min_count     = var.autoscale_min_count
  autoscale_max_count     = var.autoscale_max_count
  autoscale_default_count = var.autoscale_min_count

  tags = local.tags
}
