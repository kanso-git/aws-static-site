##############################################
# 00-provider.tf
# Terraform and AWS provider configuration
# ------------------------------------------
# - Defines Terraform version and required providers
# - Configures primary AWS provider (regional)
# - Adds ACM provider (for CloudFront SSL)
# - References backend configuration (defined in backend.tf)
##############################################

terraform {
  required_version = ">= 1.8.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.16"
    }
  }

  # Backend will be configured separately in backend.tf and backend.conf
}

##############################################
# Default AWS provider
# - Used for Route53, S3, CloudFront, etc.
# - Region controlled by `var.aws_region`
##############################################

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.domain_name
      ManagedBy   = "Terraform"
      Environment = "production"
    }
  }
}

##############################################
# Secondary AWS provider (ACM)
# - CloudFront requires certificates in us-east-1
# - Region controlled by `var.acm_region`
##############################################

provider "aws" {
  alias  = "acm"
  region = var.acm_region

  default_tags {
    tags = {
      Project     = var.domain_name
      ManagedBy   = "Terraform"
      Environment = "production"
    }
  }
}
