# Root input variables

# AWS region
variable "aws_region" {
  description = "The AWS Region where resources will be provisioned."
  type        = string
  default     = "us-east-1"

  # Must look like an AWS region name
  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-\\d{1}$", var.aws_region))
    error_message = "The aws_region must be a valid AWS region name format, e.g., us-east-1, eu-west-1."
  }
}

# Environment
variable "environment" {
  description = "Deployment environment name (e.g., dev, staging, prod)."
  type        = string
  default     = "dev"

  # Only allowed values
  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "The environment variable must be one of: dev, staging, prod."
  }
}

# Network configuration object
variable "network_config" {
  description = "Complex object containing VPC and Subnet network configurations."
  type = object({
    vpc_cidr             = string
    enable_dns_hostnames = bool
    enable_dns_support   = bool
    public_subnet_cidrs  = list(string)
    private_subnet_cidrs = list(string)
  })
  default = {
    vpc_cidr             = "10.0.0.0/16"
    enable_dns_hostnames = true
    enable_dns_support   = true
    public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
    private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]
  }

  # VPC CIDR must be valid
  validation {
    condition     = can(cidrhost(var.network_config.vpc_cidr, 0))
    error_message = "The vpc_cidr must be a valid IPv4 CIDR block (e.g., 10.0.0.0/16)."
  }

  # At least two subnets to span availability zones
  validation {
    condition     = length(var.network_config.public_subnet_cidrs) >= 2
    error_message = "At least two public subnet CIDR blocks must be defined."
  }

  # RDS needs at least two private subnets in different availability zones
  validation {
    condition     = length(var.network_config.private_subnet_cidrs) >= 2
    error_message = "At least two private subnet CIDR blocks must be defined."
  }
}

# Compute configuration object
variable "compute_config" {
  description = "Complex object containing compute instance configuration options."
  type = object({
    server_name = string
    web_port    = number
    ssh_port    = number
  })
  default = {
    server_name = "web-server"
    web_port    = 80
    ssh_port    = 22
  }

  # Web port must be in the valid range
  validation {
    condition     = var.compute_config.web_port > 0 && var.compute_config.web_port <= 65535
    error_message = "The web_port must be a valid port number between 1 and 65535."
  }
}

# Database configuration object
variable "database_config" {
  description = "Complex object containing RDS PostgreSQL configuration options."
  type = object({
    db_name           = string
    username          = string
    instance_class    = string
    allocated_storage = number
  })
  default = {
    db_name           = "appdb"
    username          = "dbadmin"
    instance_class    = "db.t3.micro"
    allocated_storage = 20
  }

  # Database name: letters, digits and underscores, starting with a letter
  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,62}$", var.database_config.db_name))
    error_message = "The db_name must start with a letter and contain only letters, digits and underscores."
  }

  # Storage must be at least 20 GiB for gp3
  validation {
    condition     = var.database_config.allocated_storage >= 20
    error_message = "The allocated_storage must be at least 20 GiB."
  }
}
