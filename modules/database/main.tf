# Database module: RDS PostgreSQL in private subnets

# 1. Security group: only the allowed security group can reach the database
resource "aws_security_group" "db_sg" {
  name_prefix = "${var.environment}-db-sg-"
  description = "Allow PostgreSQL access only from the application security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "PostgreSQL from the application security group"
    from_port       = var.db_port
    to_port         = var.db_port
    protocol        = "tcp"
    security_groups = [var.allowed_security_group_id]
  }

  tags = merge(
    var.tags,
    {
      Name        = "sg-${var.environment}-db"
      Environment = var.environment
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# 2. Subnet group: places the database in the private subnets
resource "aws_db_subnet_group" "this" {
  name_prefix = "dbsubnet-${var.environment}-"
  description = "Private subnets for the ${var.environment} database"
  subnet_ids  = var.subnet_ids

  tags = merge(
    var.tags,
    {
      Name        = "dbsubnet-${var.environment}"
      Environment = var.environment
    }
  )
}

# 3. RDS instance: private, encrypted, password managed by Secrets Manager
resource "aws_db_instance" "this" {
  identifier_prefix = "rds-${var.environment}-"

  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  db_name  = var.db_name
  username = var.username
  port     = var.db_port

  # AWS generates and stores the master password in Secrets Manager
  manage_master_user_password = true

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  publicly_accessible    = false
  multi_az               = var.multi_az

  backup_retention_period    = 1
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  # Demo defaults: allow terraform destroy without a final snapshot
  skip_final_snapshot = var.skip_final_snapshot
  deletion_protection = var.deletion_protection

  tags = merge(
    var.tags,
    {
      Name        = "rds-${var.environment}-postgres"
      Environment = var.environment
    }
  )
}
