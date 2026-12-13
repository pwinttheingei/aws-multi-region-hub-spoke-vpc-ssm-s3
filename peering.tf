####### Peering Singapore Spoke VPC with Singapore Hub VPC ##########

resource "aws_vpc_peering_connection" "singapore_spoke_to_singapore_hub" {
  provider    = aws.singapore
  vpc_id      = aws_vpc.singapore_spoke_vpc.id
  peer_vpc_id = aws_vpc.singapore_hub_vpc.id
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name        = "${var.singapore_spoke_name}-to-${var.singapore_hub_name}-peering"
    Environment = var.singapore_spoke_environment
  }
}

resource "aws_route" "singapore_spoke_to_singapore_hub_route" {
  provider                  = aws.singapore
  route_table_id            = aws_route_table.singapore_spoke_private_route_table.id
  destination_cidr_block    = var.singapore_hub_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.singapore_spoke_to_singapore_hub.id
}

resource "aws_route" "singapore_hub_to_singapore_spoke_route" {
  provider                  = aws.singapore
  route_table_id            = aws_route_table.singapore_hub_private_route_table.id
  destination_cidr_block    = var.singapore_spoke_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.singapore_spoke_to_singapore_hub.id
}


################ Peering Tokyo Spoke VPC with Tokyo Hub VPC ##########

resource "aws_vpc_peering_connection" "tokyo_spoke_to_tokyo_hub" {
  provider    = aws.tokyo
  vpc_id      = aws_vpc.tokyo_spoke_vpc.id
  peer_vpc_id = aws_vpc.tokyo_hub_vpc.id
  auto_accept = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name        = "${var.tokyo_spoke_name}-to-${var.tokyo_hub_name}-peering"
    Environment = var.tokyo_spoke_environment
  }
}

resource "aws_route" "tokyo_spoke_to_tokyo_hub_route" {
  provider                  = aws.tokyo
  route_table_id            = aws_route_table.tokyo_spoke_private_route_table.id
  destination_cidr_block    = var.tokyo_hub_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_to_tokyo_hub.id
}

resource "aws_route" "tokyo_hub_to_tokyo_spoke_route" {
  provider                  = aws.tokyo
  route_table_id            = aws_route_table.tokyo_hub_private_route_table.id
  destination_cidr_block    = var.tokyo_spoke_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_to_tokyo_hub.id
}


############### CROSS REGION PEERING - Tokyo Spoke VPC with Singapore Hub VPC ###########

data "aws_caller_identity" "peer" {
  provider = aws.tokyo
}

resource "aws_vpc_peering_connection" "tokyo_spoke_to_singapore_hub" {
  provider      = aws.tokyo
  vpc_id        = aws_vpc.tokyo_spoke_vpc.id
  peer_vpc_id   = aws_vpc.singapore_hub_vpc.id
  peer_owner_id = data.aws_caller_identity.peer.account_id

  peer_region = var.singapore_hub_region
  auto_accept = false

  tags = {
    Name        = "${var.tokyo_spoke_name}-to-${var.singapore_hub_name}-peering"
    Environment = var.tokyo_spoke_environment
  }
}

resource "aws_vpc_peering_connection_accepter" "singapore_hub_accepter" {
  provider                  = aws.singapore
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_to_singapore_hub.id
  auto_accept               = true

  tags = {
    Name        = "${var.tokyo_spoke_name}-to-${var.singapore_hub_name}-peering-accepter"
    Environment = var.singapore_hub_environment
  }
}

resource "aws_route" "tokyo_spoke_to_singapore_hub_route" {
  provider                  = aws.tokyo
  route_table_id            = aws_route_table.tokyo_spoke_private_route_table.id
  destination_cidr_block    = var.singapore_hub_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_to_singapore_hub.id
}

resource "aws_route" "singapore_hub_to_tokyo_spoke_route" {
  provider                  = aws.singapore
  route_table_id            = aws_route_table.singapore_hub_private_route_table.id
  destination_cidr_block    = var.tokyo_spoke_cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.tokyo_spoke_to_singapore_hub.id
}
