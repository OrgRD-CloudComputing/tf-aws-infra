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
variable "db_password" {}
variable "db_name" {}
variable "app_port" {}
variable "s3_bucket_name" {}
variable "webapp_sg_id" {}
variable "user_data_path" {}
variable "target_group_arn" { default = null }

