variable "vpc_id" {
  description = "VPC ID where RDS will be created"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnets for RDS subnet group"
  type        = list(string)
}

variable "app_sg_id" {
  description = "Application Security Group ID (to allow access to DB)"
  type        = string
}

variable "project" {
  description = "Project prefix"
  type        = string
}

variable "environment" {
  description = "Environment name (dev/demo)"
  type        = string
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

variable "db_instance_class" {
  description = "RDS instance type"
  type        = string
  default     = "db.t2.micro"
}
