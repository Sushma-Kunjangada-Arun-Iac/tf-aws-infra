# Find most recent AMI you built in this DEV account
data "aws_ami" "latest_app" {
  owners      = ["self"]
  most_recent = true

  # Match Packer AMI name pattern from ubuntu-ami.pkr.hcl (e.g., webapp-ubuntu24-*)
  filter {
    name   = "name"
    values = ["${var.app_name}-ubuntu24-*"]
  }

  # Match Packer tags
  filter {
    name   = "tag:App"
    values = [var.app_name]
  }
  filter {
    name   = "tag:Environment"
    values = [var.environment]
  }
}

locals {
  selected_ami_id = var.ami_id != "" ? var.ami_id : data.aws_ami.latest_app.id
}
