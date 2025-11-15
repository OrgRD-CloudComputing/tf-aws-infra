variable "environment" {
  description = "Environment name (dev/demo)"
  type        = string
}

variable "project" {
  description = "Project prefix for naming"
  type        = string
}

variable "s3_force_destroy" {
  description = "Allow deleting bucket even if it has objects"
  type        = bool
  default     = true
}

variable "s3_lifecycle_days" {
  description = "Days after which to transition to STANDARD_IA"
  type        = number
  default     = 30
}
variable "kms_key_arn" {
  description = "KMS key ARN used for S3 default encryption"
  type        = string
}
