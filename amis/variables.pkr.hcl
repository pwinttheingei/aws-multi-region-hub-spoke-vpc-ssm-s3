variable "owner" {
    type        = string
    description = "The owner of the resources."
    default     = "pwint"
}

variable "aws_instance_type" {
    type        = string
    description = "The instance type for the EC2 instances."
    default     = ""
}

variable "aws_singapore_region" {
    type        = string
    description = "The AWS region for Singapore."
    default     = ""
}

variable "aws_tokyo_region" {
    type        = string
    description = "The AWS region for Tokyo."
    default     = ""
}

variable "aws_ireland_region" {
    type        = string
    description = "The AWS region for Ireland."
    default     = ""
}