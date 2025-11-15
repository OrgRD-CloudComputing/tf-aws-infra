output "lambda_function_name" {
  value = aws_lambda_function.email_sender.function_name
}
output "lambda_arn" {
  value = aws_lambda_function.email_sender.arn
}
output "lambda_role_arn" {
  value = aws_iam_role.lambda_exec.arn
}

