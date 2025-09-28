provider "aws" {
  region  = var.aws_region
  profile = "some-profile"
}

data "aws_caller_identity" "current" {}
data "aws_availability_zones" "available" {}

# SQS queue
resource "aws_sqs_queue" "dns_queue" {
  name                       = "${var.project_name}-queue"
  visibility_timeout_seconds = 300
  tags = {
    Name = "${var.project_name}-queue"
  }
}

resource "aws_eip" "dns_server_ip" {
  domain   = "vpc"
  instance = aws_instance.dns_server.id
}
