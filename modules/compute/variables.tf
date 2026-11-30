# Compute module variables

variable "vpc_id" {
  description = "The VPC ID where the security group and EC2 instance will reside."
  type        = string
}

variable "subnet_id" {
  description = "The public subnet ID where the EC2 instance will be launched."
  type        = string
}

variable "instance_type" {
  description = "The EC2 instance type (e.g., t2.micro, t3.small)."
  type        = string
  default     = "t2.micro"
}

variable "server_name" {
  description = "Name tag for the EC2 instance."
  type        = string
  default     = "web-server"
}

variable "web_port" {
  description = "Port number for HTTP web traffic."
  type        = number
  default     = 80
}

variable "ssh_port" {
  description = "Port number for SSH administration."
  type        = number
  default     = 22
}

variable "environment" {
  description = "Environment name used in tags and naming."
  type        = string
  default     = "dev"
}

variable "tags" {
  description = "A map of tags to assign to compute resources."
  type        = map(string)
  default     = {}
}
