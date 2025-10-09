data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  # Take the first 3 AZs available to THIS account in THIS region
  azs = slice(data.aws_availability_zones.available.names, 0, 3)
}