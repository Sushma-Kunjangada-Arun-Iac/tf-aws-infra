output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.csye6225.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.csye6225.cidr_block
}

output "public_subnet_ids" {
  description = "List of all public subnet IDs"
  value       = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  description = "List of all private subnet IDs"
  value       = [for s in aws_subnet.private : s.id]
}

output "internet_gateway_id" {
  description = "Internet Gateway ID"
  value       = aws_internet_gateway.igw.id
}

output "public_route_table_id" {
  description = "Public route table ID"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "Private route table ID"
  value       = aws_route_table.private.id
}

output "app_instance_id" {
  description = "EC2 instance ID"
  value       = aws_instance.app.id
}

output "app_public_ip" {
  description = "EC2 public IP"
  value       = aws_instance.app.public_ip
}

output "app_public_dns" {
  description = "EC2 public DNS"
  value       = aws_instance.app.public_dns
}

output "app_sg_id" {
  description = "App Security Group ID"
  value       = aws_security_group.app_sg.id
}
