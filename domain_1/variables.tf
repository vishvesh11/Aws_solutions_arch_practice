variable "aws_region" {
  description = "The AWS region to deploy resources in"
  type        = string
  default     = "ap-south-1"

}
variable "project_name" {
  description = "The name of the project"
  type        = string
  default     = "aws-practice1"
}
variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}
variable "public_subnet_cidr_1" {
  description = "The CIDR block for the public subnet in availability zone 1"
  type        = string
  default     = "10.0.1.0/24"
}
variable "public_subnet_cidr_2" {
  description = "The CIDR block for the public subnet in availability zone 2"
  type        = string
  default     = "10.0.2.0/24"
}
variable "private_subnet_cidr_1" {
  description = "The CIDR block for the private subnet in availability zone 1"
  type        = string
  default     = "10.0.3.0/24"
}
variable "private_subnet_cidr_2" {
  description = "The CIDR block for the private subnet in availability zone 2"
  type        = string
  default     = "10.0.4.0/24"
}
