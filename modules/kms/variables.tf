variable "key_alias" {
  description = "Alias for the KMS key"
  type        = string
}

variable "key_description" {
  description = "Description for the KMS key"
  type        = string
}

variable "rotation_period_in_days" {
  description = "Rotation period in days (default 90)"
  type        = number
  default     = 90
}

variable "account_id" {
  description = "AWS Account ID"
  type        = string
}

variable "allowed_roles" {
  description = "List of IAM role ARNs allowed to use the key (can be empty)"
  type        = list(string)
  default     = []
}
variable "aws_region" {}
