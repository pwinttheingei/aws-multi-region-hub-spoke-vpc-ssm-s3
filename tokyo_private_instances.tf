
#############################################################
# TOKYO SPOKE PRIVATE INSTANCE 01
#
# To create EC2 at ap-northeast-1  Region 
# To install SSM Agent to connect to SSM Session Manager from Singapore Hub VPC via Cross-Region VPC Peering
#
# Architecture:
#
# Tokyo Spoke EC2 ---Tokyo Spoke VPC---> Cross-Region VPC Peering ---> Singapore Hub VPC ---> S3 Interface Endpoint ---> Amazon S3
#     
#############################################################

####### AMI FOR TOKYO SPOKE PRIVATE INSTANCE #########################

data "aws_ami" "tokyo_spoke_private_instance_ami" {

  provider = aws.tokyo

  owners = ["597869553021"]

  filter {
    name   = "image-id"
    values = ["ami-00c860d2d7bc19aa8"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

################### Tokyo Spoke Private Instance ###############

resource "aws_instance" "tokyo_spoke_private_instance" {
  provider               = aws.tokyo
  ami                    = data.aws_ami.tokyo_spoke_private_instance_ami.id
  instance_type          = var.aws_instance_type
  subnet_id              = aws_subnet.tokyo_spoke_private_subnet.id
  iam_instance_profile   = aws_iam_instance_profile.tokyo_spoke_session_manager_instance_profile.name
  vpc_security_group_ids = [aws_security_group.tokyo_spoke_sg.id]

  # user_data = file("${path.module}/scripts/user-data-install-ssm-agent.sh")

  user_data_replace_on_change = true
  ###########################################################
  # 3. USER DATA - INSTALL SSM AGENT FROM SINGAPORE S3
  ###########################################################
  user_data = <<-EOF
#!/bin/bash

SSM_AGENT_URL="https://s3.ap-southeast-1.amazonaws.com/amazon-ssm-ap-southeast-1/latest/debian_amd64/amazon-ssm-agent.deb"

# Download SSM Agent from Singapore S3
cd /tmp

curl -fL -o amazon-ssm-agent.deb "$SSM_AGENT_URL"

# Install SSM Agent
dpkg -i amazon-ssm-agent.deb

# Enable and start SSM Agent
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent

EOF


  tags = {
    Name        = "${var.tokyo_spoke_name}_private_instance"
    environment = var.singapore_spoke_environment
    service     = "tokyo_spoke"
  }

}