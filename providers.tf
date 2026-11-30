# Terraform and AWS provider configuration

terraform {
  # 1.7.0+ needed for mock_provider in tests
  required_version = ">= 1.7.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote S3 backend example with DynamoDB locking (uncomment to use)
  # backend "s3" {
  #   bucket         = "my-terraform-state-bucket-unique-12345"
  #   key            = "mini-project/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-lock-table"
  #   encrypt        = true
  # }
}

# AWS provider and region
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}
