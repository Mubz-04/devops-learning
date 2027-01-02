variable "region" {
  description = "AWS region for the deployment."
  type        = string
  default     = "eu-west-2"
}

variable "instance_type" {
  description = "An x86-64 EC2 instance type available in this region."
  type        = string
  default     = "t3.micro"
}

variable "image_id" {
  description = "Optional Ubuntu x86-64 AMI ID. Null selects Canonical's latest Ubuntu 24.04 LTS image."
  type        = string
  default     = null

  validation {
    condition     = var.image_id == null ? true : can(regex("^ami-([0-9a-f]{8}|[0-9a-f]{17})$", var.image_id))
    error_message = "Use a valid AMI ID for this region or leave image_id as null."
  }
}

variable "http_cidr" {
  description = "IPv4 CIDR allowed to visit the demo. Use a single trusted /32 to restrict the site."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.http_cidr))
    error_message = "http_cidr must be an IPv4 CIDR."
  }
}

variable "subnet_id" {
  description = "Optional public subnet. Null uses the region's default VPC and a default subnet."
  type        = string
  default     = null
}
