mock_provider "aws" {}

run "nginx_server" {
  command = plan

  variables {
    image_id  = "ami-0123456789abcdef0"
    http_cidr = "192.0.2.1/32"
  }

  assert {
    condition = (
      aws_instance.terraform-cloud-init-nginx.ami == var.image_id &&
      aws_instance.terraform-cloud-init-nginx.instance_type == var.instance_type &&
      aws_instance.terraform-cloud-init-nginx.associate_public_ip_address
    )
    error_message = "Check the EC2 inputs and the public IPv4 setting."
  }

  assert {
    condition = (
      length(aws_security_group.terraform-cloud-init-nginx.ingress) == 1 &&
      alltrue([for rule in aws_security_group.terraform-cloud-init-nginx.ingress :
        rule.protocol == "tcp" && rule.from_port == 80 && rule.to_port == 80 &&
        contains(rule.cidr_blocks, var.http_cidr)
      ])
    )
    error_message = "Only the chosen HTTP source should be allowed."
  }
}
