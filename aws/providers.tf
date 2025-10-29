provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment   = var.environment
      Project       = var.project_name
      ManagedBy     = "Terraform"
      CostCenter    = var.cost_center
      Owner         = var.owner
      CreatedDate   = formatdate("YYYY-MM-DD", timestamp())
    }
  }
}

provider "random" {}