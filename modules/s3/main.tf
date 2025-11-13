# ============================================================
# S3 Module — Creates private, encrypted bucket with lifecycle
# ============================================================

# Generate unique suffix for bucket name
resource "random_uuid" "bucket_suffix" {}

# ------------------------------
# 1️⃣ Create the S3 Bucket
# ------------------------------
resource "aws_s3_bucket" "this" {
  bucket        = "${var.project}-${var.environment}-${random_uuid.bucket_suffix.result}"
  force_destroy = var.s3_force_destroy

  tags = {
    Name        = "${var.project}-${var.environment}-s3"
    Environment = var.environment
    Project     = var.project
  }
}

# ------------------------------
# 2️⃣ Block All Public Access
# ------------------------------
resource "aws_s3_bucket_public_access_block" "block_public" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [aws_s3_bucket.this]
}

# ------------------------------
# 3️⃣ Enable Default Encryption
# ------------------------------
resource "aws_s3_bucket_server_side_encryption_configuration" "default" {
  bucket = aws_s3_bucket.this.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = var.kms_key_arn
    }
  }

  depends_on = [aws_s3_bucket_public_access_block.block_public]
}

# ------------------------------
# 4️⃣ Add Lifecycle Policy
# ------------------------------
resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.this.id

  rule {
    id     = "TransitionToIA"
    status = "Enabled"

    filter {
      prefix = "" # Apply to all objects
    }

    transition {
      days          = var.s3_lifecycle_days
      storage_class = "STANDARD_IA"
    }
  }

  depends_on = [aws_s3_bucket_server_side_encryption_configuration.default]
}

