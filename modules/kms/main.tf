data "aws_caller_identity" "current" {}

# ============================================================
# EC2 / EBS KMS Key
# ============================================================
resource "aws_kms_key" "ec2" {
  description             = "${var.project}-${var.environment}-ec2-kms-key"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  deletion_window_in_days = 10

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # -------------------------------
      # Allow ROOT full control
      # -------------------------------
      {
        Sid    = "RootFullAccess"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },

      # -------------------------------
      # Allow EC2 instance profile + AutoScaling
      # -------------------------------
      {
        Sid    = "EC2AndASGAccess"
        Effect = "Allow"
        Principal = {
          AWS = [
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.project}-${var.environment}-ec2-s3-role",
            "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
          ]
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ]
        Resource = "*"
      }
    ]
  })
}

# ============================================================
# RDS KMS Key
# ============================================================
resource "aws_kms_key" "rds" {
  description             = "${var.project}-${var.environment}-rds-kms-key"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  deletion_window_in_days = 10
}

# ============================================================
# S3 KMS Key
# ============================================================
resource "aws_kms_key" "s3" {
  description             = "${var.project}-${var.environment}-s3-kms-key"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  deletion_window_in_days = 10
}

# ============================================================
# Secrets Manager Key
# ============================================================
resource "aws_kms_key" "secrets" {
  description             = "${var.project}-${var.environment}-secrets-kms-key"
  enable_key_rotation     = true
  rotation_period_in_days = 90
  deletion_window_in_days = 10
}

# ============================================================
# OUTPUTS
# ============================================================
output "ec2_kms_key_arn" {
  value = aws_kms_key.ec2.arn
}

output "rds_kms_key_arn" {
  value = aws_kms_key.rds.arn
}

output "s3_kms_key_arn" {
  value = aws_kms_key.s3.arn
}

output "secrets_kms_key_arn" {
  value = aws_kms_key.secrets.arn
}

variable "project" { type = string }
variable "environment" { type = string }
