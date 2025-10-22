# ---------- 1. Generate unique UUID bucket name ----------
resource "random_uuid" "images" {}

# ---------- 2. Main S3 bucket resource ----------
resource "aws_s3_bucket" "images" {
  bucket        = random_uuid.images.result
  force_destroy = true   # allow Terraform destroy even if objects exist
}

# ---------- 3. Enable default AES256 encryption ----------
resource "aws_s3_bucket_server_side_encryption_configuration" "images" {
  bucket = aws_s3_bucket.images.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ---------- 4. Lifecycle: move to STANDARD_IA after 30 days ----------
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

# ---------- 5. (OPTIONAL but recommended) Versioning ----------
resource "aws_s3_bucket_versioning" "images" {
  bucket = aws_s3_bucket.images.id
  versioning_configuration { status = "Enabled" }
}

# ---------- 6. Output bucket name for user-data/env file ----------
output "s3_bucket_name" {
  description = "UUID S3 bucket for product images"
  value       = aws_s3_bucket.images.bucket
}
