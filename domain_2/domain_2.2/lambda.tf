# Iam for lambda func
resource "aws_iam_role" "lambda_execution_role" {
  name = "${var.project_name}-lambda-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" }
    }]
  })
}



resource "aws_iam_policy" "lambda_permissions_policy" {
  name = "${var.project_name}-lambda-permissions"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid      = "AllowSQSAccess",
        Effect   = "Allow",
        Action   = ["sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"],
        Resource = aws_sqs_queue.dns_queue.arn
      },
      {
        Sid      = "AllowSecretRead",
        Effect   = "Allow",
        Action   = "secretsmanager:GetSecretValue",
        Resource = "arn:aws:secretsmanager:${var.aws_region}:${data.aws_caller_identity.current.account_id}:secret:${var.project_name}/openai-api-key-*"
      },
      {
        Sid      = "AllowEFSAccess",
        Effect   = "Allow",
        Action   = ["elasticfilesystem:ClientMount", "elasticfilesystem:ClientWrite"],
        Resource = "*"
      },
      {
        Sid    = "AllowLoggingAndNetwork",
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents",
          "ec2:CreateNetworkInterface", "ec2:DescribeNetworkInterfaces", "ec2:DeleteNetworkInterface"
        ],
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_permissions_attach" {
  role       = aws_iam_role.lambda_execution_role.name
  policy_arn = aws_iam_policy.lambda_permissions_policy.arn
}

# Lambda func def
resource "aws_lambda_function" "dns_classifier" {
  function_name     = "${var.project_name}-classifier"
  role              = aws_iam_role.lambda_execution_role.arn
  handler           = "lambda_function.handler"
  runtime           = "python3.10"
  memory_size       = 1024
  timeout           = 300
  s3_bucket         = aws_s3_bucket.lambda_code_bucket.id
  s3_key            = aws_s3_object.lambda_zip_upload.key
  s3_object_version = aws_s3_object.lambda_zip_upload.version_id


  environment {
    variables = {
      DATABASE_PATH = "/mnt/efs/websites.db"
      SECRET_NAME   = "${var.project_name}/openai-api-key"
    }
  }

  file_system_config {
    arn              = var.efs_access_point_arn
    local_mount_path = "/mnt/efs"
  }

  vpc_config {
    subnet_ids         = [aws_subnet.private.id]
    security_group_ids = [aws_security_group.lambda_sg.id]
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_permissions_attach
  ]
}

resource "aws_lambda_event_source_mapping" "sqs_trigger" {
  event_source_arn = aws_sqs_queue.dns_queue.arn
  function_name    = aws_lambda_function.dns_classifier.arn
  batch_size       = 5 # Process 5 req at a time
}
