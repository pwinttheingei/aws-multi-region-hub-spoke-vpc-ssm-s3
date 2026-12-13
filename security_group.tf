###### Security Group for Singapore ######

resource "aws_security_group" "singapore_hub_sg" {
  provider    = aws.singapore
  name        = "${var.singapore_hub_name}-sg"
  description = "Security group for Singapore hub VPC"
  vpc_id      = aws_vpc.singapore_hub_vpc.id

  tags = {
    Name = "${var.singapore_hub_name}-sg"
  }
}

######## Ingress rule for HTTPS Traffic from singapore hub to S3 (for SSM Agent to download via S3 Interface Endpoint) ##############

resource "aws_vpc_security_group_ingress_rule" "singapore_hub_s3_sg" {
  provider          = aws.singapore
  description       = "Allow HTTPS traffic from Singapore hub to S3"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = var.singapore_hub_cidr_block

  tags = {
    Name        = "${var.singapore_hub_name}_ssm_agent_s3_egress_rule"
    Environment = var.singapore_hub_environment
  }
}

############## Allow HTTPS from Singapore Spoke to Singapore Hub S3 Endpoint ##############

resource "aws_vpc_security_group_ingress_rule" "singapore_spoke_to_hub_s3_endpoint" {
  provider          = aws.singapore
  description       = "Allow HTTPS traffic from Singapore spoke to Singapore hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = var.singapore_spoke_cidr_block

  tags = {
    Name        = "${var.singapore_hub_name}_ssm_agent_s3_egress_rule"
    Environment = var.singapore_hub_environment
  }
}

############## Allow HTTPS from Tokyo Spoke to Singapore Hub S3 Endpoint ##############

resource "aws_vpc_security_group_ingress_rule" "tokyo_spoke_to_singapore_hub_s3_endpoint" {
  provider          = aws.singapore
  description       = "Allow HTTPS traffic from Tokyo spoke to Singapore hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = var.tokyo_spoke_cidr_block

  tags = {
    Name        = "${var.tokyo_hub_name}_ssm_agent_s3_egress_rule"
    Environment = var.tokyo_spoke_environment
  }
}

############### Egress rule for Singapore Hub to allow all outbound traffic (VPC Endpoints need service communication each other) ##############

resource "aws_vpc_security_group_egress_rule" "singapore_hub_sg_egress_rule" {
  provider          = aws.singapore
  description       = "Allow all outbound traffic from Singapore hub"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.singapore_hub_sg.id
  cidr_ipv4         = "0.0.0.0/0"

  tags = {
    Name        = "${var.singapore_hub_name}_egress_rule"
    Environment = var.singapore_hub_environment
  }
}

################# Singapore Spoke Security Group #########################

resource "aws_security_group" "singapore_spoke_sg" {
  provider    = aws.singapore
  name        = "${var.singapore_spoke_name}-sg"
  description = "Security group for Singapore spoke VPC"
  vpc_id      = aws_vpc.singapore_spoke_vpc.id

  tags = {
    Name = "${var.singapore_spoke_name}-sg"
  }
}

######### Egress rule for HTTPs traffic from singapore spoke to Singapore hub S3 Interface Endpoint (for SSM Agent to download via S3 Interface Endpoint) ##############

resource "aws_vpc_security_group_egress_rule" "singapore_spoke_sg_egress_rule" {
  provider          = aws.singapore
  description       = "Allow HTTPS traffic from Singapore spoke to Singapore hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.singapore_spoke_sg.id
  cidr_ipv4         = var.singapore_hub_cidr_block

  tags = {
    Name        = "${var.singapore_spoke_name}_egress_rule"
    Environment = var.singapore_spoke_environment
  }
}

########## Tokyo Hub Security Group ##############

resource "aws_security_group" "tokyo_hub_sg" {
  provider    = aws.tokyo
  name        = "${var.tokyo_hub_name}-sg"
  description = "Security group for Tokyo hub VPC"
  vpc_id      = aws_vpc.tokyo_hub_vpc.id

  tags = {
    Name = "${var.tokyo_hub_name}-sg"
  }
}

########## Ingress rule for HTTPS traffic from Tokyo spoke to Tokyo hub S3 Interface Endpoint (for SSM Agent to download via S3 Interface Endpoint) ##############

resource "aws_vpc_security_group_ingress_rule" "tokyo_spoke_to_hub_s3_endpoint" {
  provider          = aws.tokyo
  description       = "Allow HTTPS traffic from Tokyo spoke to Tokyo hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4         = var.tokyo_spoke_cidr_block

  tags = {
    Name        = "${var.tokyo_hub_name}_ssm_agent_s3_egress_rule"
    Environment = var.tokyo_hub_environment
  }
}

########### Allow HTTPS traffic from Singapore spoke to Tokyo hub S3 Interface Endpoint (for SSM Agent to download via S3 Interface Endpoint) ##############

resource "aws_vpc_security_group_ingress_rule" "singapore_spoke_to_tokyo_hub_s3_endpoint" {
  provider          = aws.tokyo
  description       = "Allow HTTPS traffic from Singapore spoke to Tokyo hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4         = var.singapore_spoke_cidr_block

  tags = {
    Name        = "${var.tokyo_hub_name}_ssm_agent_s3_egress_rule"
    Environment = var.tokyo_hub_environment
  }
}

############ Egress rule for Tokyo Hub to allow all outbound traffic (VPC Endpoints need service communication each other) ##############

resource "aws_vpc_security_group_egress_rule" "tokyo_hub_sg_egress_rule" {
  provider          = aws.tokyo
  description       = "Allow all outbound traffic from Tokyo hub"
  ip_protocol       = "-1"
  security_group_id = aws_security_group.tokyo_hub_sg.id
  cidr_ipv4         = "0.0.0.0/0"

  tags = {
    Name        = "${var.tokyo_hub_name}_egress_rule"
    Environment = var.tokyo_hub_environment
  }
}


################### tokyo_spoke Security Group #########################

resource "aws_security_group" "tokyo_spoke_sg" {
  provider    = aws.tokyo
  name        = "${var.tokyo_spoke_name}-sg"
  description = "Security group for Tokyo spoke VPC"
  vpc_id      = aws_vpc.tokyo_spoke_vpc.id

  tags = {
    Name = "${var.tokyo_spoke_name}-sg"
  }
}

############# tokyo_spoke Egress rule for HTTPS traffic to Tokyo hub S3 Interface Endpoint (for SSM Agent to download via S3 Interface Endpoint) ##############

resource "aws_vpc_security_group_egress_rule" "tokyo_spoke_sg_egress_rule" {
  provider          = aws.tokyo
  description       = "Allow HTTPS traffic from Tokyo spoke to Tokyo hub S3 endpoint"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.tokyo_spoke_sg.id
  cidr_ipv4         = var.tokyo_hub_cidr_block

  tags = {
    Name        = "${var.tokyo_spoke_name}_egress_rule"
    Environment = var.tokyo_spoke_environment
  }
}

############# tokyo_spoke Egress rule for HTTPS traffic to Singapore hub endpoints over cross-region peering ##############

resource "aws_vpc_security_group_egress_rule" "tokyo_spoke_to_singapore_hub_https" {
  provider          = aws.tokyo
  description       = "Allow HTTPS from Tokyo spoke to Singapore hub endpoints over cross-region peering"
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  security_group_id = aws_security_group.tokyo_spoke_sg.id
  cidr_ipv4         = var.singapore_hub_cidr_block

  tags = {
    Name        = "${var.tokyo_spoke_name}_to_singapore_hub_egress_rule"
    Environment = var.tokyo_spoke_environment
  }
}