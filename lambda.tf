resource "aws_lambda_function" "email_verification_lambda" {
  function_name = "${var.app_name}-email-verification-lambda"

  # Path to lambda.zip inside the serverless repo (one level above tf-aws-infra)
  filename         = "${path.module}/../serverless/lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/../serverless/lambda.zip")

  handler = "lambda_handler.lambda_handler"
  runtime = "python3.12"

  role = aws_iam_role.lambda_execution_role.arn

  timeout     = 10
  memory_size = 256

  environment {
    variables = {
      APP_ENV           = var.environment
      AWS_REGION        = var.aws_region
      DDB_TABLE         = aws_dynamodb_table.email_verification.name
      EMAIL_SECRET_NAME = aws_secretsmanager_secret.email_service_credentials.name
    }
  }
}
