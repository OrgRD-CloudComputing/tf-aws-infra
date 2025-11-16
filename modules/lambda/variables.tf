variable "project" { type = string }
variable "environment" { type = string }
variable "sns_topic_arn" { type = string }
variable "domain" { type = string }
variable "source_email" { type = string }
variable "sendgrid_api_key" {
  type      = string
  sensitive = true
}
