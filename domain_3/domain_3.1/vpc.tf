
resource "aws_vpc" "practice_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "practice-vpc"
  }
}

resource "aws_subnet" "practice_subnet" {
  vpc_id                  = aws_vpc.practice_vpc.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  tags = {
    Name = "practice-public-subnet"
  }
}

resource "aws_internet_gateway" "practice_igw" {
  vpc_id = aws_vpc.practice_vpc.id
  tags = {
    Name = "practice-igw"
  }
}

resource "aws_route_table" "practice_rt" {
  vpc_id = aws_vpc.practice_vpc.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.practice_igw.id
  }
  tags = {
    Name = "practice-route-table"
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.practice_subnet.id
  route_table_id = aws_route_table.practice_rt.id
}

# Security Group (Firewall Rules)
resource "aws_security_group" "practice_sg" {
  name        = "practice-sg"
  description = "Allow SSH, HTTP, and HTTPS traffic"
  vpc_id      = aws_vpc.practice_vpc.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
