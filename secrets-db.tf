# Secret to store the database password
resource "aws_secretsmanager_secret" "db_password_secret" {
  name        = "${var.app_name}-db-password"
  description = "Auto-generated database password stored in Secrets Manager"
  kms_key_id  = aws_kms_key.secrets_manager_kms_key.arn
}

# Store the generated DB password into Secrets Manager
resource "aws_secretsmanager_secret_version" "db_password_secret_value" {
  secret_id = aws_secretsmanager_secret.db_password_secret.id
  secret_string = jsonencode({
    password = random_password.db_pass.result
  })
}
