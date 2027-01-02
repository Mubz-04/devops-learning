# Terraform's mock provider runs this plan without an AWS account.
mock_provider "aws" {}

run "wordpress_network" {
  command = plan

  variables {
    image_id = "ami-0123456789abcdef0"
  }

  assert {
    condition = (
      aws_vpc.VPC_wordpress.cidr_block == "10.0.0.0/16" &&
      aws_subnet.public-subnet-1.availability_zone == "eu-west-2a" &&
      aws_subnet.public-subnet-2.availability_zone == "eu-west-2b" &&
      aws_subnet.public-subnet-1.cidr_block != aws_subnet.public-subnet-2.cidr_block
    )
    error_message = "Use two distinct public subnets in the London VPC."
  }

  assert {
    condition = (
      aws_instance.assignment-1-wordpress.associate_public_ip_address &&
      aws_instance.assignment-1-wordpress.ami == var.image_id &&
      aws_instance.assignment-1-wordpress.user_data_replace_on_change
    )
    error_message = "Check the EC2 image, public address and first-boot settings."
  }

  assert {
    condition = (
      length(aws_security_group.wordpress-web-sg.ingress) == 1 &&
      alltrue([for rule in aws_security_group.wordpress-web-sg.ingress :
        rule.protocol == "tcp" && rule.from_port == 80 && rule.to_port == 80
      ])
    )
    error_message = "Only HTTP should be open to the public."
  }
}
