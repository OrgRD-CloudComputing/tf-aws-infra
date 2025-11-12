output "lambda_function_name" {
  value = aws_lambda_function.email_sender.function_name
}
output "lambda_arn" {
  value = aws_lambda_function.email_sender.arn
}
