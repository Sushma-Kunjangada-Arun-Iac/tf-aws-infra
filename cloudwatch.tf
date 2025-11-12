# ============================================================
# CLOUDWATCH LOG GROUP (Create if missing, reuse if exists)
# ============================================================

locals {
  log_group_name = "webapp-logs"
}

# Try to detect existing log group via AWS CLI
data "external" "check_log_group" {
  program = [
    "bash", "-c",
    <<EOT
      set -e
      if aws logs describe-log-groups --log-group-name-prefix webapp-logs \
        --query 'logGroups[?logGroupName==`webapp-logs`]' --output text | grep -q webapp-logs; then
        echo '{"exists": "true"}'
      else
        echo '{"exists": "false"}'
      fi
    EOT
  ]
}

# Create only if it doesn't exist
resource "aws_cloudwatch_log_group" "webapp_logs" {
  count             = data.external.check_log_group.result.exists ? 0 : 1
  name              = local.log_group_name
  retention_in_days = 7
  skip_destroy      = true

  tags = {
    Environment = var.environment
    Component   = "logging"
  }
}
