# Configure the AWS Provider
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# Data source to fetch the default VPC
data "aws_vpc" "default" {
  default = true
}

# Data source to get Ubuntu 20.04 LTS AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-focal-20.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Security Group for EC2 instance
resource "aws_security_group" "nginx_sg" {
  name        = "terraform-nginx-sg"
  description = "Security group for Nginx Terraform instance"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name        = "terraform-nginx-sg"
    Environment = "test"
    ManagedBy   = "Terraform"
  }
}

# Inbound rule for HTTP (port 80)
resource "aws_vpc_security_group_ingress_rule" "allow_http" {
  security_group_id = aws_security_group.nginx_sg.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
  cidr_ipv4   = "0.0.0.0/0"

  tags = {
    Name = "allow-http"
  }
}

# Inbound rule for SSH (port 22)
resource "aws_vpc_security_group_ingress_rule" "allow_ssh" {
  security_group_id = aws_security_group.nginx_sg.id

  from_port   = 22
  to_port     = 22
  ip_protocol = "tcp"
  cidr_ipv4   = "0.0.0.0/0"

  tags = {
    Name = "allow-ssh"
  }
}

# Outbound rule to allow all traffic (default)
resource "aws_vpc_security_group_egress_rule" "allow_all" {
  security_group_id = aws_security_group.nginx_sg.id

  from_port   = -1
  to_port     = -1
  ip_protocol = "-1"
  cidr_ipv4   = "0.0.0.0/0"

  tags = {
    Name = "allow-all-outbound"
  }
}

# EC2 Instance - Ubuntu 20.04 LTS with Nginx
resource "aws_instance" "nginx" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.nginx_sg.id]
  associate_public_ip_address = true

  # User data script to install Nginx and configure custom page
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    custom_message = var.custom_message
  }))

  tags = {
    Name        = "terraform-nginx-server"
    Environment = "test"
    ManagedBy   = "Terraform"
  }

  # Ensure instance is created before we reference its public IP
  depends_on = [
    aws_vpc_security_group_ingress_rule.allow_http,
    aws_vpc_security_group_ingress_rule.allow_ssh
  ]
}

