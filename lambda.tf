# ============================================================
# LAMBDA FUNCTION — Email Sender (SNS Triggered)
# ============================================================

resource "aws_lambda_function" "email_lambda" {
  filename      = "${path.module}/lambda/lambda.zip"
  function_name = "email-lambda-${var.environment}"
  role          = aws_iam_role.lambda_role.arn
  handler       = "lambda_function.handler" # MUST match file name
  runtime       = "python3.12"
  timeout       = 30

  environment {
    variables = {
      REGION           = var.aws_region
      EMAIL_SECRET_ARN = aws_secretsmanager_secret.email_credentials.arn
      SNS_TOPIC_ARN    = aws_sns_topic.user_signup.arn
      BASE_URL         = "https://${var.environment}.kunjangada.me"
    }
  }

  tags = {
    App         = "serverless"
    Environment = var.environment
    Component   = "lambda"
  }
}

resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_lambda.arn
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.user_signup.arn
}

resource "aws_sns_topic_subscription" "lambda_subscription" {
  topic_arn = aws_sns_topic.user_signup.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_lambda.arn
}
