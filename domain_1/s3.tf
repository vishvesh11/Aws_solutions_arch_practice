resource "aws_s3_bucket" "practice_bucket" {
  bucket = "${lower(var.project_name)}-secure-data-${random_id.this.hex}"

  tags = {
    Name = "${var.project_name}-bucket"
  }
}
resource "random_id" "this" {
  byte_length = 8
}
resource "aws_s3_bucket_server_side_encryption_configuration" "practice_bucket_sse" {
  bucket = aws_s3_bucket.practice_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.practice_key.arn
    }
  }
}
resource "aws_s3_bucket_public_access_block" "practice_bucket_pab" {
  bucket = aws_s3_bucket.practice_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_iam_policy" "aws_s3_kms_read_policy" {
  name        = "${var.project_name}-s3-kms-read-policy"
  description = "Policy to allow read access to S3 bucket and decrypt access using KMS key"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.practice_bucket.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
        ]
        Resource = [
          aws_kms_key.practice_key.arn
        ]
      }
    ]
  })
}
