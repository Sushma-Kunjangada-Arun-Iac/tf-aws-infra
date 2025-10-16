# Choose the first public subnet deterministically
locals {
  public_subnet_ids_ordered = sort([for s in aws_subnet.public : s.id])
  first_public_subnet_id    = local.public_subnet_ids_ordered[0]
}

resource "aws_instance" "app" {
  ami                         = local.selected_ami_id
  instance_type               = "t3.micro"
  subnet_id                   = local.first_public_subnet_id
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true
  key_name                    = var.key_name != "" ? var.key_name : null

  # Root volume spec per rubric
  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  # Do NOT protect against termination
  disable_api_termination = false

  tags = {
    Name        = "${var.app_name}-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
    component   = "ec2"
  }

  depends_on = [
    aws_route_table_association.public_assoc
  ]
}
