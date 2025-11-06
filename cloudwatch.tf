# ============================================================
# CLOUDWATCH LOG GROUP (Application Logs)
# ============================================================

resource "aws_cloudwatch_log_group" "webapp_logs" {
  name              = "webapp-logs"
  retention_in_days = 7

  lifecycle {
    ignore_changes = [name] # Don't re-create the log group if same name exists
  }

  tags = {
    Environment = var.environment
    Component   = "logging"
  }
}
