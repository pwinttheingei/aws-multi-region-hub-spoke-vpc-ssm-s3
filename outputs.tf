# ==============================================================================
# VPC & Subnet Outputs
# ==============================================================================

output "singapore_hub_vpc_id" {
  description = "VPC ID for the Singapore Hub VPC"
  value       = aws_vpc.singapore_hub_vpc.id
}

output "singapore_hub_private_subnet_id" {
  description = "Private subnet ID in the Singapore Hub VPC"
  value       = aws_subnet.singapore_hub_private_subnet.id
}

output "singapore_spoke_vpc_id" {
  description = "VPC ID for the Singapore Spoke VPC"
  value       = aws_vpc.singapore_spoke_vpc.id
}

output "singapore_spoke_private_subnet_id" {
  description = "Private subnet ID in the Singapore Spoke VPC"
  value       = aws_subnet.singapore_spoke_private_subnet.id
}

output "tokyo_hub_vpc_id" {
  description = "VPC ID for the Tokyo Hub VPC"
  value       = aws_vpc.tokyo_hub_vpc.id
}

output "tokyo_hub_private_subnet_id" {
  description = "Private subnet ID in the Tokyo Hub VPC"
  value       = aws_subnet.tokyo_hub_private_subnet.id
}

output "tokyo_spoke_vpc_id" {
  description = "VPC ID for the Tokyo Spoke VPC"
  value       = aws_vpc.tokyo_spoke_vpc.id
}

output "tokyo_spoke_private_subnet_id" {
  description = "Private subnet ID in the Tokyo Spoke VPC"
  value       = aws_subnet.tokyo_spoke_private_subnet.id
}

# ==============================================================================
# VPC Peering Outputs
# ==============================================================================

output "singapore_peering_connection_id" {
  description = "VPC peering connection ID between Singapore Spoke and Singapore Hub"
  value       = aws_vpc_peering_connection.singapore_spoke_to_singapore_hub.id
}

output "tokyo_peering_connection_id" {
  description = "VPC peering connection ID between Tokyo Spoke and Tokyo Hub"
  value       = aws_vpc_peering_connection.tokyo_spoke_to_tokyo_hub.id
}

output "cross_region_peering_connection_id" {
  description = "Cross-region VPC peering connection ID between Tokyo Spoke and Singapore Hub"
  value       = aws_vpc_peering_connection.tokyo_spoke_to_singapore_hub.id
}

# ==============================================================================
# Interface VPC Endpoint DNS Names
# ==============================================================================

output "singapore_hub_endpoint_dns_names" {
  description = "DNS names for Singapore Hub Interface VPC Endpoints"
  value = {
    s3           = aws_vpc_endpoint.singapore_hub_s3_interface_endpoint.dns_entry[*].dns_name
    ssm          = aws_vpc_endpoint.singapore_hub_ssm.dns_entry[*].dns_name
    ssm_messages = aws_vpc_endpoint.singapore_hub_ssm_messages.dns_entry[*].dns_name
    ec2_messages = aws_vpc_endpoint.singapore_hub_ec2_messages.dns_entry[*].dns_name
  }
}

output "tokyo_hub_endpoint_dns_names" {
  description = "DNS names for Tokyo Hub SSM Interface VPC Endpoints"
  value = {
    ssm          = aws_vpc_endpoint.tokyo_hub_ssm.dns_entry[*].dns_name
    ssm_messages = aws_vpc_endpoint.tokyo_hub_ssm_messages.dns_entry[*].dns_name
    ec2_messages = aws_vpc_endpoint.tokyo_hub_ec2_messages.dns_entry[*].dns_name
  }
}

# ==============================================================================
# Route 53 Private Hosted Zone IDs
# ==============================================================================

output "singapore_private_hosted_zone_ids" {
  description = "Route 53 Private Hosted Zone IDs in Singapore"
  value = {
    s3           = aws_route53_zone.singapore_hub_s3.zone_id
    ssm          = aws_route53_zone.singapore_hub_ssm.zone_id
    ssm_messages = aws_route53_zone.singapore_hub_ssm_messages.zone_id
    ec2_messages = aws_route53_zone.singapore_hub_ec2_messages.zone_id
  }
}

output "tokyo_private_hosted_zone_ids" {
  description = "Route 53 Private Hosted Zone IDs in Tokyo"
  value = {
    ssm          = aws_route53_zone.tokyo_hub_ssm.zone_id
    ssm_messages = aws_route53_zone.tokyo_hub_ssm_messages.zone_id
    ec2_messages = aws_route53_zone.tokyo_hub_ec2_messages.zone_id
  }
}

# ==============================================================================
# Private EC2 Instances (IDs & Private IPs)
# ==============================================================================

output "singapore_spoke_private_instance" {
  description = "Instance ID and private IP of the Singapore Spoke private EC2 instance"
  value = {
    id         = aws_instance.singapore_spoke_private_instance.id
    private_ip = aws_instance.singapore_spoke_private_instance.private_ip
  }
}

output "tokyo_spoke_private_instance" {
  description = "Instance ID and private IP of the Tokyo Spoke private EC2 instance"
  value = {
    id         = aws_instance.tokyo_spoke_private_instance.id
    private_ip = aws_instance.tokyo_spoke_private_instance.private_ip
  }
}