locals {
  environment = terraform.workspace != "default" ? terraform.workspace : var.environment
  suffix      = random_string.suffix.result
  name_prefix = "${var.project_name}-${local.environment}-${local.suffix}"

  default_tags = {
    Environment = local.environment
    Project     = var.project_name
    Workspace   = terraform.workspace
    ManagedBy   = "Terraform"
  }

  tags = merge(local.default_tags, var.common_tags)

  storage_account_name = "st${var.project_name}${local.environment}${local.suffix}"
}
