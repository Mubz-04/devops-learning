output "instance_id" {
  description = "EC2 instance ID."
  value       = aws_instance.terraform-cloud-init-nginx.id
}

output "instance_ip" {
  description = "Public IPv4 address of the EC2 instance."
  value       = aws_instance.terraform-cloud-init-nginx.public_ip
}

output "website_url" {
  description = "Open this address after cloud-init finishes."
  value       = "http://${aws_instance.terraform-cloud-init-nginx.public_ip}/"
}

output "image_id" {
  description = "AMI used for this deployment. Reuse it as image_id to pin the image."
  value       = aws_instance.terraform-cloud-init-nginx.ami
}
