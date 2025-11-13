############################################################
# KMS KEYS FOR CSYE6225 CLOUD-NATIVE WEB APPLICATION
############################################################

############################################################
# 1. KMS KEY — EC2 EBS VOLUME ENCRYPTION
############################################################
resource "aws_kms_key" "ec2_kms_key" {
  description             = "KMS key for EC2 EBS volume encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "${var.app_name}-ec2-kms-key"
    Environment = var.environment
    Component   = "kms"
  }
}

resource "aws_kms_alias" "ec2_kms_alias" {
  name          = "alias/${var.app_name}-ec2-kms-key"
  target_key_id = aws_kms_key.ec2_kms_key.key_id
}

############################################################
# 2. KMS KEY — RDS DATABASE STORAGE ENCRYPTION
############################################################
resource "aws_kms_key" "rds_kms_key" {
  description             = "KMS key for RDS database storage encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "${var.app_name}-rds-kms-key"
    Environment = var.environment
    Component   = "kms"
  }
}

resource "aws_kms_alias" "rds_kms_alias" {
  name          = "alias/${var.app_name}-rds-kms-key"
  target_key_id = aws_kms_key.rds_kms_key.key_id
}

############################################################
# 3. KMS KEY — S3 BUCKET SERVER-SIDE ENCRYPTION
############################################################
resource "aws_kms_key" "s3_kms_key" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "${var.app_name}-s3-kms-key"
    Environment = var.environment
    Component   = "kms"
  }
}

resource "aws_kms_alias" "s3_kms_alias" {
  name          = "alias/${var.app_name}-s3-kms-key"
  target_key_id = aws_kms_key.s3_kms_key.key_id
}

############################################################
# 4. KMS KEY — SECRETS MANAGER (DB PASSWORD + EMAIL CREDS)
############################################################
resource "aws_kms_key" "secrets_manager_kms_key" {
  description             = "KMS key for Secrets Manager encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name        = "${var.app_name}-secretsmanager-kms-key"
    Environment = var.environment
    Component   = "kms"
  }
}

resource "aws_kms_alias" "secrets_manager_alias" {
  name          = "alias/${var.app_name}-secretsmanager-kms-key"
  target_key_id = aws_kms_key.secrets_manager_kms_key.key_id
}
