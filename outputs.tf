# outputs.tf
# ---------------- VPC & Networking ----------------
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

# ---------------- Security Groups ----------------
output "app_sg_id" {
  value = aws_security_group.app_sg.id
}

output "lb_sg_id" {
  value = aws_security_group.lb_sg.id
}

# ---------------- Application & Infrastructure ----------------
# EC2 instances are now managed by an Auto Scaling Group.
# Hence we no longer output individual instance_id or public_ip.

# Load Balancer DNS (public entry point)
output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.webapp.dns_name
}

# Health check endpoint (use this in Postman or browser)
output "healthz_url" {
  description = "Public health check endpoint for the web application"
  value       = "http://${aws_lb.webapp.dns_name}/healthz"
}

# ---------------- S3 & Database ----------------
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
