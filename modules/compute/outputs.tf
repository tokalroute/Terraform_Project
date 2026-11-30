# Compute module outputs

output "instance_id" {
  description = "The ID of the EC2 instance."
  value       = aws_instance.web.id
}

output "public_ip" {
  description = "The public IP address of the web server instance."
  value       = aws_instance.web.public_ip
}

output "private_ip" {
  description = "The private IP address of the web server instance."
  value       = aws_instance.web.private_ip
}

output "security_group_id" {
  description = "The ID of the security group attached to the instance."
  value       = aws_security_group.web_sg.id
}
