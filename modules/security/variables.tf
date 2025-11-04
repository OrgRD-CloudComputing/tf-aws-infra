variable "project" {}
variable "environment" {}
variable "vpc_id" {}

variable "app_port" {
  description = "Port number of the web application"
  default     = 8080
}

variable "ssh_cidr" {
  description = "Your public IP range for SSH access"
  default     = "0.0.0.0/0" # Replace later with your /32 IP
}
