resource "aws_db_subnet_group" "main" {
  name       = "db-subnet-${var.name_suffix}"
  subnet_ids = [for s in aws_subnet.private : s.id]
  tags = {
    Name        = "db-subnet-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}
