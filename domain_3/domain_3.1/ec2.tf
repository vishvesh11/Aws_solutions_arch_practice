resource "aws_launch_template" "practice_lt" {
  name_prefix   = "practice-lt-"
  image_id      = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = aws_key_pair.deployer.key_name
  iam_instance_profile {
    name = aws_iam_instance_profile.s3_access_profile.name
  }
  vpc_security_group_ids = [aws_security_group.practice_sg.id]

  user_data = base64encode(templatefile("${path.module}/user_data.sh.tpl", {
    s3_bucket_name = var.s3_bucket_name,
    domain_name    = var.domain_name,
    aws_region     = var.aws_region,
    email          = var.email,
    efs_id         = aws_efs_file_system.practice_efs.id
  }))
}


# Auto Scaling 
resource "aws_autoscaling_group" "practice_asg" {
  desired_capacity    = 1
  max_size            = 3
  min_size            = 1
  vpc_zone_identifier = [aws_subnet.practice_subnet.id]

  launch_template {
    id      = aws_launch_template.practice_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "practice-asg-instance"
    propagate_at_launch = true
  }
}

# Scale-out policy
resource "aws_autoscaling_policy" "scale_out" {
  name                   = "cpu-scale-out"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  autoscaling_group_name = aws_autoscaling_group.practice_asg.name
}

# CloudWatch Alarm for CPU > 70%
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "cpu-high"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 70
  alarm_actions       = [aws_autoscaling_policy.scale_out.arn]
  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.practice_asg.name
  }
}


data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}


# EC2 Instance and Elastic IP
resource "aws_instance" "practice_server" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.practice_subnet.id
  vpc_security_group_ids = [aws_security_group.practice_sg.id]
  key_name               = aws_key_pair.deployer.key_name
  iam_instance_profile   = aws_iam_instance_profile.s3_access_profile.name

  user_data = templatefile("${path.module}/user_data.sh.tpl", {
    s3_bucket_name = var.s3_bucket_name,
    domain_name    = var.domain_name,
    aws_region     = var.aws_region,
    email          = var.email
  })
  tags = {
    Name = "practice-Server"
  }
}
