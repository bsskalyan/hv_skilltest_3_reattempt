# AWS Region
variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

# EC2 Instance Type
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

# Custom message for Nginx page
variable "custom_message" {
  description = "Custom message to display on Nginx welcome page"
  type        = string
  default     = "Welcome to the Terraform-managed Nginx Server on Ubuntu"
}
