# ============================================================
# RDS Module — PostgreSQL setup for csye6225
# Region-independent and dynamic engine version
# ============================================================

# ------------------------------
# 1️⃣ Data Source: Fetch supported Postgres engine version
# ------------------------------
data "aws_rds_engine_version" "postgres" {
  engine = "postgres"
  # Optionally restrict to a major version if you want (e.g., "16")
  # preferred_major_engine_version = "16"
}

# ------------------------------
# 2️⃣ Create Subnet Group
# ------------------------------
resource "aws_db_subnet_group" "this" {
  name       = "${var.project}-${var.environment}-db-subnet-group"
  subnet_ids = var.private_subnet_ids

  tags = {
    Name        = "${var.project}-${var.environment}-db-subnet-group"
    Environment = var.environment
  }
}

# ------------------------------
# 3️⃣ Create Parameter Group
# ------------------------------
# Use the parameter family dynamically from the fetched version
resource "aws_db_parameter_group" "this" {
  name   = "${var.project}-${var.environment}-db-param-group"
  family = data.aws_rds_engine_version.postgres.parameter_group_family

  tags = {
    Name        = "${var.project}-${var.environment}-db-param-group"
    Environment = var.environment
  }
}

# ------------------------------
# 4️⃣ Create DB Security Group
# ------------------------------
resource "aws_security_group" "db_sg" {
  name        = "${var.project}-${var.environment}-db-sg"
  description = "Allow PostgreSQL traffic only from the application security group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "Allow Postgres traffic from app SG"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [var.app_sg_id]
  }

  egress {
    from_port        = 0
    to_port          = 0
    protocol         = "-1"
    cidr_blocks      = ["0.0.0.0/0"]
    ipv6_cidr_blocks = ["::/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-db-sg"
    Environment = var.environment
  }
}

# ------------------------------
# 5️⃣ Create RDS Instance
# ------------------------------
resource "aws_db_instance" "this" {
  identifier             = "${var.project}-${var.environment}-db"
  allocated_storage      = 20
  storage_type           = "gp2"
  engine                 = "postgres"
  engine_version         = data.aws_rds_engine_version.postgres.version
  instance_class         = var.db_instance_class
  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  parameter_group_name   = aws_db_parameter_group.this.name
  publicly_accessible    = false
  multi_az               = false
  skip_final_snapshot    = true
  port                   = 5432

  db_name                       = var.db_name
  username                      = var.db_username
  manage_master_user_password   = true
  master_user_secret_kms_key_id = var.kms_rds_key_arn

  storage_encrypted = true
  kms_key_id        = var.kms_rds_key_arn


  tags = {
    Name        = "${var.project}-${var.environment}-db"
    Environment = var.environment
  }
}

variable "kms_rds_key_arn" {
  description = "KMS key ARN for RDS encryption"
  type        = string
}
