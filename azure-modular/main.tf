locals {
  common_tags = {
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "Terraform"
    CostCenter  = var.cost_center
    Owner       = var.owner
    CreatedDate = formatdate("YYYY-MM-DD", timestamp())
  }
}

# Networking Module
module "networking" {
  source = "../modules/azure/networking"

  project_name                  = var.project_name
  environment                   = var.environment
  location                      = var.location
  address_space                = var.address_space
  public_subnet_prefixes       = var.public_subnet_prefixes
  private_app_subnet_prefixes  = var.private_app_subnet_prefixes
  common_tags                  = local.common_tags
}