
resource "aws_s3_bucket" "lambda_code_bucket" {
  bucket = "lambda-artifacts-${var.project_name}-${data.aws_caller_identity.current.account_id}"
  tags = {
    Name = "${var.project_name}-lambda-artifacts"
  }
}

# to indicate the version of lambda func being used
resource "aws_s3_bucket_versioning" "lambda_code_bucket_versioning" {
  bucket = aws_s3_bucket.lambda_code_bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}

# uploads lambda fuc code(zip) to an s3 bucket
resource "aws_s3_object" "lambda_zip_upload" {
  bucket      = aws_s3_bucket.lambda_code_bucket.id
  key         = "lambda_package.zip"
  source      = "../lambda_package.zip"
  source_hash = filemd5("../lambda_package.zip")
}
