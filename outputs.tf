# outputs.tf
output "vpc_id" {
  value = aws_vpc.csye6225.id
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]
}

output "private_subnet_ids" {
  value = [for s in aws_subnet.private : s.id]
}

output "public_route_table_id" {
  value = aws_route_table.public.id
}

output "private_route_table_id" {
  value = aws_route_table.private.id
}

output "internet_gateway_id" {
  value = aws_internet_gateway.igw.id
}

output "app_sg_id" {
  value = aws_security_group.app_sg.id
}

output "instance_id" {
  value = aws_instance.app.id
}

output "public_ip" {
  value = aws_instance.app.public_ip
}

output "healthz_url" {
  value = "http://${aws_instance.app.public_ip}:${var.app_port}/healthz"
}

output "s3_bucket_name" {
  description = "UUID S3 bucket for product images"
  value       = aws_s3_bucket.images.bucket
}

output "rds_endpoint" {
  description = "RDS hostname"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  value = aws_db_instance.main.port
}

