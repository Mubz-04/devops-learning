terraform {
  required_version = ">= 1.7.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.92"
    }
  }
}

provider "aws" {
  region = var.region
}

# Canonical publishes official Ubuntu images under this account on AWS.
# Supplying image_id pins the AMI and skips the lookup.
data "aws_ami" "ubuntu" {
  count       = var.image_id == null ? 1 : 0
  most_recent = true
  owners      = ["099720109477"]

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

resource "aws_security_group" "wordpress-web-sg" {
  vpc_id = aws_vpc.VPC_wordpress.id

  ingress {
    description = "HTTP to the public WordPress demo"
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = [var.http_cidr]
  }

  egress {
    description = "Allow cloud-init to download dependencies"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "wordpress-web-sg" }
}

resource "aws_instance" "assignment-1-wordpress" {
  ami                         = var.image_id != null ? var.image_id : data.aws_ami.ubuntu[0].id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public-subnet-1.id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.wordpress-web-sg.id]
  iam_instance_profile        = var.ssm_instance_profile
  user_data                   = file("${path.module}/cloud-init.yaml")
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 12
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "assignment-1-wordpress" }

  # The first boot must be able to reach Ubuntu and WordPress immediately.
  depends_on = [aws_route_table_association.public-subnet-1]
}
