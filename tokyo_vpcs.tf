data "aws_availability_zones" "tokyo" {
  provider = aws.tokyo
  state    = "available"
}


############tokyo_hub VPC #########################

resource "aws_vpc" "tokyo_hub_vpc" {
  provider             = aws.tokyo
  cidr_block           = var.tokyo_hub_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${var.tokyo_hub_name}_vpc"
    Environment = var.tokyo_hub_environment
  }
}

resource "aws_subnet" "tokyo_hub_private_subnet" {
  provider          = aws.tokyo
  vpc_id            = aws_vpc.tokyo_hub_vpc.id
  cidr_block        = var.tokyo_hub_cidr_block_private_subnet
  availability_zone = data.aws_availability_zones.tokyo.names[0]
  tags = {
    Name        = "${var.tokyo_hub_name}_private_subnet"
    Environment = var.tokyo_hub_environment
  }
}

resource "aws_route_table" "tokyo_hub_private_route_table" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.tokyo_hub_vpc.id
  tags = {
    Name        = "${var.tokyo_hub_name}_private_route_table"
    Environment = var.tokyo_hub_environment
  }
}

resource "aws_route_table_association" "tokyo_hub_private_route_table_association" {
  provider       = aws.tokyo
  subnet_id      = aws_subnet.tokyo_hub_private_subnet.id
  route_table_id = aws_route_table.tokyo_hub_private_route_table.id
}


############tokyo_spoke VPC #########################

resource "aws_vpc" "tokyo_spoke_vpc" {
  provider             = aws.tokyo
  cidr_block           = var.tokyo_spoke_cidr_block
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = {
    Name        = "${var.tokyo_spoke_name}_vpc"
    Environment = var.tokyo_spoke_environment
  }
}

resource "aws_subnet" "tokyo_spoke_private_subnet" {
  provider          = aws.tokyo
  vpc_id            = aws_vpc.tokyo_spoke_vpc.id
  cidr_block        = var.tokyo_spoke_cidr_block_private_subnet
  availability_zone = data.aws_availability_zones.tokyo.names[0]
  tags = {
    Name        = "${var.tokyo_spoke_name}_private_subnet"
    Environment = var.tokyo_spoke_environment
  }
}

resource "aws_route_table" "tokyo_spoke_private_route_table" {
  provider = aws.tokyo
  vpc_id   = aws_vpc.tokyo_spoke_vpc.id
  tags = {
    Name        = "${var.tokyo_spoke_name}_private_route_table"
    Environment = var.tokyo_spoke_environment
  }
}

resource "aws_route_table_association" "tokyo_spoke_private_route_table_association" {
  provider       = aws.tokyo
  subnet_id      = aws_subnet.tokyo_spoke_private_subnet.id
  route_table_id = aws_route_table.tokyo_spoke_private_route_table.id
}

