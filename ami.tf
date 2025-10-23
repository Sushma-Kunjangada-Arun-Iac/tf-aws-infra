# ami.tf
# Auto-discover the latest AMI shared from DEV (only if ami_id not provided)
data "aws_ami" "latest_app" {
  count       = var.ami_id == "" ? 1 : 0
  owners      = [var.dev_account_id] # AMI lives in DEV; shared to DEMO
  most_recent = true

  # Match Packer AMI naming pattern, e.g., "webapp-ubuntu24-YYYYMMDDHHMMSS"
  filter {
    name   = "name"
    values = ["${var.app_name}-ubuntu24-*"]
  }

  # Match tag added by Packer
  filter {
    name   = "tag:App"
    values = [var.app_name]
  }

  # Do NOT filter on Environment here; the AMI was built in DEV but used in DEMO
  # (If you tagged Project too, you can add: tag:Project = csye6225)
  # filter {
  #   name   = "tag:Project"
  #   values = ["csye6225"]
  # }
}

locals {
  selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.latest_app[0].id
}

