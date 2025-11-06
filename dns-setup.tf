resource "aws_route53_zone" "subdomain" {
  name    = "${var.environment}.kunjangada.me"
  comment = "Hosted zone for environment-specific subdomain"

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Environment = var.environment
    Component   = "dns"
  }
}

output "subdomain_name_servers" {
  value = aws_route53_zone.subdomain.name_servers
}
