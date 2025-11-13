# Email service secret (for SES credentials)
resource "aws_secretsmanager_secret" "email_service_credentials" {
  name        = "${var.app_name}-email-service-credentials"
  description = "Credentials for sending verification emails"
  kms_key_id  = aws_kms_key.secrets_manager_kms_key.arn
}

resource "aws_secretsmanager_secret_version" "email_service_credentials_version" {
  secret_id = aws_secretsmanager_secret.email_service_credentials.id
  secret_string = jsonencode({
    username = "your-smtp-username"
    password = "your-smtp-password"
  })
}
