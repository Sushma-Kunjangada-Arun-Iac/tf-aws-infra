# ============================================================
# APPLICATION LOAD BALANCER CONFIGURATION
# ============================================================

# ---------------- Application Load Balancer ----------------
resource "aws_lb" "webapp" {
  name               = "webapp-alb-${var.environment}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb_sg.id]
  subnets            = [for s in aws_subnet.public : s.id]
  ip_address_type    = "ipv4"

  enable_deletion_protection = false

  tags = {
    Name        = "webapp-alb-${var.environment}"
    Environment = var.environment
    Component   = "load-balancer"
  }
}

# ---------------- Target Group ----------------
resource "aws_lb_target_group" "webapp_tg" {
  name        = "webapp-tg-${var.environment}-${var.name_suffix}"
  port        = var.app_port
  protocol    = "HTTP"
  vpc_id      = aws_vpc.csye6225.id
  target_type = "instance"

  health_check {
    path                = "/healthz"
    protocol            = "HTTP"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name        = "webapp-tg-${var.environment}-${var.name_suffix}"
    Environment = var.environment
    Component   = "target-group"
  }
}

# ---------------- Listener ----------------
resource "aws_lb_listener" "webapp_listener" {
  load_balancer_arn = aws_lb.webapp.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.webapp_tg.arn
  }
}


# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.webapp.arn
#   port              = 443
#   protocol          = "HTTPS"
#   ssl_policy        = "ELBSecurityPolicy-2016-08"
#   certificate_arn   = var.acm_certificate_arn

#   default_action {
#     type = "forward"
#     target_group_arn = aws_lb_target_group.webapp.arn
#   }
# }
