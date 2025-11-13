# SNS Topic
resource "aws_sns_topic" "user_verification" {
  name = "${var.app_name}-user-verification-topic"
}

# SNS -> Lambda Permission
resource "aws_lambda_permission" "allow_sns_to_invoke_lambda" {
  statement_id  = "AllowExecutionFromSNS"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_verification_lambda.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = aws_sns_topic.user_verification.arn
}

# SNS Subscription to Lambda
resource "aws_sns_topic_subscription" "lambda_subscription" {
  topic_arn = aws_sns_topic.user_verification.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_verification_lambda.arn

  depends_on = [
    aws_lambda_permission.allow_sns_to_invoke_lambda
  ]
}
