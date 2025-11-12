# ============================================================
# IAM Role and Policy for EC2 (S3 + CloudWatch Access)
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
# Custom IAM Policy: Allow EC2 to interact with S3 + CloudWatch
# ============================================================

resource "aws_iam_policy" "s3_access_policy" {
  name        = "${var.project}-${var.environment}-s3-policy"
  description = "Allow EC2 instance to interact with S3 and CloudWatch"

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
      # --- CloudWatch Logs and Metrics Permissions (Basic) ---
      {
        Effect = "Allow",
        Action = [
          "cloudwatch:PutMetricData",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams"
        ],
        Resource = "*"
      }
    ]
  })

  tags = {
    Name        = "${var.project}-${var.environment}-s3-policy"
    Environment = var.environment
  }
}

# ============================================================
# Attach Custom S3 + CloudWatch Policy to Role
# ============================================================

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = aws_iam_policy.s3_access_policy.arn
}

# ============================================================
# 🔧 CHANGE HERE:
# Attach AWS Managed CloudWatch Agent Policy
# ============================================================
# This ensures the EC2 instance has full permissions to run
# amazon-cloudwatch-agent and publish metrics/logs to CloudWatch.
# ============================================================

resource "aws_iam_role_policy_attachment" "cw_agent_managed_attach" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# ============================================================
# Create Instance Profile (used by EC2)
# ============================================================

resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "${var.project}-${var.environment}-instance-profile"
  role = aws_iam_role.ec2_s3_role.name
}

data "aws_iam_policy_document" "sns_publish" {
  statement {
    actions   = ["sns:Publish"]
    resources = [var.sns_topic_arn]
  }
}

resource "aws_iam_policy" "sns_publish_policy" {
  name   = "ec2-sns-publish"
  policy = data.aws_iam_policy_document.sns_publish.json
}

resource "aws_iam_role_policy_attachment" "ec2_sns_publish_attach" {
  role       = aws_iam_role.ec2_s3_role.name
  policy_arn = aws_iam_policy.sns_publish_policy.arn
}

resource "aws_iam_role" "lambda_exec" {
  name = "lambda-email-exec"
  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Effect    = "Allow",
      Principal = { Service = "lambda.amazonaws.com" },
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
