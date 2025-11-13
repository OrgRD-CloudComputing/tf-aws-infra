variable "project" {
  type        = string
  description = "Project name prefix"
}

variable "environment" {
  type        = string
  description = "Environment name (dev/demo)"
}

variable "bucket_arn" {
  type        = string
  description = "ARN of the S3 bucket to grant permissions for"
}
variable "sns_topic_arn" {
  description = "ARN of the SNS topic used for publishing user signup events"
  type        = string
}
variable "db_password_secret_arn" {
  description = "Secrets Manager ARN storing the DB password"
  type        = string
}

variable "secrets_kms_key_arn" {
  description = "KMS key ARN used to encrypt the DB password secret"
  type        = string
}


