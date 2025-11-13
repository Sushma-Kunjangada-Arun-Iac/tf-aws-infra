resource "aws_dynamodb_table" "email_verification" {
  name         = "EmailVerification"
  billing_mode = "PAY_PER_REQUEST"

  hash_key = "email"

  attribute {
    name = "email"
    type = "S"
  }

  tags = {
    Environment = var.environment
    Project     = var.app_name
  }
}
