resource "aws_sns_topic" "user_signup" {
  name = "user-signup-topic"
}

output "sns_topic_arn" {
  value = aws_sns_topic.user_signup.arn
}
