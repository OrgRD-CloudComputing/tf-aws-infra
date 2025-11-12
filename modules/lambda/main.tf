resource "aws_lambda_function" "email_sender" {
  function_name = "email-sender-lambda-${var.environment}"
  role          = aws_iam_role.lambda_exec.arn
  runtime       = "nodejs20.x"
  handler       = "src/handler.handler"

  # Use a tiny local placeholder ZIP — real code is updated via GitHub Actions
  filename         = "${path.module}/empty-lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/empty-lambda.zip")


  timeout = 10
  environment {
    variables = {
      DOMAIN       = var.domain
      SOURCE_EMAIL = var.source_email
    }
  }

  tags = {
    Environment = var.environment
    Project     = var.project
  }
}

# --- IAM role for Lambda execution ---
resource "aws_iam_role" "lambda_exec" {
  name = "${var.project}-${var.environment}-lambda-exec"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

# Attach base + SES policies
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy_attachment" "lambda_ses" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSESFullAccess"
}

# SNS subscription & invoke permission
resource "aws_sns_topic_subscription" "sns_to_lambda" {
  topic_arn = var.sns_topic_arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.email_sender.arn
}

resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.email_sender.function_name
  principal     = "sns.amazonaws.com"
  source_arn    = var.sns_topic_arn
}
