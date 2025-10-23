# db_sg.tf
resource "aws_security_group" "db_sg" {
  name        = "db-sg-${var.name_suffix}"
  description = "Allow MySQL traffic from app SG only"
  vpc_id      = aws_vpc.csye6225.id

  ingress {
    description     = "MySQL from app SG"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.app_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "db-sg-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

