# ============================================================
# IAM Role for AWS Lambda
# ============================================================

data "aws_iam_policy_document" "lambda_trust" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_role" {
  name               = "lambda-role-${var.environment}-${var.name_suffix}"
  assume_role_policy = data.aws_iam_policy_document.lambda_trust.json

  tags = {
    App         = "serverless"
    Environment = var.environment
    Component   = "lambda-iam-role"
  }
}

resource "aws_iam_role_policy" "lambda_logs_policy" {
  name = "lambda-logs-policy-${var.environment}"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = [
        "logs:CreateLogGroup",
        "logs:CreateLogStream",
        "logs:PutLogEvents"
      ],
      Resource = "arn:aws:logs:*:*:*"
    }]
  })
}

resource "aws_iam_policy" "lambda_secretsmanager_read" {
  name = "lambda-secretsmanager-read-${var.environment}-${var.name_suffix}"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["secretsmanager:GetSecretValue"],
      Resource = aws_secretsmanager_secret.email_credentials.arn
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_lambda_secretsmanager_read" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_secretsmanager_read.arn
}

resource "aws_iam_policy" "lambda_ses_send" {
  name = "lambda-ses-send-${var.environment}-${var.name_suffix}"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Action = [
        "ses:SendEmail",
        "ses:SendRawEmail"
      ],
      Resource = "*"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "attach_lambda_ses_send" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_ses_send.arn
}

resource "aws_iam_role_policy" "lambda_sns_policy" {
  name = "lambda-sns-policy-${var.environment}"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect   = "Allow",
      Action   = ["sns:Receive"],
      Resource = aws_sns_topic.user_signup.arn
    }]
  })
}