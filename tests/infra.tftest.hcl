# Native Terraform tests, run with: terraform test
# AWS is mocked, so no credentials or real resources are needed
# postive cases , -ve cases 
mock_provider "aws" {}

# The mock returns no availability zones, so fix them
override_data {
  target = module.network.data.aws_availability_zones.available
  values = {
    names = ["us-east-1a", "us-east-1b", "us-east-1c"]
  }
}

# Test 1: network settings, CIDR and subnets
run "validate_network_configuration" {
  command = plan

  variables {
    environment = "dev"
    network_config = {
      vpc_cidr             = "10.0.0.0/16"
      enable_dns_hostnames = true
      enable_dns_support   = true
      public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
      private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
    }
  }

  assert {
    condition     = module.network.vpc_cidr_block == "10.0.0.0/16"
    error_message = "VPC CIDR block does not match the expected configuration."
  }

  assert {
    condition     = length(module.network.public_subnet_ids) == 2
    error_message = "Expected exactly 2 public subnets to be planned."
  }

  assert {
    condition     = length(module.network.private_subnet_ids) == 2
    error_message = "Expected exactly 2 private subnets to be planned."
  }
}

# Test 2: private subnets must not assign public IPs
run "validate_private_subnets_are_private" {
  command = plan

  assert {
    condition     = module.network.private_subnets_assign_public_ip == false
    error_message = "Private subnets must not assign public IPs."
  }
}

# Test 3: database is private, encrypted and in the private subnets
run "validate_database_configuration" {
  command = plan

  assert {
    condition     = module.database.publicly_accessible == false
    error_message = "The database must not be publicly accessible."
  }

  assert {
    condition     = module.database.storage_encrypted == true
    error_message = "The database storage must be encrypted."
  }

  assert {
    condition     = module.database.db_name == "appdb"
    error_message = "The default database name should be appdb."
  }
}

# Test 4: validation rejects fewer than two private subnets
run "reject_single_private_subnet" {
  command = plan

  variables {
    network_config = {
      vpc_cidr             = "10.0.0.0/16"
      enable_dns_hostnames = true
      enable_dns_support   = true
      public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
      private_subnet_cidrs = ["10.0.11.0/24"]
    }
  }

  expect_failures = [var.network_config]
}

# Test 5: compute outputs and website URL
run "validate_compute_outputs" {
  command = plan

  variables {
    environment = "dev"
  }

  assert {
    condition     = startswith(output.website_url, "http://")
    error_message = "Website URL output must start with http://"
  }
}
