variable "singapore_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-southeast-1"
}

variable "tokyo_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-northeast-1"
}

variable "aws_instance_type" {
  description = "The type of AWS instance to create."
  default     = "t3.micro"
}

##################singapore_hub VPC Variables#########################
variable "singapore_hub_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-southeast-1"
}

variable "singapore_hub_name" {
  description = "The name of the Singapore hub VPC."
  default     = "singapore-hub"
}

variable "singapore_hub_cidr_block" {
  description = "The CIDR block for the Singapore hub VPC."
  default     = "10.1.0.0/16"
}

variable "singapore_hub_environment" {
  description = "The environment for the Singapore hub VPC."
  default     = "dev"
}

variable "singapore_hub_cidr_block_private_subnet" {
  description = "The CIDR block for the private subnet in the Singapore hub VPC."
  default     = "10.1.1.0/24"
}

###################singapore_spoke VPC Variables#########################

variable "singapore_spoke_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-southeast-1"
}

variable "singapore_spoke_cidr_block" {
  description = "The CIDR block for the Singapore spoke VPC."
  default     = "172.16.0.0/16"
}

variable "singapore_spoke_name" {
  description = "The name of the Singapore spoke VPC."
  default     = "singapore-spoke"
}

variable "singapore_spoke_environment" {
  description = "The environment for the Singapore spoke VPC."
  default     = "dev"
}

variable "singapore_spoke_cidr_block_private_subnet" {
  description = "The CIDR block for the private subnet in the Singapore spoke VPC."
  default     = "172.16.1.0/24"
}

####################tokyo_hub VPC Variables#########################

variable "tokyo_hub_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-northeast-1"
}

variable "tokyo_hub_name" {
  description = "The name of the Tokyo hub VPC."
  default     = "tokyo-hub"
}

variable "tokyo_hub_cidr_block" {
  description = "The CIDR block for the Tokyo hub VPC."
  default     = "192.168.0.0/16"
}

variable "tokyo_hub_environment" {
  description = "The environment for the Tokyo hub VPC."
  default     = "dev"
}

variable "tokyo_hub_cidr_block_private_subnet" {
  description = "The CIDR block for the private subnet in the Tokyo hub VPC."
  default     = "192.168.1.0/24"
}


#####################tokyo_spoke VPC Variables#########################

variable "tokyo_spoke_region" {
  description = "The AWS region where the resources will be created."
  default     = "ap-northeast-1"
}

variable "tokyo_spoke_cidr_block" {
  description = "The CIDR block for the Tokyo spoke VPC."
  default     = "172.17.0.0/16"
}

variable "tokyo_spoke_name" {
  description = "The name of the Tokyo spoke VPC."
  default     = "tokyo-spoke"
}

variable "tokyo_spoke_environment" {
  description = "The environment for the Tokyo spoke VPC."
  default     = "dev"
}

variable "tokyo_spoke_cidr_block_private_subnet" {
  description = "The CIDR block for the private subnet in the Tokyo spoke VPC."
  default     = "172.17.1.0/24"
}


