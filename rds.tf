# rds.tf
resource "aws_db_instance" "main" {
  identifier             = "csye6225"
  engine                 = var.db_engine
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  db_name                = "csye6225"
  username               = "csye6225"
  password               = var.db_password
  port                   = var.db_port
  multi_az               = false
  publicly_accessible    = false
  allocated_storage      = 20
  storage_type           = "gp2"
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name
  parameter_group_name   = aws_db_parameter_group.main.name
  skip_final_snapshot    = true

  tags = {
    Name        = "rds-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

