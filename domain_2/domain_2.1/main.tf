terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}
provider "aws" {
  region = var.aws_region

}
resource "random_password" "db_pass" {
  length  = 16
  special = true
}
resource "aws_secretsmanager_secret" "db_pass" {
  name = "${var.project_name}-db-pass"

  description = "This secret contains the password for the RDS instance"

  tags = {
    Name = "${var.project_name}-db-pass"
  }

}
resource "aws_secretsmanager_secret_version" "db_pass_version" {
  secret_id     = aws_secretsmanager_secret.db_pass.id
  secret_string = random_password.db_pass.result
}
resource "aws_key_pair" "vishvesh_key" {
  key_name   = "vishvesh-key"
  public_key = file("my-aws-key.pub")
}
