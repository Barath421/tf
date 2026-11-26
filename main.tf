provider "aws" {
  region                   = "ap-southeast-2"
  shared_credentials_files = ["~/.aws/credentials"]
}

resource "aws_vpc" "my_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "my_vpc"
  }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.my_vpc.id
  availability_zone = "ap-southeast-2a"
  cidr_block        = "10.0.1.0/24"
  tags = {
    Name = "public_subnet"
  }
}
resource "aws_subnet" "private" {
  vpc_id            = aws_vpc.my_vpc.id
  availability_zone = "ap-southeast-2b"
  cidr_block        = "10.0.2.0/24"
  tags = {
    Name = "private_subnet"
  }
}
resource "aws_internet_gateway" "my_network" {
  vpc_id = aws_vpc.my_vpc.id
}
resource "aws_route_table" "way_to_network" {
  vpc_id = aws_vpc.my_vpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.my_network.id
  }
}
resource "aws_route_table_association" "way_to_network" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.way_to_network.id
}
resource "aws_security_group" "allow_ssh" {
  name        = "allow_ssh"
  description = "Allow SSH inbound traffic"
  vpc_id      = aws_vpc.my_vpc.id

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

    egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "my_instance" {
  ami           = var.ami
  instance_type = var.instance_type
  subnet_id     = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.allow_ssh.id]

  tags = {
    Name = "my-instance"
  }
}