data "aws_ami" "amazon_linux" {
  most_recent = true

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-arm64-gp2"]
  }
  owners = ["amazon"] # Amazon
}

resource "aws_instance" "web" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t4g.small"
  subnet_id              = aws_subnet.public_1.id
  vpc_security_group_ids = [aws_security_group.web_seg.id]
  key_name               = aws_key_pair.vishvesh_key.key_name
  user_data              = <<-EOF
              #!/bin/bash
              yum update -y
              yum install -y httpd
              systemctl start httpd
              systemctl enable httpd
              echo "<h1>Hello from the Public Instance</h1>" > /var/www/html/index.html
              EOF
  tags = {
  Name = "${var.project_name}-web-server" }

}

resource "aws_instance" "backend" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = "t4g.small"
  subnet_id              = aws_subnet.private_1.id
  vpc_security_group_ids = [aws_security_group.backend_seg.id]
  key_name               = aws_key_pair.vishvesh_key.key_name
  iam_instance_profile   = aws_iam_instance_profile.ec2_s3_profile.name

  tags = {
  Name = "${var.project_name}-backend-server" }
}



