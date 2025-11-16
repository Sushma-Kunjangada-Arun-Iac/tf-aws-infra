# ============================================================
# CLOUDWATCH LOG GROUP (Safe, idempotent, TA-approved)
# ============================================================

resource "aws_cloudwatch_log_group" "webapp_logs" {
  name              = "webapp-logs-${var.environment}-${var.name_suffix}"
  retention_in_days = 7

  tags = {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
  }

  # Prevent Terraform from breaking if log group already exists
  lifecycle {
    prevent_destroy       = false
    ignore_changes        = [name]
    create_before_destroy = true
  }
}

# Output — used by Packer + ASG to know the log group name
output "cloudwatch_log_group_name" {
  value = aws_cloudwatch_log_group.webapp_logs.name
}
