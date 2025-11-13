variable "project" {}
variable "environment" {}
variable "vpc_id" {}
variable "public_subnet_ids" { type = list(string) }
variable "alb_sg_id" {}
variable "app_port" { description = "App/container port (e.g., 8080)" }
variable "health_check_path" { default = "/healthz" }
variable "certificate_arn" {
  type        = string
  description = "SSL certificate ARN for HTTPS listener"
  default     = ""
}

