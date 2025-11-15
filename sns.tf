# ============================================================
# SNS TOPIC — User Signup Notifications
# ============================================================

resource "aws_sns_topic" "user_signup" {
  name = "user-signup-topic-${var.environment}"

  tags = {
    App         = "webapp"
    Environment = var.environment
    Component   = "sns-topic"
  }
}
