output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.this.endpoint
}

output "rds_port" {
  description = "RDS port"
  value       = aws_db_instance.this.port
}

output "rds_name" {
  description = "Database name"
  value       = aws_db_instance.this.db_name
}

output "rds_sg_id" {
  description = "RDS security group ID"
  value       = aws_security_group.db_sg.id
}
