# General Configuration
variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "West US 2"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "well-architected-app"
}

variable "owner" {
  description = "Resource owner"
  type        = string
  default     = "DevOps Team"
}

variable "cost_center" {
  description = "Cost center for billing"
  type        = string
  default     = "Engineering"
}

# Network Configuration
variable "address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "public_subnet_prefixes" {
  description = "Address prefixes for public subnets"
  type        = list(string)
  default     = ["10.1.1.0/24", "10.1.2.0/24"]
}

variable "private_app_subnet_prefixes" {
  description = "Address prefixes for private application subnets"
  type        = list(string)
  default     = ["10.1.11.0/24", "10.1.12.0/24"]
}

variable "private_db_subnet_prefixes" {
  description = "Address prefixes for private database subnets"
  type        = list(string)
  default     = ["10.1.21.0/24", "10.1.22.0/24"]
}

# Security Configuration
variable "enable_ddos_protection" {
  description = "Enable DDoS Protection Standard"
  type        = bool
  default     = false
}

variable "enable_defender" {
  description = "Enable Azure Defender"
  type        = bool
  default     = true
}

# Application Configuration
variable "app_image" {
  description = "Docker image for the application"
  type        = string
  default     = "nginx:latest"
}

variable "app_port" {
  description = "Port for the application"
  type        = number
  default     = 80
}

variable "container_cpu" {
  description = "CPU allocation for containers"
  type        = number
  default     = 1
}

variable "container_memory" {
  description = "Memory allocation for containers in GB"
  type        = number
  default     = 2
}

variable "min_replicas" {
  description = "Minimum number of container replicas"
  type        = number
  default     = 2
}

variable "max_replicas" {
  description = "Maximum number of container replicas"
  type        = number
  default     = 10
}

# Database Configuration
variable "mysql_sku_name" {
  description = "MySQL SKU name"
  type        = string
  default     = "GP_Standard_D2ds_v4"
}

variable "mysql_storage_mb" {
  description = "MySQL storage in MB"
  type        = number
  default     = 102400  # 100GB
}

variable "mysql_version" {
  description = "MySQL version"
  type        = string
  default     = "8.0.21"
}

variable "backup_retention_days" {
  description = "Database backup retention period in days"
  type        = number
  default     = 7
}

# Monitoring Configuration
variable "log_retention_days" {
  description = "Log Analytics workspace retention period in days"
  type        = number
  default     = 30
}