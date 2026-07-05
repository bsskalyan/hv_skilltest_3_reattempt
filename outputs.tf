# Output the public IP address of the instance
output "instance_public_ip" {
  description = "The public IP address of the Nginx EC2 instance"
  value       = aws_instance.nginx.public_ip
}

# Output the instance ID
output "instance_id" {
  description = "The ID of the EC2 instance"
  value       = aws_instance.nginx.id
}

# Output the security group ID
output "security_group_id" {
  description = "The ID of the security group"
  value       = aws_security_group.nginx_sg.id
}

# Output the Nginx URL
output "nginx_url" {
  description = "URL to access the Nginx server"
  value       = "http://${aws_instance.nginx.public_ip}"
}

# Output the AMI ID used
output "ami_id" {
  description = "The AMI ID used for the instance"
  value       = data.aws_ami.ubuntu.id
}
