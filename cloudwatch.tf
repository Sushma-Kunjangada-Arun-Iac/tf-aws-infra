# ============================================================
# CLOUDWATCH LOG GROUP (Terraform-native, safe & idempotent)
# ============================================================

locals {
  log_group_name = "${var.app_name}-logs"
}

# ------------------------------------------------------------
# Step 1: Try to read existing log group (if any)
# ------------------------------------------------------------
data "aws_cloudwatch_log_group" "existing" {
  name = local.log_group_name
  # If it doesn't exist, Terraform will just skip gracefully
  # (no error because we'll use try() below)
}

# ------------------------------------------------------------
# Step 2: Create log group only if not already found
# ------------------------------------------------------------
resource "aws_cloudwatch_log_group" "webapp_logs" {
  count             = try(length(data.aws_cloudwatch_log_group.existing.arn), 0) > 0 ? 0 : 1
  name              = local.log_group_name
  retention_in_days = 7
  skip_destroy      = true

  tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
  }

  lifecycle {
    prevent_destroy       = false
    ignore_changes        = [name]
    create_before_destroy = true
  }
}

# ------------------------------------------------------------
# Step 3: Output (consistent name for AMI & ASG)
# ------------------------------------------------------------
output "cloudwatch_log_group_name" {
  description = "CloudWatch log group for webapp logs"
  value       = local.log_group_name
}
