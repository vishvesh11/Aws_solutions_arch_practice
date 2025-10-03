variable "aws_region" {
  type    = string
  default = "ap-south-1"
}

variable "instance_type" {
  type = string
}
variable "public_key_path" {
  type = string
}
variable "s3_bucket_name" {
  type    = string
  default = "test-store"
}
variable "domain_name" {
  type = string
}

variable "email" {
  type = string
}
