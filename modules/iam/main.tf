# ============================================================
# IAM Role and Policy for EC2 S3 Access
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

  tags = {
    Name        = "${var.project}-${var.environment}-ec2-s3-role"
    Environment = var.environment
  }
}

# ============================================================
# IAM Policy allowing S3 access (Least Privilege)
# ============================================================

resource "aws_iam_policy" "s3_access_policy" {
  name        = "${var.project}-${var.environment}-s3-policy"
  description = "Allow EC2 instance to interact with S3 for uploads/deletes"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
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
      }
    ]
  })

  tags = {
    Name        = "${var.project}-${var.environment}-s3-policy"
    Environment = var.environment
  }
}

# ============================================================
# Attach Policy to Role
# ============================================================

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# ============================================================
# Create Instance Profile (so EC2 can use this Role)
# ============================================================

resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.project}-${var.environment}-instance-profile"
  role = aws_iam_role.ec2_s3_role.name
}
