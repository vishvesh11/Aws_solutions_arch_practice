resource "aws_kms_key" "db_key" {
  description             = "KMS Key for db at rest encryption"
  deletion_window_in_days = 7
  enable_key_rotation     = true

  tags = {
    Name = "${var.project_name}-db-key"
  }
}
