# ============================================================
# Variables for Terraform Infrastructure
# ============================================================

# AWS region
variable "aws_region" {
  description = "AWS region where resources will be created"
  type        = string
  default     = "us-east-1"
}

# AWS CLI profile
variable "aws_profile" {
  description = "AWS CLI profile name"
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
# Application & EC2 variables (NEW)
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
