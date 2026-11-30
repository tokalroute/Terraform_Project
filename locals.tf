# Local values: instance type per workspace and common tags

locals {
  # Instance type per workspace
  instance_type_map = {
    default = "t2.micro"
    dev     = "t2.micro"
    staging = "t3.small"
    prod    = "t3.medium"
  }

  # Pick instance type for the current workspace
  selected_instance_type = lookup(
    local.instance_type_map,
    terraform.workspace,
    "t2.micro" # Fallback if workspace is not in the map
  )

  # Common tags
  base_tags = {
    Project     = "terraform-aws-mini-project"
    ManagedBy   = "Terraform"
    Environment = var.environment
    Workspace   = terraform.workspace
  }

  extra_tags = {
    Owner      = "DevOps-Team"
    CostCenter = "Infrastructure"
  }

  # Merge base and extra tags
  common_tags = merge(local.base_tags, local.extra_tags)
}
