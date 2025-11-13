# main.tf
# -------------------------------------------------------------------
# Create Public Subnets
# -------------------------------------------------------------------
resource "aws_subnet" "public" {
  # Key by index so keys stay unique even when 2 subnets land in same AZ
  for_each = {
    for idx, cidr in var.public_subnet_cidrs :
    tostring(idx) => {
      cidr = cidr
      az   = local.azs[idx % length(local.azs)] # round-robin across AZs
    }
  }

  vpc_id                  = aws_vpc.csye6225.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = {
    Name        = "public-subnet-${each.key}-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
    type        = "public"
  }
}


# -------------------------------------------------------------------
# Create Private Subnets
# -------------------------------------------------------------------
resource "aws_subnet" "private" {
  for_each = {
    for idx, cidr in var.private_subnet_cidrs :
    tostring(idx) => {
      cidr = cidr
      az   = local.azs[idx % length(local.azs)] # same round-robin
    }
  }

  vpc_id            = aws_vpc.csye6225.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = {
    Name        = "private-subnet-${each.key}-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
    type        = "private"
  }
}


# -------------------------------------------------------------------
# Internet Gateway
# -------------------------------------------------------------------
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.csye6225.id

  tags = {
    Name        = "igw-${var.name_suffix}"
    project     = var.project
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
    project     = var.project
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
# Private Route Table
# -------------------------------------------------------------------
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.csye6225.id

  tags = {
    Name        = "private-rt-${var.name_suffix}"
    project     = var.project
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


# -------------------------------------------------------------------
# NAT Gateway for Private Subnets
# -------------------------------------------------------------------

# Allocate Elastic IP for NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"
  tags = {
    Name        = "nat-eip-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }
}

# NAT Gateway in the first public subnet
resource "aws_nat_gateway" "nat_gw" {
  allocation_id = aws_eip.nat.id
  subnet_id     = values(aws_subnet.public)[0].id

  tags = {
    Name        = "nat-gw-${var.name_suffix}"
    project     = var.project
    environment = var.environment
    owner       = var.owner
  }

  depends_on = [aws_internet_gateway.igw]
}

# Route all outbound traffic from private RT through the NAT Gateway
resource "aws_route" "private_default_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat_gw.id
}

