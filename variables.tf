# ============================================================
# Variables for Terraform Infrastructure
# ============================================================

# AWS region
variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
}

# AWS CLI profile
variable "aws_profile" {
  description = "AWS CLI profile name"
  type        = string
}

# Environment name (dev or demo)
variable "environment" {
  description = "Deployment environment (dev or demo)"
  type        = string
}

# VPC CIDR block
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

# Project name prefix (used in tagging)
variable "project" {
  description = "Name prefix for all resources"
  type        = string
  default     = "csye6225"
}

# ============================================================
# Application & EC2 variables
# ============================================================

# Port where the web application listens
variable "app_port" {
  description = "Port where the application listens"
  type        = number
  default     = 8080
}

# EC2 instance type for the application
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

# Custom AMI ID (copied/shared into Demo account)
variable "ami_id" {
  description = "Custom AMI ID built using Packer"
  type        = string
}

# Optional instance name for tagging
variable "instance_name" {
  description = "Tag name for the EC2 instance"
  type        = string
  default     = "csye6225-app-instance"
}

# ============================================================
# Database variables (for RDS)
# ============================================================

variable "db_engine" {
  description = "Database engine (postgres, mysql, mariadb)"
  type        = string
  default     = "postgres"
}

variable "db_instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.t2.micro"
}

variable "db_name" {
  description = "Database name"
  type        = string
  default     = "csye6225"
}

variable "db_username" {
  description = "Database master username"
  type        = string
  default     = "csye6225"
}

variable "db_password" {
  description = "Database master password"
  type        = string
  sensitive   = true
}

# ============================================================
# S3 bucket variables
# ============================================================

variable "s3_lifecycle_days" {
  description = "Days after which to transition S3 objects to STANDARD_IA"
  type        = number
  default     = 30
}

variable "s3_force_destroy" {
  description = "Allow bucket deletion even if non-empty"
  type        = bool
  default     = true
}

variable "root_domain" {
  description = "Root domain name (e.g., rutujad.me)"
  type        = string
}
variable "sub_domain" {
  description = "sub domain name (e.g., demo.rutujad.me)"
  type        = string
}

variable "ssh_cidr" {
  description = "Your public IP address for SSH (e.g., 98.92.xx.xx/32)"
}

variable "key_name" {
  description = "Key pair name to use for EC2/ASG instances"
  type        = string
}
variable "source_email" {
  description = "Verified SES sender email address"
  type        = string
}
variable "demo_certificate_arn" {
  description = "Imported Namecheap SSL certificate ARN for demo"
  type        = string
  default     = ""
}
variable "sendgrid_api_key" {
  type      = string
  sensitive = true
}
