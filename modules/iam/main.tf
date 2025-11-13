# ============================================================
# IAM Role and Policy for EC2 (S3 + CloudWatch + Secrets Manager)
# ============================================================

resource "aws_iam_role" "ec2_s3_role" {
  name = "${var.project}-${var.environment}-ec2-s3-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect = "Allow",
      Principal = {
        Service = "ec2.amazonaws.com"
      },
      Action = "sts:AssumeRole"
    }]
  })
}

# ============================================================
# Custom IAM Policy for EC2
# ============================================================

resource "aws_iam_policy" "s3_access_policy" {
  name        = "${var.project}-${var.environment}-ec2-policy"
  description = "Allow EC2 to access S3, CloudWatch, Secrets Manager, and KMS"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      # --- S3 Access Permissions ---
      {
        Effect = "Allow",
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ],
        Resource = [
          "${var.bucket_arn}",
          "${var.bucket_arn}/*"
        ]
      },

      # --- CloudWatch Logs ---
      {
        Effect = "Allow",
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        Resource = "*"
      },

      # --- Secrets Manager: Read DB password ---
      {
        Effect = "Allow",
        Action = [
          "secretsmanager:GetSecretValue"
        ],
        Resource = var.db_password_secret_arn
      },

      # --- KMS: decrypt and generate data keys ---
      {
        Effect = "Allow",
        Action = [
          "kms:Decrypt",
          "kms:GenerateDataKey*",
          "kms:DescribeKey"
        ],
        Resource = var.secrets_kms_key_arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# CloudWatch Agent managed policy
resource "aws_iam_role_policy_attachment" "cw_agent_managed_attach" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Instance profile
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.project}-${var.environment}-instance-profile"
  role = aws_iam_role.ec2_s3_role.name
}
