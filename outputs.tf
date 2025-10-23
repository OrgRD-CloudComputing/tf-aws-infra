# ============================================================
# Networking Outputs
# ============================================================

# VPC ID
output "vpc_id" {
  description = "The ID of the VPC"
  value       = aws_vpc.main.id
}

# Public Subnets
output "public_subnets" {
  description = "The IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

# Private Subnets
output "private_subnets" {
  description = "The IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

# Internet Gateway
output "internet_gateway_id" {
  description = "The ID of the Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

# ============================================================
# Application Security Group Outputs 
# ============================================================

output "app_security_group_id" {
  description = "The ID of the application security group"
  value       = aws_security_group.app_sg.id
}

# ============================================================
# EC2 Instance Outputs 
# ============================================================

output "app_instance_id" {
  description = "The ID of the application EC2 instance"
  value       = aws_instance.app.id
}

output "app_instance_public_ip" {
  description = "The public IP address of the application EC2 instance"
  value       = aws_instance.app.public_ip
}

output "app_instance_public_dns" {
  description = "The public DNS of the application EC2 instance"
  value       = aws_instance.app.public_dns
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.s3.bucket_name
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.s3.bucket_arn
}
