data "aws_route53_zone" "env_zone" {
  name         = "${var.subdomain}.${var.root_domain}"
  private_zone = false
}

resource "aws_route53_record" "webapp_a_record" {
  zone_id = data.aws_route53_zone.env_zone.zone_id
  name    = "${var.subdomain}.${var.root_domain}"
  type    = "A"
  ttl     = 300
  records = [var.ec2_public_ip]
}