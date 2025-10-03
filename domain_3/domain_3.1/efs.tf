
resource "aws_efs_file_system" "practice_efs" {
  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  tags = {
    Name = "practice-efs"
  }
}

resource "aws_efs_mount_target" "practice_efs_mt" {
  file_system_id  = aws_efs_file_system.practice_efs.id
  subnet_id       = aws_subnet.practice_subnet.id
  security_groups = [aws_security_group.practice_sg.id]
}
