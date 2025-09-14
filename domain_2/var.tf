variable "aws_region" {
  description = "This is the default region where all the resources will be deployed"
  type        = string
  default     = "ap-south-1"
}
variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "domain-2"
}
variable "vpc_cidr" {
  description = "Cidr of the VPC for the project"
  type        = string
  default     = "10.0.0.0/16"
}
variable "public_subnet_1" {
  description = "Cidr of the public subnet 1 for the project"
  type        = string
  default     = "10.0.1.0/24"
}

variable "public_subnet_2" {
  description = "Cidr of the public subnet 2 for the project"
  type        = string
  default     = "10.0.2.0/24"
}

variable "private_subnet_1" {
  description = "Cidr of the private subnet 1 for the project"
  type        = string
  default     = "10.0.3.0/24"
}
variable "private_subnet_2" {
  description = "Cidr of the private subnet 2 for the project"
  type        = string
  default     = "10.0.4.0/24"
}
variable "hosted_zone_id" {
  description = "Route53 hosted zone id"
  type        = string
  default     = "Z09885331FP6NQEGXD20V" # hosted zone id for vishvesh.us.kg
}
