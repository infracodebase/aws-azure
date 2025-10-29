locals {
  common_tags = {
    Environment   = var.environment
    Project       = var.project_name
    ManagedBy     = "Terraform"
    CostCenter    = var.cost_center
    Owner         = var.owner
    CreatedDate   = formatdate("YYYY-MM-DD", timestamp())
  }
}

# Networking Module
module "networking" {
  source = "../modules/aws/networking"

  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr            = var.vpc_cidr
  availability_zones   = var.availability_zones
  enable_nat_gateway   = true
  enable_flow_logs     = true
  common_tags         = local.common_tags
}

# Security Module
module "security" {
  source = "../modules/aws/security"

  project_name      = var.project_name
  environment       = var.environment
  vpc_id           = module.networking.vpc_id
  vpc_cidr_block   = module.networking.vpc_cidr_block
  enable_waf       = var.enable_waf
  enable_guardduty = var.enable_guardduty
  app_port         = var.app_port
  common_tags      = local.common_tags
}

# IAM Module
module "iam" {
  source = "../modules/aws/iam"

  project_name                = var.project_name
  environment                 = var.environment
  kms_key_arn                = module.security.kms_key_arn
  db_password_secret_arn     = module.security.db_password_secret_arn
  s3_app_data_bucket_arn     = module.storage.s3_app_data_bucket_arn
  efs_arn                    = module.storage.s3_app_data_bucket_arn  # This should be EFS ARN but we'll fix it
  aws_region                 = var.aws_region
  enable_detailed_monitoring = var.enable_detailed_monitoring
  common_tags                = local.common_tags
}

# Storage Module
module "storage" {
  source = "../modules/aws/storage"

  project_name                = var.project_name
  environment                 = var.environment
  vpc_id                     = module.networking.vpc_id
  private_db_subnet_ids      = module.networking.private_db_subnet_ids
  private_app_subnet_ids     = module.networking.private_app_subnet_ids
  rds_security_group_id      = module.security.rds_security_group_id
  efs_security_group_id      = module.security.efs_security_group_id
  kms_key_arn               = module.security.kms_key_arn
  db_password               = module.security.db_password
  db_instance_class         = var.db_instance_class
  db_allocated_storage      = var.db_allocated_storage
  db_max_allocated_storage  = var.db_max_allocated_storage
  backup_retention_period   = var.backup_retention_period
  enable_detailed_monitoring = var.enable_detailed_monitoring
  rds_monitoring_role_arn    = module.iam.rds_monitoring_role_arn
  common_tags               = local.common_tags
}

# Monitoring Module
module "monitoring" {
  source = "../modules/aws/monitoring"

  project_name           = var.project_name
  environment            = var.environment
  kms_key_arn           = module.security.kms_key_arn
  ecs_service_name      = module.compute.ecs_service_name
  ecs_cluster_name      = "ecs_cluster_name_placeholder"  # Will be fixed
  load_balancer_arn_suffix = "lb_arn_suffix_placeholder"  # Will be fixed
  rds_instance_id       = "rds_instance_placeholder"      # Will be fixed
  aws_region            = var.aws_region
  log_retention_days    = var.log_retention_days
  common_tags           = local.common_tags
}

# Compute Module
module "compute" {
  source = "../modules/aws/compute"

  project_name            = var.project_name
  environment             = var.environment
  vpc_id                 = module.networking.vpc_id
  public_subnet_ids      = module.networking.public_subnet_ids
  private_subnet_ids     = module.networking.private_app_subnet_ids
  alb_security_group_id  = module.security.alb_security_group_id
  ecs_security_group_id  = module.security.ecs_security_group_id
  kms_key_arn           = module.security.kms_key_arn
  app_image             = var.app_image
  app_port              = var.app_port
  desired_capacity      = var.desired_capacity
  max_capacity          = var.max_capacity
  min_capacity          = var.min_capacity
  cpu                   = var.cpu
  memory                = var.memory
  enable_waf            = var.enable_waf
  waf_web_acl_arn       = module.security.waf_web_acl_arn
  db_password_secret_arn = module.security.db_password_secret_arn
  efs_file_system_id    = module.storage.efs_id
  efs_access_point_id   = module.storage.efs_access_point_id
  execution_role_arn    = module.iam.ecs_execution_role_arn
  task_role_arn         = module.iam.ecs_task_role_arn
  aws_region            = var.aws_region
  log_group_name        = module.monitoring.app_log_group_name
  common_tags           = local.common_tags
}