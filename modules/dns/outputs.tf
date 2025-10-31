output "a_record_name" {
  value = aws_route53_record.webapp_a_record.name
}

output "a_record_ip" {
  value = aws_route53_record.webapp_a_record.records
}
