# ============================================================
# ROUTE 53 CONFIGURATION (Reference existing subdomain zone)
# ============================================================

# ------------------------------------------------------------
# Read existing subdomain hosted zone (created once in dns-setup.tf)
# ------------------------------------------------------------
data "aws_route53_zone" "subdomain" {
  name = "${var.environment}.kunjangada.me"
}

# ------------------------------------------------------------
# Create A (Alias) record pointing to ALB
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
