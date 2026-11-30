# Database module variables

variable "vpc_id" {
  description = "The VPC ID where the database security group will reside."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs for the database subnet group (at least two, in different AZs)."
  type        = list(string)
}

variable "allowed_security_group_id" {
  description = "Security group ID that is allowed to connect to the database."
  type        = string
}

variable "db_name" {
  description = "Name of the initial database."
  type        = string
  default     = "appdb"
}

variable "username" {
  description = "Master username of the database."
  type        = string
  default     = "dbadmin"
}

variable "db_port" {
  description = "Port the database listens on."
  type        = number
  default     = 5432
}

variable "engine_version" {
  description = "PostgreSQL engine version (major version picks the latest minor)."
  type        = string
  default     = "17"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB."
  type        = number
  default     = 20
}

variable "multi_az" {
  description = "Create a standby instance in another availability zone."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot when the database is destroyed."
  type        = bool
  default     = true
}

variable "deletion_protection" {
  description = "Protect the database from deletion."
  type        = bool
  default     = false
}

variable "environment" {
  description = "Environment name used in tags and naming."
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "A map of tags to assign to database resources."
  type        = map(string)
  default     = {}
}
