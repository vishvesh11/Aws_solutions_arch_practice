resource "aws_launch_template" "main" {
  name_prefix            = "${var.project_name}-main"
  image_id               = "ami-0c02fb55956c7d316" # Amazon Linux 2023 AMI
  instance_type          = "t4.micro"
  key_name               = aws_key_pair.vishvesh_key.key_name
  vpc_security_group_ids = [aws_security_group.backend_seg.id]
  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "${var.project_name}-ec2-instance"
    }
  }
}

resource "aws_autoscaling_group" "main" {
  desired_capacity    = 2
  max_size            = 4
  min_size            = 1
  health_check_type   = "EC2"
  vpc_zone_identifier = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }
  target_group_arns = [aws_lb_target_group.main.arn]
  lifecycle {
    create_before_destroy = true
  }

}
resource "aws_autoscaling_policy" "main" {
  name                   = "${var.project_name}-scale-up"
  autoscaling_group_name = aws_autoscaling_group.main.name
  policy_type            = "TargetTrackingScaling"
  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0
  }

}
