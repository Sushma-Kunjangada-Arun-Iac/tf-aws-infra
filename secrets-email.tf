# ============================================================
# Secrets Manager — Email Credentials for SES (Lambda)
# ============================================================

resource "aws_secretsmanager_secret" "email_credentials" {
  name        = "secretsmanager-read-${var.environment}-${var.name_suffix}"
  description = "Email sender credentials for Lambda"
  kms_key_id  = aws_kms_key.secrets_kms.arn

  tags = {
    Environment = var.environment
    Component   = "email-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "email_credentials_value" {
  secret_id = aws_secretsmanager_secret.email_credentials.id
  secret_string = jsonencode({
    sender = "info@kunjangada.me"
  })
}
