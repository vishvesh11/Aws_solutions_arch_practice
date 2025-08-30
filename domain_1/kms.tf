resource "aws_kms_key" "practice_key" {
  description             = "practice KMS Key"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name = "${var.project_name}-s3-key"
  }
}
