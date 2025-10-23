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
