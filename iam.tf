# ============================================================
# IAM CONFIGURATION FOR WEBAPP EC2 INSTANCE
# ============================================================

# ------------------------------------------------------------
# EC2 Assume Role Trust Policy
# ------------------------------------------------------------
data "aws_iam_policy_document" "ec2_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# ------------------------------------------------------------
# IAM Role for EC2 Instance
# ------------------------------------------------------------
resource "aws_iam_role" "webapp" {
  name               = "webapp-ec2-role-${var.environment}-${random_id.suffix.hex}"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json

  tags = {
    App         = "webapp"
    Environment = var.environment
  }
}

# ------------------------------------------------------------
# Instance Profile Wrapping the Role
# ------------------------------------------------------------
resource "aws_iam_instance_profile" "webapp" {
  name = "webapp-ec2-instance-profile-${var.environment}-${random_id.suffix.hex}"
  role = aws_iam_role.webapp.name
}

# ------------------------------------------------------------
# S3 Access Policy for the Images Bucket
# ------------------------------------------------------------
data "aws_iam_policy_document" "images_policy_doc" {
  statement {
    sid       = "ListImagesBucket"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${aws_s3_bucket.images.bucket}"]
  }

  statement {
    sid = "RWImagesObjects"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:GetObjectTagging",
      "s3:PutObjectTagging"
    ]
    resources = ["arn:aws:s3:::${aws_s3_bucket.images.bucket}/*"]
  }
}

resource "aws_iam_policy" "images_policy" {
  name   = "images-s3-access-${var.environment}-${random_id.suffix.hex}"
  policy = data.aws_iam_policy_document.images_policy_doc.json

  tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
  }
}

resource "aws_iam_role_policy_attachment" "webapp_images" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.images_policy.arn
}

# ------------------------------------------------------------
# Attach SSM Core Policy (Session Manager access)
# ------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "webapp_ssm" {
  role       = aws_iam_role.webapp.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# ------------------------------------------------------------
# AWS Account Context
# ------------------------------------------------------------
data "aws_caller_identity" "current" {}

# ------------------------------------------------------------
# IAM Policy for CloudWatch Agent (Logs + Metrics)
# ------------------------------------------------------------
data "aws_iam_policy_document" "cloudwatch_agent_policy_doc" {

  # CloudWatch logs
  statement {
    sid    = "LogsPermissions"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:DescribeLogStreams",
      "logs:DescribeLogGroups",
      "logs:PutLogEvents",
      "logs:PutRetentionPolicy",
      "logs:PutSubscriptionFilter"
    ]
    resources = ["arn:aws:logs:*:*:*"]
  }

  # CloudWatch metrics
  statement {
    sid       = "MetricsPermissions"
    effect    = "Allow"
    actions   = ["cloudwatch:PutMetricData"]
    resources = ["*"]
    condition {
      test     = "StringEquals"
      variable = "cloudwatch:namespace"
      values   = ["CWAgent"]
    }
  }
}

resource "aws_iam_policy" "cloudwatch_agent_policy" {
  name        = "${var.app_name}-cloudwatch-agent-policy-${random_id.suffix.hex}"
  description = "Allows CloudWatch agent to publish metrics and logs for ${var.app_name}"
  policy      = data.aws_iam_policy_document.cloudwatch_agent_policy_doc.json

  tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
  }
}

resource "aws_iam_role_policy_attachment" "cloudwatch_agent_attach" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.cloudwatch_agent_policy.arn
}

# ------------------------------------------------------------
# Auto Scaling + ELB Describe + CloudWatch Alarms
# ------------------------------------------------------------
resource "aws_iam_role_policy" "webapp_additional_permissions" {
  name = "webapp-additional-permissions-${var.environment}-${random_id.suffix.hex}"
  role = aws_iam_role.webapp.name

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "AllowDescribeForASGAndELB",
        Effect = "Allow",
        Action = [
          "autoscaling:Describe*",
          "elasticloadbalancing:Describe*"
        ],
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchAlarmManagement",
        Effect = "Allow",
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DeleteAlarms"
        ],
        Resource = "*"
      }
    ]
  })
}

# ------------------------------------------------------------
# EC2 Describe Permissions (needed by CloudWatch Agent)
# ------------------------------------------------------------
resource "aws_iam_policy" "cwagent_ec2_describe" {
  name = "cwagent-ec2-describe-${var.environment}-${random_id.suffix.hex}"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid    = "EC2DescribePermissions",
        Effect = "Allow",
        Action = [
          "ec2:DescribeTags",
          "ec2:DescribeInstances",
          "ec2:DescribeVolumes"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "cwagent_ec2_describe_attach" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.cwagent_ec2_describe.arn
}

# ------------------------------------------------------------
# Secrets Manager (Read DB Password)
# ------------------------------------------------------------
resource "aws_iam_policy" "secretsmanager_read" {
  name        = "secretsmanager-read-${var.environment}-${var.name_suffix}"
  description = "Allow EC2 instance to read DB password from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = ["secretsmanager:GetSecretValue"],
        Resource = aws_secretsmanager_secret.db_password.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_secretsmanager_read" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.secretsmanager_read.arn
}

# ------------------------------------------------------------
# SNS Publish Policy
# ------------------------------------------------------------
resource "aws_iam_policy" "sns_publish" {
  name        = "sns-publish-${var.environment}-${var.name_suffix}"
  description = "Allow EC2 to publish messages to SNS signup topic"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = ["sns:Publish"],
        Resource = aws_sns_topic.user_signup.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_sns_publish" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.sns_publish.arn
}

# ------------------------------------------------------------
# Random Suffix
# ------------------------------------------------------------
resource "random_id" "suffix" {
  byte_length = 3
}
