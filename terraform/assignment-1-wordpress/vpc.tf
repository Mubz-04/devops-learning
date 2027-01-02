resource "aws_vpc" "VPC_wordpress" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = { Name = "VPC for wordpress" }
}

resource "aws_subnet" "public-subnet-1" {
  vpc_id                  = aws_vpc.VPC_wordpress.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.region}a"

  tags = { Name = "public-Subnet-1" }
}

resource "aws_subnet" "public-subnet-2" {
  vpc_id                  = aws_vpc.VPC_wordpress.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "${var.region}b"

  tags = { Name = "public-Subnet-2" }
}

resource "aws_internet_gateway" "IGW" {
  vpc_id = aws_vpc.VPC_wordpress.id

  tags = { Name = "IGW" }
}

resource "aws_route_table" "wordpress-public-rt" {
  vpc_id = aws_vpc.VPC_wordpress.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.IGW.id
  }

  tags = { Name = "wordpress-public-rt" }
}

resource "aws_route_table_association" "public-subnet-1" {
  subnet_id      = aws_subnet.public-subnet-1.id
  route_table_id = aws_route_table.wordpress-public-rt.id
}

resource "aws_route_table_association" "public-subnet-2" {
  subnet_id      = aws_subnet.public-subnet-2.id
  route_table_id = aws_route_table.wordpress-public-rt.id
}
