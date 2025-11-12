# ============================================================
# ROUTE 53 CONFIGURATION - USE EXISTING SUBDOMAIN ZONE
# ============================================================

# Fetch the existing hosted zone (created manually in AWS Console)
data "aws_route53_zone" "subdomain" {
  name         = "${var.environment}.kunjangada.me"
  private_zone = false
}

# ------------------------------------------------------------
# A-record alias (IPv4) → Application Load Balancer
# ------------------------------------------------------------
resource "aws_route53_record" "app_alias" {
  zone_id = data.aws_route53_zone.subdomain.zone_id
  name    = "${var.environment}.kunjangada.me"
  type    = "A"

  alias {
    name                   = aws_lb.webapp.dns_name
    zone_id                = aws_lb.webapp.zone_id
    evaluate_target_health = true
  }

  depends_on = [aws_lb.webapp]
}

# ------------------------------------------------------------
# AAAA-record alias (IPv6) → Application Load Balancer
# ------------------------------------------------------------
# resource "aws_route53_record" "app_alias_ipv6" {
#   zone_id = data.aws_route53_zone.subdomain.zone_id
#   name    = "${var.environment}.kunjangada.me"
#   type    = "AAAA"

#   alias {
#     name                   = aws_lb.webapp.dns_name
#     zone_id                = aws_lb.webapp.zone_id
#     evaluate_target_health = true
#   }

#   depends_on = [aws_lb.webapp]
# }
