resource "aws_vpc_endpoint" "singapore_hub_s3_interface_endpoint" {
  provider            = aws.singapore
  vpc_id              = aws_vpc.singapore_hub_vpc.id
  service_name        = "com.amazonaws.ap-southeast-1.s3"
  vpc_endpoint_type   = "Interface"
  security_group_ids  = [aws_security_group.singapore_hub_sg.id] #inbound rule for SSM Agent to download via S3 Interface Endpoint
  subnet_ids          = [aws_subnet.singapore_hub_private_subnet.id]
  private_dns_enabled = false
  ip_address_type     = "ipv4"

  tags = {
    Name        = "${var.singapore_hub_name}_s3_interface_endpoint"
    Environment = var.singapore_hub_environment
  }

}