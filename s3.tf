# s3.tf
# ---------- 1. Generate unique UUID bucket name ----------
resource "random_uuid" "images" {}

# ---------- 2. Main S3 bucket resource ----------
resource "aws_s3_bucket" "images" {
  bucket        = random_uuid.images.result # <- UUID bucket name
  force_destroy = true                      # <- lets TF delete even if not empty
  tags = {
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

# ---------- Make S3 bucket private (no public access) ----------
resource "aws_s3_bucket_public_access_block" "images" {
  bucket                  = aws_s3_bucket.images.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# ---------- 3. Enable default AES256 encryption ----------
resource "aws_s3_bucket_server_side_encryption_configuration" "images" {
  bucket = aws_s3_bucket.images.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3_kms.arn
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

