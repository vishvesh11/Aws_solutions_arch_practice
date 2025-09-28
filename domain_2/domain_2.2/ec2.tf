# Iam for ec2
resource "aws_iam_role" "ec2_role" {
  name = "${var.project_name}-ec2-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Action    = "sts:AssumeRole",
      Effect    = "Allow",
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
  tags = {
    Name = "${var.project_name}-ec2-role"
  }
}

resource "aws_iam_policy" "ec2_policy" {
  name = "${var.project_name}-ec2-policy"
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = "sqs:SendMessage",
        Effect   = "Allow",
        Resource = aws_sqs_queue.dns_queue.arn
      },
      {
        Action   = "elasticfilesystem:ClientMount",
        Effect   = "Allow",
        Resource = "*" # make it specific
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ec2_attach" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = aws_iam_policy.ec2_policy.arn
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.project_name}-dns-ec2-profile"
  role = aws_iam_role.ec2_role.name
}


# Ec2 config
data "aws_ami" "ubuntu_arm" {
  most_recent = true
  owners      = ["099720109477"] # for ubuntu
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-arm64-server-*"]
  }
  filter {
    name   = "architecture"
    values = ["arm64"] # using arm coz it's cheaper
  }
}

resource "aws_instance" "dns_server" {
  ami           = data.aws_ami.ubuntu_arm.id
  instance_type = "t4g.medium"
  subnet_id     = aws_subnet.public.id
  key_name      = var.key_name

  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  vpc_security_group_ids = [aws_security_group.dns_server_sg.id, aws_security_group.efs_client_sg.id]

  user_data = <<-EOF
              #!/bin/bash
              set -xe
              apt-get update -y
              apt-get install -y unbound python3-pip git nfs-common
              pip3 install boto3
              
              # Mount EFS
              mkdir -p /mnt/efs
              mount -t nfs4 -o nfsvers=4.1,rsize=1048576,wsize=1048576,hard,timeo=600,retrans=2,noresvport ${var.efs_id}.efs.${var.aws_region}.amazonaws.com:/ /mnt/efs

              # Enable Unbound control utility
              unbound-control-setup
              EOF

  tags = { Name = "${var.project_name}-unbound" }
}
