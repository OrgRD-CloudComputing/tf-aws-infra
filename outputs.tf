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

output "webapp_security_group_id" {
  value = module.security.webapp_sg_id
}

output "alb_security_group_id" {
  value = module.security.alb_sg_id
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = module.s3.bucket_name
}

output "bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = module.s3.bucket_arn
}

output "sns_topic_arn" {
  value = module.sns.sns_topic_arn
}

