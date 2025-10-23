# -------------------------------------------------
# EC2 Assume Role Trust Policy
# -------------------------------------------------
data "aws_iam_policy_document" "ec2_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# -------------------------------------------------
# IAM Role for EC2 Instance
# -------------------------------------------------
resource "aws_iam_role" "webapp" {
  name               = "webapp-ec2-role-${var.environment}-${random_id.suffix.hex}"
  assume_role_policy = data.aws_iam_policy_document.ec2_trust.json

  tags = {
    App         = "webapp"
    Environment = var.environment
  }
}

# -------------------------------------------------
# Instance Profile Wrapping the Role
# -------------------------------------------------
resource "aws_iam_instance_profile" "webapp" {
  name = "webapp-ec2-instance-profile-${var.environment}-${random_id.suffix.hex}"
  role = aws_iam_role.webapp.name
}

# -------------------------------------------------
# S3 Access Policy for the Images Bucket
# -------------------------------------------------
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

# -------------------------------------------------
# Attach S3 Policy to EC2 Role
# -------------------------------------------------
resource "aws_iam_role_policy_attachment" "webapp_images" {
  role       = aws_iam_role.webapp.name
  policy_arn = aws_iam_policy.images_policy.arn
}

# -------------------------------------------------
# Attach SSM Core Policy (optional, for session manager)
# -------------------------------------------------
resource "aws_iam_role_policy_attachment" "webapp_ssm" {
  role       = aws_iam_role.webapp.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# -------------------------------------------------
# Random ID Suffix to Ensure Unique Names Across Environments
# -------------------------------------------------
resource "random_id" "suffix" {
  byte_length = 3
}
