# ec2.tf
# ==================================================
# EC2 Instance Configuration for Webapp Deployment
# ==================================================

# Choose the first public subnet deterministically
locals {
  public_subnet_ids_ordered = sort([for s in aws_subnet.public : s.id])
  first_public_subnet_id    = local.public_subnet_ids_ordered[0]
}

# Environment variables for webapp
locals {
  webapp_env = {
    DB_ENGINE   = var.db_engine
    DB_HOST     = aws_db_instance.main.address
    DB_PORT     = var.db_port
    DB_NAME     = "csye6225"
    DB_USER     = "csye6225"
    DB_PASSWORD = random_password.db_pass.result

    AWS_REGION   = var.aws_region
    S3_BUCKET    = aws_s3_bucket.images.bucket
    S3_PREFIX    = "users"
    MAX_IMAGE_MB = "10"
  }
}

# ==================================================
# EC2 Instance Definition
# ==================================================
# resource "aws_instance" "app" {
#   ami                         = local.selected_ami_id
#   instance_type               = "t3.micro"
#   subnet_id                   = local.first_public_subnet_id
#   vpc_security_group_ids      = [aws_security_group.app_sg.id]
#   associate_public_ip_address = true
#   key_name                    = var.key_name != "" ? var.key_name : null
#   iam_instance_profile        = aws_iam_instance_profile.webapp.name

#   root_block_device {
#     volume_size           = 25
#     volume_type           = "gp2"
#     delete_on_termination = true
#   }

#   disable_api_termination = false

#   # ==================================================
#   # User Data Script (runs at instance launch)
#   # ==================================================
#   user_data = <<-EOF
#     #!/bin/bash
#     set -Eeuo pipefail
#     echo "[user_data] Starting user_data execution..." >> /var/log/user-data.log

#     # --- Write /etc/webapp.env ---
#     tmpfile=$(mktemp)
#     cat >"$tmpfile" <<ENVEOF
#     DB_ENGINE=${local.webapp_env.DB_ENGINE}
#     DB_HOST=${local.webapp_env.DB_HOST}
#     DB_PORT=${local.webapp_env.DB_PORT}
#     DB_NAME=${local.webapp_env.DB_NAME}
#     DB_USER=${local.webapp_env.DB_USER}
#     DB_PASSWORD=${local.webapp_env.DB_PASSWORD}

#     AWS_REGION=${local.webapp_env.AWS_REGION}
#     S3_BUCKET=${local.webapp_env.S3_BUCKET}
#     S3_PREFIX=${local.webapp_env.S3_PREFIX}
#     MAX_IMAGE_MB=${local.webapp_env.MAX_IMAGE_MB}
#     APP_PORT=${var.app_port}
#     ENVEOF

#     echo "[user_data] Installing /etc/webapp.env..." >> /var/log/user-data.log
#     install -o root -g root -m 0640 "$tmpfile" /etc/webapp.env
#     rm -f "$tmpfile"

#     # --- Create log directory for webapp ---
#     echo "[user_data] Creating /opt/webapp/logs directory..." >> /var/log/user-data.log
#     mkdir -p /opt/webapp/logs
#     chown csye6225:csye6225 /opt/webapp/logs
#     chmod 775 /opt/webapp/logs

#     # --- CloudWatch Agent Configuration ---
#     echo "[user_data] Writing CloudWatch Agent configuration..." >> /var/log/user-data.log
#     cat <<'CWEOF' >/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
#     {
#       "agent": {
#         "metrics_collection_interval": 60,
#         "run_as_user": "root"
#       },
#       "logs": {
#         "logs_collected": {
#           "files": {
#             "collect_list": [
#               {
#                 "file_path": "/opt/webapp/logs/webapp.log",
#                 "log_group_name": "webapp-logs",
#                 "log_stream_name": "{instance_id}",
#                 "timezone": "UTC"
#               }
#             ]
#           }
#         }
#       },
#       "metrics": {
#         "append_dimensions": {
#           "InstanceId": "$${aws:InstanceId}"
#         },
#         "metrics_collected": {
#           "statsd": {
#             "service_address": ":8125",
#             "metrics_collection_interval": 60,
#             "metrics_aggregation_interval": 60
#           },
#           "mem": {
#             "measurement": ["mem_used_percent"],
#             "metrics_collection_interval": 60
#           },
#           "disk": {
#             "measurement": ["used_percent"],
#             "metrics_collection_interval": 60
#           }
#         }
#       }
#     }
#     CWEOF

#     # Restart CloudWatch Agent for new config
#     echo "[user_data] Restarting CloudWatch Agent..." >> /var/log/user-data.log
#     systemctl restart amazon-cloudwatch-agent || true
#     echo "[user_data] CloudWatch Agent restarted." >> /var/log/user-data.log

#     # --- Wait for and restart webapp service ---
#     for i in {1..10}; do
#       if systemctl list-units --type=service | grep -q webapp.service; then break; fi
#       echo "[user_data] Waiting for webapp.service to register ($i/10)..." >> /var/log/user-data.log
#       sleep 3
#     done

#     if systemctl is-enabled webapp.service >/dev/null 2>&1; then
#       echo "[user_data] Reloading and restarting webapp..." >> /var/log/user-data.log
#       systemctl daemon-reload || true
#       systemctl restart webapp || true
#     else
#       echo "[user_data] webapp.service not enabled; skipping restart." >> /var/log/user-data.log
#     fi

#     echo "[user_data] Completed successfully." >> /var/log/user-data.log
#   EOF

#   # ==================================================
#   # Tags and Dependencies
#   # ==================================================
#   tags = {
#     Name        = "${var.app_name}-${var.name_suffix}"
#     project     = var.project
#     environment = var.environment
#     owner       = var.owner
#     component   = "ec2"
#   }

#   depends_on = [
#     aws_route_table_association.public_assoc,
#     aws_db_instance.main,
#     aws_iam_instance_profile.webapp
#   ]
# }
