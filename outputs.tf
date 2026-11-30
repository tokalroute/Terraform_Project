# Root outputs

# VPC ID
output "vpc_id" {
  description = "The ID of the provisioned Virtual Private Cloud (VPC)."
  value       = module.network.vpc_id
}

# Public subnet IDs
output "public_subnet_ids" {
  description = "List of public subnet IDs created in different Availability Zones."
  value       = module.network.public_subnet_ids
}

# EC2 public IP
output "ec2_public_ip" {
  description = "The public IPv4 address assigned to the EC2 web server."
  value       = module.compute.public_ip
}

# Website URL
output "website_url" {
  description = "The live HTTP URL to access the deployed Nginx web application."
  value       = "http://${module.compute.public_ip}"
}

# Private subnet IDs
output "private_subnet_ids" {
  description = "List of private subnet IDs used by the database."
  value       = module.network.private_subnet_ids
}

# Database endpoint (reachable only from inside the VPC)
output "db_endpoint" {
  description = "The private connection endpoint of the RDS PostgreSQL database."
  value       = module.database.db_endpoint
}

# Database name
output "db_name" {
  description = "The name of the initial database."
  value       = module.database.db_name
}

# Secret holding the database master password
output "db_master_user_secret_arn" {
  description = "The ARN of the Secrets Manager secret holding the database master password."
  value       = module.database.master_user_secret_arn
}
