# ec2.tf
# Choose the first public subnet deterministically
locals {
  public_subnet_ids_ordered = sort([for s in aws_subnet.public : s.id])
  first_public_subnet_id    = local.public_subnet_ids_ordered[0]
}

locals {
  webapp_env = {
    DB_ENGINE   = var.db_engine
    DB_HOST     = aws_db_instance.main.address
    DB_PORT     = var.db_port
    DB_NAME     = "csye6225"
    DB_USER     = "csye6225"
    DB_PASSWORD = var.db_password

    AWS_REGION   = var.aws_region
    S3_BUCKET    = aws_s3_bucket.images.bucket
    S3_PREFIX    = "users"
    MAX_IMAGE_MB = "10"
  }
}

resource "aws_instance" "app" {
  ami                         = local.selected_ami_id
  instance_type               = "t3.micro"
  subnet_id                   = local.first_public_subnet_id
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true
  key_name                    = var.key_name != "" ? var.key_name : null
  iam_instance_profile        = aws_iam_instance_profile.webapp.name

  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  disable_api_termination = false

  user_data = <<-EOF
    #!/bin/bash
    set -Eeuo pipefail
    echo "[user_data] Starting user_data execution..." >> /var/log/user-data.log

    tmpfile=$(mktemp)
    cat >"$tmpfile" <<ENVEOF
    DB_ENGINE=${local.webapp_env.DB_ENGINE}
    DB_HOST=${local.webapp_env.DB_HOST}
    DB_PORT=${local.webapp_env.DB_PORT}
    DB_NAME=${local.webapp_env.DB_NAME}
    DB_USER=${local.webapp_env.DB_USER}
    DB_PASSWORD=${local.webapp_env.DB_PASSWORD}

    AWS_REGION=${local.webapp_env.AWS_REGION}
    S3_BUCKET=${local.webapp_env.S3_BUCKET}
    S3_PREFIX=${local.webapp_env.S3_PREFIX}
    MAX_IMAGE_MB=${local.webapp_env.MAX_IMAGE_MB}
    APP_PORT=${var.app_port}
    ENVEOF

    echo "[user_data] Installing /etc/webapp.env..." >> /var/log/user-data.log
    install -o root -g root -m 0640 "$tmpfile" /etc/webapp.env
    rm -f "$tmpfile"

    # Wait for systemd to be ready
    for i in {1..10}; do
      if systemctl list-units --type=service | grep -q webapp.service; then break; fi
      echo "[user_data] Waiting for systemd webapp.service to register ($i/10)..." >> /var/log/user-data.log
      sleep 3
    done

    if systemctl is-enabled webapp.service >/dev/null 2>&1; then
      echo "[user_data] Reloading and restarting webapp..." >> /var/log/user-data.log
      systemctl daemon-reload || true
      systemctl restart webapp || true
    else
      echo "[user_data] webapp.service not enabled; skipping restart." >> /var/log/user-data.log
    fi

    echo "[user_data] Done." >> /var/log/user-data.log
  EOF

  tags = {
    Name        = "${var.app_name}-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
    component   = "ec2"
  }

  depends_on = [
    aws_route_table_association.public_assoc,
    aws_db_instance.main,
    aws_iam_instance_profile.webapp
  ]
}
