data "aws_route53_zone" "env_zone" {
  name         = "${var.subdomain}.${var.root_domain}."
  private_zone = false
}

resource "aws_route53_record" "webapp_alias" {
  zone_id = data.aws_route53_zone.env_zone.zone_id
  name    = "${var.subdomain}.${var.root_domain}"
  type    = "A"

  alias {
    name                   = var.alb_dns_name
    zone_id                = var.alb_zone_id
    evaluate_target_health = true
  }
}
