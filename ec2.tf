# ec2.tf
# Choose the first public subnet deterministically
locals {
  public_subnet_ids_ordered = sort([for s in aws_subnet.public : s.id])
  first_public_subnet_id    = local.public_subnet_ids_ordered[0]
}

locals {
  webapp_env = {
    # --- DB (all from vars or module outputs) ---
    DB_ENGINE   = var.db_engine
    DB_HOST     = aws_db_instance.main.address # << use live RDS endpoint
    DB_PORT     = var.db_port
    DB_NAME     = "csye6225" # per rubric
    DB_USER     = "csye6225"
    DB_PASSWORD = var.db_password # ← use a variable

    # --- Images/S3 ---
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

  iam_instance_profile = aws_iam_instance_profile.webapp.name

  # Root volume spec per rubric
  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  # Do NOT protect against termination
  disable_api_termination = false

  user_data = <<-EOF
    #!/bin/bash
    set -Eeuo pipefail

    tmpfile=$(mktemp)
    cat >"$tmpfile" <<ENVEOF
    # --- DB ---
    DB_ENGINE=${local.webapp_env.DB_ENGINE}
    DB_HOST=${local.webapp_env.DB_HOST}
    DB_PORT=${local.webapp_env.DB_PORT}
    DB_NAME=${local.webapp_env.DB_NAME}
    DB_USER=${local.webapp_env.DB_USER}
    DB_PASSWORD=${local.webapp_env.DB_PASSWORD}

    # --- Images/S3 ---
    AWS_REGION=${local.webapp_env.AWS_REGION}
    S3_BUCKET=${local.webapp_env.S3_BUCKET}
    S3_PREFIX=${local.webapp_env.S3_PREFIX}
    MAX_IMAGE_MB=${local.webapp_env.MAX_IMAGE_MB}
    ENVEOF

    install -o root -g root -m 0640 "$tmpfile" /etc/webapp.env
    rm -f "$tmpfile"

    # If the service already exists in the AMI, pick it up
    if systemctl is-enabled webapp.service >/dev/null 2>&1; then
      systemctl daemon-reload || true
      systemctl restart webapp || true
    fi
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

