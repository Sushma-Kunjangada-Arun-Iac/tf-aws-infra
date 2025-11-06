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
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

# Attach S3 Policy to EC2 Role
resource "aws_iam_role_policy_attachment" "webapp_images" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.images_policy.arn
}

# ------------------------------------------------------------
# Attach SSM Core Policy (for Session Manager access)
# ------------------------------------------------------------
resource "aws_iam_role_policy_attachment" "webapp_ssm" {
  role       = aws_iam_role.webapp.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# ------------------------------------------------------------
# IAM Policy for CloudWatch Agent
# ------------------------------------------------------------
resource "aws_iam_policy" "cloudwatch_agent_policy" {
  name        = "${var.app_name}-cloudwatch-agent-policy-v2"
  description = "Allows CloudWatch agent to publish metrics and logs for ${var.app_name}"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams",
          "logs:DescribeLogGroups",
          "logs:PutRetentionPolicy",
          "logs:PutSubscriptionFilter"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach CloudWatch Agent Policy to EC2 Role
resource "aws_iam_role_policy_attachment" "cloudwatch_agent_attach" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.cloudwatch_agent_policy.arn
}

# ------------------------------------------------------------
# Inline IAM Policy: Auto Scaling, ELB Describe, and CloudWatch Alarms
# ------------------------------------------------------------
resource "aws_iam_role_policy" "webapp_additional_permissions" {
  name = "webapp-additional-permissions-${var.environment}-${random_id.suffix.hex}"
  role = aws_iam_role.webapp.name   

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowDescribeForASGAndELB"
        Effect = "Allow"
        Action = [
          "autoscaling:Describe*",
          "elasticloadbalancing:Describe*"
        ]
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchAlarmManagement"
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricAlarm",
          "cloudwatch:DeleteAlarms"
        ]
        Resource = "*"
      }
    ]
  })
}

# ------------------------------------------------------------
# Random ID for Unique Resource Names Across Environments
# ------------------------------------------------------------
resource "random_id" "suffix" {
  byte_length = 3
}
