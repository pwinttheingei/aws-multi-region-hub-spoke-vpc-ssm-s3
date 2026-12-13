#################### singapore_spoke IAM Role and Policy  for Session Manager #########################

############# singapore spoke IAM Role for EC2 instances to use Session Manager ##############

resource "aws_iam_role" "singapore_spoke_session_manager_role" {
  provider = aws.singapore
  name     = "${var.singapore_spoke_name}_session_manager_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Name        = "${var.singapore_spoke_name}_session_manager_role"
    Environment = var.singapore_spoke_environment
  }
}

##########  singapore spoke Attach IAM Policy(that managed by AWS) for EC2 instances to use Session Manager ##############

resource "aws_iam_role_policy_attachment" "singapore_spoke_session_manager_policy_attachment" {
  provider   = aws.singapore
  role       = aws_iam_role.singapore_spoke_session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

########### singapore spoke IAM Instance Profile for EC2 instances to use Session Manager ##############

resource "aws_iam_instance_profile" "singapore_spoke_session_manager_instance_profile" {
  provider = aws.singapore
  name     = "${var.singapore_spoke_name}_session_manager_instance_profile"
  role     = aws_iam_role.singapore_spoke_session_manager_role.name

  tags = {
    Name        = "${var.singapore_spoke_name}_session_manager_instance_profile"
    Environment = var.singapore_spoke_environment
  }
}



################# Singapore Hub VPC Interface Endpoint for SSM ##########################

resource "aws_vpc_endpoint" "singapore_hub_ssm" {
  provider            = aws.singapore
  vpc_id              = aws_vpc.singapore_hub_vpc.id
  service_name        = "com.amazonaws.ap-southeast-1.ssm"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.singapore_hub_sg.id] #inbound rule for SSM Agent to connect to SSM Interface Endpoint
  subnet_ids          = [aws_subnet.singapore_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.singapore_hub_name}_ssm_endpoint"
    Environment = var.singapore_hub_environment
  }

}

################### Singapore Hub VPC Interface Endpoint for SSM Messages ##########################

resource "aws_vpc_endpoint" "singapore_hub_ssm_messages" {
  provider            = aws.singapore
  vpc_id              = aws_vpc.singapore_hub_vpc.id
  service_name        = "com.amazonaws.ap-southeast-1.ssmmessages"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.singapore_hub_sg.id] #inbound rule for SSM Agent to connect to SSM Messages Interface Endpoint
  subnet_ids          = [aws_subnet.singapore_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.singapore_hub_name}_ssm_messages_endpoint"
    Environment = var.singapore_hub_environment
  }

}


################ Singapore Hub VPV Interface Endpoint for Ec2 Messages ##########################

resource "aws_vpc_endpoint" "singapore_hub_ec2_messages" {
  provider            = aws.singapore
  vpc_id              = aws_vpc.singapore_hub_vpc.id
  service_name        = "com.amazonaws.ap-southeast-1.ec2messages"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.singapore_hub_sg.id] #inbound rule for SSM Agent to connect to Ec2 Messages Interface Endpoint
  subnet_ids          = [aws_subnet.singapore_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.singapore_hub_name}_ec2_messages_endpoint"
    Environment = var.singapore_hub_environment
  }

}