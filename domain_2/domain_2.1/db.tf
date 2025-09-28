resource "aws_db_subnet_group" "default" {
  name       = "main"
  subnet_ids = [aws_subnet.private_1.id, aws_subnet.private_2.id]
  tags = {
    name = "${var.project_name}-db-subnet-group"
  }
}

resource "aws_db_parameter_group" "main" {
  name        = "${var.project_name}-db-param-gp"
  description = "Database parameter group for ${var.project_name}-db-param-gp"
  family      = "postgres14"
  parameter {
    name  = "rds.force_ssl"
    value = 1
  }


}

resource "aws_db_instance" "main" {
  storage_encrypted      = true
  kms_key_id             = aws_kms_key.db_key.arn
  instance_class         = "db.t3.micro"
  multi_az               = true
  parameter_group_name   = aws_db_parameter_group.main.name
  username               = "master"
  password               = random_password.db_pass.result
  allocated_storage      = 10
  engine                 = "postgres"
  engine_version         = "14.10"
  db_subnet_group_name   = aws_db_subnet_group.default.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  skip_final_snapshot    = false # to be changed to true in production
  identifier             = "${var.project_name}-db-instance"
  publicly_accessible    = false
  tags = {
  Name = "${var.project_name}-db-instance" }
}
resource "aws_db_instance" "replica" {
  replicate_source_db = aws_db_instance.main.identifier
  instance_class      = "db.t3.micro"

}
