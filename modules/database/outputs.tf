# Database module outputs

output "db_instance_id" {
  description = "The identifier of the RDS instance."
  value       = aws_db_instance.this.id
}

output "db_endpoint" {
  description = "The connection endpoint of the database (host:port)."
  value       = aws_db_instance.this.endpoint
}

output "db_name" {
  description = "The name of the initial database."
  value       = aws_db_instance.this.db_name
}

output "db_arn" {
  description = "The ARN of the RDS instance."
  value       = aws_db_instance.this.arn
}

output "master_user_secret_arn" {
  description = "The ARN of the Secrets Manager secret holding the master password."
  value       = one(aws_db_instance.this.master_user_secret[*].secret_arn)
}

output "security_group_id" {
  description = "The ID of the database security group."
  value       = aws_security_group.db_sg.id
}

output "storage_encrypted" {
  description = "Whether the database storage is encrypted."
  value       = aws_db_instance.this.storage_encrypted
}

output "publicly_accessible" {
  description = "Whether the database is publicly accessible."
  value       = aws_db_instance.this.publicly_accessible
}
