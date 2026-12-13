data "aws_availability_zones" "singapore" {
  state    = "available"
  provider = aws.singapore
  filter {
    name   = "opt-in-status"
    values = ["opt-in-not-required", "opted-in"]
  }
}

############singapore_hub VPC #########################

resource "aws_vpc" "singapore_hub_vpc" {
  provider             = aws.singapore
  cidr_block           = var.singapore_hub_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${var.singapore_hub_name}_vpc"
    Environment = var.singapore_hub_environment
  }
}

resource "aws_subnet" "singapore_hub_private_subnet" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_hub_vpc.id
  cidr_block        = var.singapore_hub_cidr_block_private_subnet
  availability_zone = data.aws_availability_zones.singapore.names[0]
  tags = {
    Name        = "${var.singapore_hub_name}_private_subnet"
    Environment = var.singapore_hub_environment
  }
}

resource "aws_route_table" "singapore_hub_private_route_table" {
  provider = aws.singapore
  vpc_id   = aws_vpc.singapore_hub_vpc.id
  tags = {
    Name        = "${var.singapore_hub_name}_private_route_table"
    Environment = var.singapore_hub_environment
  }
}

resource "aws_route_table_association" "singapore_hub_private_route_table_association" {
  provider       = aws.singapore
  subnet_id      = aws_subnet.singapore_hub_private_subnet.id
  route_table_id = aws_route_table.singapore_hub_private_route_table.id
}

#############singapore_spoke VPC #########################

resource "aws_vpc" "singapore_spoke_vpc" {
  provider             = aws.singapore
  cidr_block           = var.singapore_spoke_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${var.singapore_spoke_name}_vpc"
    Environment = var.singapore_spoke_environment
  }
}

resource "aws_subnet" "singapore_spoke_private_subnet" {
  provider          = aws.singapore
  vpc_id            = aws_vpc.singapore_spoke_vpc.id
  cidr_block        = var.singapore_spoke_cidr_block_private_subnet
  availability_zone = data.aws_availability_zones.singapore.names[0]
  tags = {
    Name        = "${var.singapore_spoke_name}_private_subnet"
    Environment = var.singapore_spoke_environment
  }
}

resource "aws_route_table" "singapore_spoke_private_route_table" {
  provider = aws.singapore
  vpc_id   = aws_vpc.singapore_spoke_vpc.id
  tags = {
    Name        = "${var.singapore_spoke_name}_private_route_table"
    Environment = var.singapore_spoke_environment
  }
}

resource "aws_route_table_association" "singapore_spoke_private_route_table_association" {
  provider       = aws.singapore
  subnet_id      = aws_subnet.singapore_spoke_private_subnet.id
  route_table_id = aws_route_table.singapore_spoke_private_route_table.id
}