variable "project" {}
variable "environment" {}
variable "ami_id" {}
variable "instance_type" {}
variable "key_name" {}
variable "instance_profile_name" {}
variable "public_subnet_ids" { type = list(string) }

variable "db_host" {}
variable "db_port" {}
variable "db_user" {}
variable "db_name" {}
variable "app_port" {}
variable "s3_bucket_name" {}
variable "webapp_sg_id" {}
variable "user_data_path" {}
variable "target_group_arn" { default = null }
variable "sns_topic_arn" {
  type        = string
  description = "ARN of the SNS topic for user verification"
}

variable "aws_region" {
  type        = string
  description = "AWS region for Lambda/SNS operations"
}
variable "db_password_secret_arn" {
  description = "Secrets Manager ARN for DB password"
  type        = string
}

variable "ec2_kms_key_arn" {
  description = "KMS key for EC2 root EBS volume encryption"
  type        = string
}


