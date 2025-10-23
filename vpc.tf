# vpc.tf
resource "aws_vpc" "csye6225" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "csye6225-vpc-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

