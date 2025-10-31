variable "subdomain" {
  description = "Environment subdomain (dev or demo)"
  type        = string
}

variable "root_domain" {
  description = "Root domain (e.g., rutujadh.me)"
  type        = string
}

variable "ec2_public_ip" {
  description = "Public IP address of the EC2 instance"
  type        = string
}
