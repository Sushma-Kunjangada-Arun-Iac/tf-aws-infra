# ============================================================
# AUTO SCALING GROUP + LAUNCH TEMPLATE
# ============================================================

# ---------------- Launch Template ----------------
resource "aws_launch_template" "webapp_lt" {
  name_prefix   = "webapp-lt-${var.environment}-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = aws_iam_instance_profile.webapp.name
  }

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.app_sg.id]
  }

  # ---------------- Root EBS Volume Encryption ----------------
  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size = 20
      volume_type = "gp3"
      encrypted   = true
      kms_key_id  = aws_kms_key.ec2_kms_key.arn
    }
  }

  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    db_engine      = var.db_engine
    db_host        = aws_db_instance.main.address
    db_port        = aws_db_instance.main.port
    db_password    = random_password.db_pass.result
    db_name        = "csye6225"
    db_user        = "csye6225"
    s3_bucket      = aws_s3_bucket.images.bucket
    region         = var.aws_region
    app_name       = var.app_name
    sns_topic_arn  = aws_sns_topic.user_verification.arn
    ddb_table_name = aws_dynamodb_table.email_verification.name
  }))



  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "webapp-instance-${var.environment}"
      Environment = var.environment
      Component   = "application"
    }
  }

  tags = {
    Name        = "launch-template-${var.environment}"
    Environment = var.environment
  }
}

# ---------------- Auto Scaling Group ----------------
resource "aws_autoscaling_group" "webapp_asg" {
  name                      = "webapp-asg-${var.environment}"
  max_size                  = 5
  min_size                  = 3
  desired_capacity          = 3 # Initial desired = min_size
  health_check_grace_period = 60
  health_check_type         = "EC2"

  vpc_zone_identifier = [for s in aws_subnet.private : s.id]
  target_group_arns   = [aws_lb_target_group.webapp_tg.arn]

  launch_template {
    id      = aws_launch_template.webapp_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "webapp-instance-${var.environment}"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }

  depends_on = [
    aws_lb_target_group.webapp_tg,
    aws_db_instance.main,
    aws_cloudwatch_log_group.webapp_logs
  ]
}

# ---------------- Scaling Policies ----------------
resource "aws_autoscaling_policy" "scale_up" {
  name                    = "webapp-scale-up-${var.environment}"
  autoscaling_group_name  = aws_autoscaling_group.webapp_asg.name
  adjustment_type         = "ChangeInCapacity"
  scaling_adjustment      = 1
  cooldown                = 60
  metric_aggregation_type = "Average"
}

resource "aws_autoscaling_policy" "scale_down" {
  name                    = "webapp-scale-down-${var.environment}"
  autoscaling_group_name  = aws_autoscaling_group.webapp_asg.name
  adjustment_type         = "ChangeInCapacity"
  scaling_adjustment      = -1
  cooldown                = 60
  metric_aggregation_type = "Average"
}

# ---------------- CloudWatch Alarms ----------------
# Scale up when CPU > 5%
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "webapp-cpu-high-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 5
  alarm_description   = "Scale up when average CPU > 5% for ASG ${var.environment}"
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }
  alarm_actions = [aws_autoscaling_policy.scale_up.arn]
}

# Scale down when CPU < 3%
resource "aws_cloudwatch_metric_alarm" "cpu_low" {
  alarm_name          = "webapp-cpu-low-${var.environment}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 3
  alarm_description   = "Scale down when average CPU < 3% for ASG ${var.environment}"
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.webapp_asg.name
  }
  alarm_actions = [aws_autoscaling_policy.scale_down.arn]
}
