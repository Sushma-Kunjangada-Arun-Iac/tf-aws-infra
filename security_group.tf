# security_group.tf
# ============================================================
# SECURITY GROUPS FOR LOAD BALANCER AND WEB APPLICATION
# ============================================================

# ------------------------------------------------------------
# Load Balancer Security Group (Public)
# ------------------------------------------------------------
resource "aws_security_group" "lb_sg" {
  name        = "lb-sg-${var.environment}"
  description = "Allow inbound HTTP/HTTPS for Load Balancer"
  vpc_id      = aws_vpc.csye6225.id

  # HTTP (IPv4)
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP (IPv6)
  ingress {
    from_port        = 80
    to_port          = 80
    protocol         = "tcp"
    ipv6_cidr_blocks = ["::/0"]
  }

  # HTTPS (IPv4)
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS (IPv6)
  ingress {
    from_port        = 443
    to_port          = 443
    protocol         = "tcp"
    ipv6_cidr_blocks = ["::/0"]
  }

  # Egress for both IPv4 & IPv6
  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name        = "lb-sg-${var.environment}"
    Environment = var.environment
    Component   = "load-balancer"
  }
}


# ------------------------------------------------------------
# Application Security Group (Private)
# ------------------------------------------------------------
resource "aws_security_group" "app_sg" {
  name        = "app-sg-${var.environment}"
  description = "App SG - restrict public access, allow from LB"
  vpc_id      = aws_vpc.csye6225.id

  # Allow app port traffic ONLY from Load Balancer
  ingress {
    description     = "Allow app traffic from Load Balancer"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.lb_sg.id]
  }

  # Allow SSH from your own public IP (for debugging)
  ingress {
    description = "SSH access from admin workstation"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["24.2.156.98/32"]
  }

  # Default egress (outbound to Internet)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "app-sg-${var.environment}"
    Environment = var.environment
    Component   = "webapp"
  }
}