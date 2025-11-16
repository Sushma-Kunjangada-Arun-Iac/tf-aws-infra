#secrets-db.tf
# ============================================================
# SECRETS MANAGER — DB PASSWORD
# ============================================================

resource "aws_secretsmanager_secret" "db_password" {
  name        = "webapp-db-password-${var.environment}-${var.name_suffix}"
  description = "Database password stored securely for webapp"
  kms_key_id  = aws_kms_key.secrets_kms.arn


  tags = {
    Environment = var.environment
    Component   = "database-password"
  }
}

resource "aws_secretsmanager_secret_version" "db_password_value" {
  secret_id     = aws_secretsmanager_secret.db_password.id
  secret_string = random_password.db_pass.result
}
