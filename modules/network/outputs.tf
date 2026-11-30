# Network module outputs

output "vpc_id" {
  description = "The ID of the VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets."
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets."
  value       = aws_subnet.private[*].id
}

output "private_route_table_id" {
  description = "The ID of the private routing table."
  value       = aws_route_table.private.id
}

output "private_subnets_assign_public_ip" {
  description = "Whether any private subnet assigns public IPs on launch (should be false)."
  value       = anytrue(aws_subnet.private[*].map_public_ip_on_launch)
}

output "internet_gateway_id" {
  description = "The ID of the Internet Gateway."
  value       = aws_internet_gateway.main.id
}

output "public_route_table_id" {
  description = "The ID of the public routing table."
  value       = aws_route_table.public.id
}
