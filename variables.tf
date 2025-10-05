variable "aws_region" {
  description = "AWS region where resources will be created"
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile name"
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "project" {
  description = "Name prefix for all resources"
  default     = "csye6225"
}
