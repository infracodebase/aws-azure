variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption"
  type        = string
}

variable "db_password_secret_arn" {
  description = "ARN of the database password secret"
  type        = string
}

variable "s3_app_data_bucket_arn" {
  description = "ARN of the S3 app data bucket"
  type        = string
}

variable "efs_arn" {
  description = "ARN of the EFS file system"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "enable_detailed_monitoring" {
  description = "Enable detailed CloudWatch monitoring for RDS"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}