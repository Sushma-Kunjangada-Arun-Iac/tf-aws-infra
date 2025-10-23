# db_parameter.tf
resource "aws_db_parameter_group" "main" {
  name        = "db-param-${var.name_suffix}"
  family      = "mysql8.0"
  description = "Custom parameter group for ${var.project}"

  tags = {
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

