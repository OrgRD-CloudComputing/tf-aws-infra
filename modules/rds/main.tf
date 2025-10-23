# ============================================================
# RDS Module — PostgreSQL setup for csye6225
# ============================================================

# ------------------------------
# 1️⃣ Create Subnet Group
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
# 2️⃣ Create Parameter Group
# ------------------------------
resource "aws_db_parameter_group" "this" {
  name   = "${var.project}-${var.environment}-db-param-group"
  family = "postgres16" # match your PostgreSQL version

  tags = {
    Name        = "${var.project}-${var.environment}-db-param-group"
    Environment = var.environment
  }
}

# ------------------------------
# 3️⃣ Create DB Security Group
# ------------------------------
resource "aws_security_group" "db_sg" {
  name        = "${var.project}-${var.environment}-db-sg"
  description = "Allow PostgreSQL from app security group only"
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
# 4️⃣ Create RDS Instance
# ------------------------------
resource "aws_db_instance" "this" {
  identifier              = "${var.project}-${var.environment}-db"
  allocated_storage        = 20
  engine                   = "postgres"
  engine_version           = "16.4"
  instance_class           = var.db_instance_class
  db_subnet_group_name     = aws_db_subnet_group.this.name
  vpc_security_group_ids   = [aws_security_group.db_sg.id]
  parameter_group_name     = aws_db_parameter_group.this.name
  multi_az                 = false
  storage_type             = "gp2"
  publicly_accessible      = false
  skip_final_snapshot      = true

  db_name                  = var.db_name
  username                 = var.db_username
  password                 = var.db_password
  port                     = 5432

  tags = {
    Name        = "${var.project}-${var.environment}-db"
    Environment = var.environment
  }
}
