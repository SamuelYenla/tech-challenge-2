# Discover available AWS Availability Zones
data "aws_availability_zones" "available" {
  state = "available"

  filter {
    name   = "zone-type"
    values = ["availability-zone"]
  }
}

# Define reusable network settings
locals {
  name_prefix = "${var.project_name}-${var.environment}"

  network_azs = {
    a = {
      az             = sort(data.aws_availability_zones.available.names)[0]
      public_netnum  = 1
      private_netnum = 11
    }

    b = {
      az             = sort(data.aws_availability_zones.available.names)[1]
      public_netnum  = 2
      private_netnum = 12
    }
  }
}

# Create the project VPC
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${local.name_prefix}-vpc"
  }
}

# Create one public subnet in each Availability Zone
resource "aws_subnet" "public" {
  for_each = local.network_azs

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value.public_netnum
  )

  map_public_ip_on_launch = false

  tags = {
    Name                     = "${local.name_prefix}-public-${each.key}"
    "kubernetes.io/role/elb" = "1"
  }
}

# Create one private subnet in each Availability Zone
resource "aws_subnet" "private" {
  for_each = local.network_azs

  vpc_id            = aws_vpc.main.id
  availability_zone = each.value.az

  cidr_block = cidrsubnet(
    var.vpc_cidr,
    8,
    each.value.private_netnum
  )

  map_public_ip_on_launch = false

  tags = {
    Name                              = "${local.name_prefix}-private-${each.key}"
    "kubernetes.io/role/internal-elb" = "1"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-igw"
  }
}

# Allocate an Elastic IP for the NAT Gateway
resource "aws_eip" "nat" {
  domain = "vpc"

  tags = {
    Name = "${local.name_prefix}-nat-eip"
  }
}

# Create a public NAT Gateway in Zone A
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.nat.id
  subnet_id     = aws_subnet.public["a"].id

  depends_on = [
    aws_internet_gateway.main
  ]

  tags = {
    Name = "${local.name_prefix}-nat"
  }
}

# Public route table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-public-rt"
  }
}

# Route public internet traffic through the IGW
resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

# Private route table
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${local.name_prefix}-private-rt"
  }
}

# Route private internet traffic through the NAT Gateway
resource "aws_route" "private_nat" {
  route_table_id         = aws_route_table.private.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.main.id
}

# Associate public subnets with the public route table
resource "aws_route_table_association" "public" {
  for_each = local.network_azs

  subnet_id      = aws_subnet.public[each.key].id
  route_table_id = aws_route_table.public.id
}

# Associate private subnets with the private route table
resource "aws_route_table_association" "private" {
  for_each = local.network_azs

  subnet_id      = aws_subnet.private[each.key].id
  route_table_id = aws_route_table.private.id
}
