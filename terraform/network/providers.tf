terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  # Partial backend config: the details come from backend.hcl at init time
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region # from variables.tf, not hard-coded

  default_tags {
    tags = {
      Project   = "bankappkim"
      Owner     = "kim"
      ManagedBy = "Terraform"
    }
  }
}

