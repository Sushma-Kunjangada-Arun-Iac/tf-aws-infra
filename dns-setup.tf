# ============================================================
# ONE-TIME DNS SETUP (Run once manually)
# ============================================================

resource "aws_route53_zone" "subdomain" {
  name    = "${var.environment}.kunjangada.me"
  comment = "Hosted zone for environment-specific subdomain"
  tags = {
    Environment = var.environment
    Component   = "dns"
  }

  lifecycle {
    prevent_destroy = true
  }
}

output "subdomain_name_servers" {
  description = "Name servers for the subdomain"
  value       = aws_route53_zone.subdomain.name_servers
}
