# ============================================================
# Outputs for IAM Module
# ============================================================

# ✅ Output the EC2 Instance Profile name (used by EC2 resource)
output "instance_profile_name" {
  description = "IAM instance profile name for EC2"
  value       = aws_iam_instance_profile.ec2_instance_profile.name
}

# ✅ Optional: Output IAM Role ARN (for verification/debugging)
output "ec2_role_arn" {
  description = "ARN of the IAM Role attached to EC2"
  value       = aws_iam_role.ec2_s3_role.arn
}
