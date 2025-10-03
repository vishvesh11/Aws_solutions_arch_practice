variable "aws_region" {
  description = "The AWS region to deploy resources in."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "A unique name for the project."
  type        = string
  default     = "dns-filter"
}

variable "vpc_cidr" {
  description = "The CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "key_name" {
  description = "Name of the EC2 key pair to use."
  type        = string
  default     = "dns"
}

variable "efs_access_point_arn" {
  description = "The ARN of the EFS Access Point for the Lambda function."
  type        = string
}

variable "efs_id" {
  description = "The ID of the EFS filesystem for the EC2 instance to mount."
  type        = string
}
