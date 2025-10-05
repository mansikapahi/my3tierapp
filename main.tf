terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "mansi-3tier-terraform-state"  # Replace with your S3 bucket name
    key    = "3tier/terraform.tfstate"
    region = "eu-central-1"
  }
}

provider "aws" {
  region = "eu-central-1"
  default_tags {
    tags = {
      Environment = var.environment
      Project     = "3-tier-app"
    }
  }
}

# Additional resources will be added in later steps (e.g., vpc.tf, web.tf)
