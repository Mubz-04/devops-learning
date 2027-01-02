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

# When a subnet is specified the security group must use its VPC.
data "aws_subnet" "selected" {
  count = var.subnet_id == null ? 0 : 1
  id    = var.subnet_id
}

resource "aws_security_group" "terraform-cloud-init-nginx" {
  vpc_id = var.subnet_id == null ? null : data.aws_subnet.selected[0].vpc_id

  ingress {
    description = "HTTP to NGINX"
    protocol    = "tcp"
    from_port   = 80
    to_port     = 80
    cidr_blocks = [var.http_cidr]
  }

  egress {
    description = "Allow cloud-init to download packages"
    protocol    = "-1"
    from_port   = 0
    to_port     = 0
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "terraform-cloud-init-nginx" }
}

resource "aws_instance" "terraform-cloud-init-nginx" {
  ami                         = var.image_id != null ? var.image_id : data.aws_ami.ubuntu[0].id
  instance_type               = var.instance_type
  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.terraform-cloud-init-nginx.id]
  user_data                   = file("${path.module}/cloud-init.yaml")
  user_data_replace_on_change = true

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = { Name = "terraform-cloud-init-nginx" }
}
