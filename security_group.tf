# security_group.tf
resource "aws_security_group" "app_sg" {
  name        = "${var.app_name}-${var.name_suffix}-sg"
  description = "App SG for ${var.app_name}"
  vpc_id      = aws_vpc.csye6225.id

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # App port
  ingress {
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # IMPORTANT: do NOT expose 3306/5432 (local DB only on the instance)

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "sg-${var.app_name}-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
    component   = "application-sg"
  }
}

