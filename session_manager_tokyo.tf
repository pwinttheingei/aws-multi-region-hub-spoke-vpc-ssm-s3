##############  Tokyo spoke IAM Role for Session Manager ##############

###########  Tokyo spoke IAM Role for EC2 instances to use Session Manager ##############

resource "aws_iam_role" "tokyo_spoke_session_manager_role" {
  provider = aws.tokyo
  name     = "${var.tokyo_spoke_name}_session_manager_role"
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
    Name        = "${var.tokyo_spoke_name}_session_manager_role"
    Environment = var.tokyo_spoke_environment
  }
}

##########  Tokyo spoke  Attach IAM Policy(that managed by AWS) for EC2 instances to use Session Manager ##############

resource "aws_iam_role_policy_attachment" "tokyo_spoke_session_manager_policy_attachment" {
  provider   = aws.tokyo
  role       = aws_iam_role.tokyo_spoke_session_manager_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

############ Tokyo spoke IAM Instance Profile for EC2 instances to use Session Manager ##############

resource "aws_iam_instance_profile" "tokyo_spoke_session_manager_instance_profile" {
  provider = aws.tokyo
  name     = "${var.tokyo_spoke_name}_session_manager_instance_profile"
  role     = aws_iam_role.tokyo_spoke_session_manager_role.name

  tags = {
    Name        = "${var.tokyo_spoke_name}_session_manager_instance_profile"
    Environment = var.tokyo_spoke_environment
  }
}

############### Tokyo Hub VPC Interface Endpoint for SSM ##########################

resource "aws_vpc_endpoint" "tokyo_hub_ssm" {
  provider            = aws.tokyo
  vpc_id              = aws_vpc.tokyo_hub_vpc.id
  service_name        = "com.amazonaws.ap-northeast-1.ssm"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.tokyo_hub_sg.id] #inbound rule for SSM Agent to connect to SSM Interface Endpoint
  subnet_ids          = [aws_subnet.tokyo_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.tokyo_hub_name}_ssm_interface_endpoint"
    Environment = var.tokyo_hub_environment
  }
}

########### Tokyo Hub VPC Interface Endpoint for SSM Messages ##########################

resource "aws_vpc_endpoint" "tokyo_hub_ssm_messages" {
  provider            = aws.tokyo
  vpc_id              = aws_vpc.tokyo_hub_vpc.id
  service_name        = "com.amazonaws.ap-northeast-1.ssmmessages"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.tokyo_hub_sg.id] #inbound rule for SSM Agent to connect to SSM Messages Interface Endpoint
  subnet_ids          = [aws_subnet.tokyo_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.tokyo_hub_name}_ssm_messages_interface_endpoint"
    Environment = var.tokyo_hub_environment
  }
}

############### Tokyo Hub VPC Interface Endpoint for EC2 messages ##########################

resource "aws_vpc_endpoint" "tokyo_hub_ec2_messages" {
  provider            = aws.tokyo
  vpc_id              = aws_vpc.tokyo_hub_vpc.id
  service_name        = "com.amazonaws.ap-northeast-1.ec2messages"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.tokyo_hub_sg.id] #inbound rule for SSM Agent to connect to EC2 Messages Interface Endpoint
  subnet_ids          = [aws_subnet.tokyo_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.tokyo_hub_name}_ec2_messages_interface_endpoint"
    Environment = var.tokyo_hub_environment
  }
}
