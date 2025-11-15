locals {
  use_key_statement = length(var.allowed_roles) > 0 ? [
    {
      Sid    = "AllowUseOfTheKey"
      Effect = "Allow"
      Principal = {
        AWS = var.allowed_roles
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
  ] : []
}

resource "aws_kms_key" "this" {
  description             = var.key_description
  enable_key_rotation     = true
  rotation_period_in_days = var.rotation_period_in_days
  deletion_window_in_days = 10

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = concat(
      [
        # Root user full access
        {
          Sid    = "EnableRootPermissions"
          Effect = "Allow"
          Principal = {
            AWS = "arn:aws:iam::${var.account_id}:root"
          }
          Action   = "kms:*"
          Resource = "*"
        }
      ],
      # Add this only when allowed_roles is NOT empty
      local.use_key_statement
    )
  })
}

resource "aws_kms_alias" "alias" {
  name          = "alias/${var.key_alias}"
  target_key_id = aws_kms_key.this.key_id
}
