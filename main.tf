locals {
  project = "csye6225"
}

# -------------------------------------------------------------------
# Create 3 Public Subnets (1 per AZ)
# -------------------------------------------------------------------
resource "aws_subnet" "public" {
  for_each = {
    a = var.public_subnet_cidrs[0]
    b = var.public_subnet_cidrs[1]
    c = var.public_subnet_cidrs[2]
  }

  vpc_id                  = aws_vpc.csye6225.id
  cidr_block              = each.value
  availability_zone       = "${var.aws_region}${each.key}"
  map_public_ip_on_launch = true

  tags = {
    Name        = "public-subnet-${each.key}-${var.name_suffix}"
    project     = local.project
    environment = var.environment
    owner       = var.owner
    type        = "public"
  }
}

# -------------------------------------------------------------------
# Create 3 Private Subnets (1 per AZ)
# -------------------------------------------------------------------
resource "aws_subnet" "private" {
  for_each = {
    a = var.private_subnet_cidrs[0]
    b = var.private_subnet_cidrs[1]
    c = var.private_subnet_cidrs[2]
  }

  vpc_id            = aws_vpc.csye6225.id
  cidr_block        = each.value
  availability_zone = "${var.aws_region}${each.key}"

  tags = {
    Name        = "private-subnet-${each.key}-${var.name_suffix}"
    project     = local.project
    environment = var.environment
    owner       = var.owner
    type        = "private"
  }
}

# -------------------------------------------------------------------
# Internet Gateway (for public internet access)
# -------------------------------------------------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.csye6225.id

  tags = {
    Name        = "igw-${var.name_suffix}"
    project     = local.project
    environment = var.environment
    owner       = var.owner
  }
}

# -------------------------------------------------------------------
# Public Route Table + 0.0.0.0/0 -> IGW
# -------------------------------------------------------------------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.csye6225.id

  tags = {
    Name        = "public-rt-${var.name_suffix}"
    project     = local.project
    environment = var.environment
    owner       = var.owner
    type        = "public"
  }
}

resource "aws_route" "public_default_inet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# Associate all public subnets to the public RT
resource "aws_route_table_association" "public_assoc" {
  for_each       = aws_subnet.public
  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# -------------------------------------------------------------------
# Private Route Table (no default internet route)
# -------------------------------------------------------------------
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.csye6225.id

  tags = {
    Name        = "private-rt-${var.name_suffix}"
    project     = local.project
    environment = var.environment
    owner       = var.owner
    type        = "private"
  }
}

# Associate all private subnets to the private RT
resource "aws_route_table_association" "private_assoc" {
  for_each       = aws_subnet.private
  subnet_id      = each.value.id
  route_table_id = aws_route_table.private.id
}
