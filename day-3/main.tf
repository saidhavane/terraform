resource "aws_vpc" "my_vpc"  {
  cidr_block = var.vpc_cidr
  tags = {
    Name = "my_vpc"
  }    
}

resource "aws_subnet" "public_subnet" {
  vpc_id = aws_vpc.my_vpc.id
  cidr_block = "10.0.0.0/24"
  availability_zone = "ap-south-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "public_subnet"
  }
}

resource "aws_subnet" "private_subnet {
  vpc_id = aws_vpc.my_vpc.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "ap-south-1b"
  tags = {
    Name = "private_subnet"
  }
}

resource "aws_internet_gateway" "IGW" {
    vpc_id = aws_vpc.my_vpc.id
    tags = {
      Name = "IGW"
    }
}

resource "aws_eip" "nat_eip"{
  domain = "vpc"
  tags = {
    Name = "nat-eip"
  }
}

resource "aws_nat_gateway" "nat_gateway"{
  subnet_id = aws_subnet.public_subnet.id
  allocation_id = aws_eip.nat_eip.id
  tags = {
    Name = "nat-gateway"
  }
}

resource "aws_route_table" "public_rt"{
  vpc_id = aws_vpc.my_vpc.id
  route {
    gateway_id = aws_internet_gateway.IGW.id
    cidr_block = 0.0.0.0/0
  }
}

resource "aws_route_table_association" "public_rt_assoc" {
  subnet_id = aws_subnet.public_subnet.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table" "private_rt"{
  vpc_id = aws_vpc.my_vpc.id
  route {
    gateway_id = aws_nat_gateway.nat_gateway.id
    cidr_block = 0.0.0.0/0
  }
}

resource "aws_route_table_association" "private_rt_assoc" {
  subnet_id = aws_subnet.private_subnet.id
  route_table_id = aws_route_table.private_rt.id
}

resource "aws_security_group" "my_sg" {
  Name = "my-sg-for-vpc"
  description = "security-grp-for-vpc"
  vpc_id = aws_vpc.my_vpc.id

  ingress {
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 80
    to_port = 80
    protocol = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "my-sg"
  }
}

resource "aws_instance" "public_instance"{
  ami = "ami-0b1ed96948adabcd9"
  instance_type = "t3.micro"
  key_name = var.key
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  subnet_id =aws_subnet.public_subnet.id
  associate_public_ip_address = true
  user_data = file(/root/terraform/day-3/user-data.sh)
  tags = {
    Name = "public_instance"
  }
}

resource "aws_instance" "private_instance"{
  ami = "ami-0b1ed96948adabcd9"
  instance_type = "t3.micro"
  key_name = var.key
  vpc_security_group_ids = [aws_security_group.my_sg.id]
  subnet_id =aws_subnet.private_subnet.id
  user_data = file(/root/terraform/day-3/user-data.sh)
  tags = {
    Name = "private_instance"
  }
}