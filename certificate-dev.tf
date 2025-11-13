# ============================================================
# DEV SSL CERTIFICATE (ACM) + DNS VALIDATION
# ============================================================

# Request ACM certificate for dev.kunjangada.me
resource "aws_acm_certificate" "dev_certificate" {
  domain_name       = "${var.environment}.kunjangada.me"
  validation_method = "DNS"

  tags = {
    Environment = var.environment
    Component   = "certificate"
  }
}

# Convert set → list so we can safely index
locals {
  dev_cert_validation = tolist(aws_acm_certificate.dev_certificate.domain_validation_options)[0]
}

# DNS validation record inside the existing hosted zone dev.kunjangada.me
resource "aws_route53_record" "dev_cert_validation" {
  zone_id = data.aws_route53_zone.subdomain.zone_id

  name    = local.dev_cert_validation.resource_record_name
  type    = local.dev_cert_validation.resource_record_type
  records = [local.dev_cert_validation.resource_record_value]
  ttl     = 60
}

# Wait for DNS validation to complete
resource "aws_acm_certificate_validation" "dev_cert_validation_complete" {
  certificate_arn         = aws_acm_certificate.dev_certificate.arn
  validation_record_fqdns = [aws_route53_record.dev_cert_validation.fqdn]
}

# ============================================================
# HTTPS Listener for DEV
# ============================================================
resource "aws_lb_listener" "webapp_https" {
  load_balancer_arn = aws_lb.webapp.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"

  certificate_arn = aws_acm_certificate_validation.dev_cert_validation_complete.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.webapp_tg.arn
  }

  depends_on = [
    aws_acm_certificate_validation.dev_cert_validation_complete
  ]
}
