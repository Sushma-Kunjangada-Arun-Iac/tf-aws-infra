############################################################
# 1. Generate UUID Bucket Name
############################################################
resource "random_uuid" "images" {}

############################################################
# 2. S3 Bucket (Private UUID Bucket)
############################################################
resource "aws_s3_bucket" "images" {
  bucket        = random_uuid.images.result
  force_destroy = true

  tags = {
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

############################################################
# 3. Make Bucket Completely Private
############################################################
resource "aws_s3_bucket_public_access_block" "images" {
  bucket                  = aws_s3_bucket.images.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

############################################################
# 4. DEFAULT ENCRYPTION — CUSTOM KMS KEY (REQUIRED)
############################################################
resource "aws_s3_bucket_server_side_encryption_configuration" "images" {
  bucket = aws_s3_bucket.images.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_kms_key.arn
    }
  }
}

############################################################
# 5. Lifecycle Policy
############################################################
resource "aws_s3_bucket_lifecycle_configuration" "images" {
  bucket = aws_s3_bucket.images.id

  rule {
    id     = "transition-30d-to-standard-ia"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}

############################################################
# 6. Versioning (Recommended)
############################################################
resource "aws_s3_bucket_versioning" "images" {
  bucket = aws_s3_bucket.images.id

  versioning_configuration {
    status = "Enabled"
  }
}
