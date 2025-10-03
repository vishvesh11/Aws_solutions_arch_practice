
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "ops-practice"
}

# S3 Bucket for Media
resource "aws_s3_bucket" "media_bucket" {
  bucket = var.s3_bucket_name
}

# IAM Role and Policy to allow EC2 to access S3
resource "aws_iam_role" "s3_access_role" {
  name = "practice-s3-access-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "s3_access_policy" {
  name = "practice-s3-access-policy"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "s3:GetObject",
          "s3:ListBucket",
          "s3:PutObject",   # Added for downloads
          "s3:DeleteObject" # Added for managing files
        ],
        Resource = [
          aws_s3_bucket.media_bucket.arn,
          "${aws_s3_bucket.media_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach" {
  role       = aws_iam_role.s3_access_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

resource "aws_iam_instance_profile" "s3_access_profile" {
  name = "practice-s3-access-profile"
  role = aws_iam_role.s3_access_role.name
}

# SSH Key Pair
resource "aws_key_pair" "deployer" {
  key_name   = "practice-deployer-key"
  public_key = file(var.public_key_path)
}


resource "aws_eip" "practice_ip" {
  instance = aws_instance.practice_server.id
  domain   = "vpc"
}
