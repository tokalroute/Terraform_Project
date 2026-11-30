# Root module: wires the network, compute and database modules together

# 1. Network module (VPC, public and private subnets)
module "network" {
  source = "./modules/network"

  vpc_cidr             = var.network_config.vpc_cidr
  enable_dns_hostnames = var.network_config.enable_dns_hostnames
  enable_dns_support   = var.network_config.enable_dns_support
  public_subnet_cidrs  = var.network_config.public_subnet_cidrs
  private_subnet_cidrs = var.network_config.private_subnet_cidrs
  environment          = var.environment
  tags                 = local.common_tags
}

# 2. Compute module (EC2 and Nginx), uses network outputs
module "compute" {
  source = "./modules/compute"

  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.public_subnet_ids[0] # First public subnet
  instance_type = local.selected_instance_type        # Size by workspace
  server_name   = var.compute_config.server_name
  web_port      = var.compute_config.web_port
  ssh_port      = var.compute_config.ssh_port
  environment   = var.environment
  tags          = local.common_tags

  # Wait for the network (internet gateway) to be ready
  depends_on = [module.network]
}

# 3. Database module (RDS PostgreSQL in private subnets)
module "database" {
  source = "./modules/database"

  vpc_id                    = module.network.vpc_id
  subnet_ids                = module.network.private_subnet_ids
  allowed_security_group_id = module.compute.security_group_id
  db_name                   = var.database_config.db_name
  username                  = var.database_config.username
  instance_class            = var.database_config.instance_class
  allocated_storage         = var.database_config.allocated_storage
  environment               = var.environment
  tags                      = local.common_tags
}

# Examples: refactoring and state migration

# Moved block (Terraform 1.1+): rename or move a resource without recreating it
# moved {
#   from = aws_instance.legacy_web
#   to   = module.compute.aws_instance.web
# }

# Import block (Terraform 1.5+): bring an existing cloud resource under Terraform
# import {
#   to = module.database.aws_db_instance.this
#   id = "my-existing-rds-instance-identifier"
# }
