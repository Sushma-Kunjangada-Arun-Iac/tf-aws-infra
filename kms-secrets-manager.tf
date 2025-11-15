#kms-secrets-manager.tf
# ============================================================
# KMS KEY FOR EC2
# ============================================================
resource "aws_kms_key" "ec2_kms" {
  description         = "KMS key for EC2 root volume encryption (${var.environment})"
  enable_key_rotation = true

  tags = {
    App         = "webapp"
    Environment = var.environment
    Component   = "kms-ec2-v2"
  }
}

# ============================================================
# KMS KEY FOR RDS
# ============================================================
resource "aws_kms_key" "rds_kms" {
  description         = "KMS key for RDS encryption (${var.environment})"
  enable_key_rotation = true

  tags = {
    App         = "webapp"
    Environment = var.environment
    Component   = "kms-rds-v2"
  }
}

# ============================================================
# KMS KEY FOR S3 BUCKET (Images)
# ============================================================
resource "aws_kms_key" "s3_kms" {
  description         = "KMS key for S3 Encryption (${var.environment})"
  enable_key_rotation = true

  tags = {
    App         = "webapp"
    Environment = var.environment
    Component   = "kms-s3-v2"
  }
}

# ============================================================
# KMS KEY FOR SECRETS MANAGER
# ============================================================
resource "aws_kms_key" "secrets_kms" {
  description         = "KMS key for Secrets Manager (${var.environment})"
  enable_key_rotation = true

  tags = {
    App         = "webapp"
    Environment = var.environment
    Component   = "kms-secrets-v2"
  }
}

