# ============================================================
# SECURITY GROUPS MODULE — ALB + WEBAPP
# ============================================================

resource "aws_security_group" "alb_sg" {
  name        = "${var.project}-${var.environment}-alb-sg"
  description = "Allow HTTP/HTTPS traffic from internet to ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "Allow HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-alb-sg"
    Environment = var.environment
  }
}

# ============================================================
# WEBAPP SG — only ALB + limited SSH
# ============================================================

resource "aws_security_group" "webapp_sg" {
  name        = "${var.project}-${var.environment}-webapp-sg"
  description = "Allow inbound from ALB and restricted SSH"
  vpc_id      = var.vpc_id

  # Allow app traffic only from ALB
  ingress {
    description     = "App traffic from ALB SG"
    from_port       = var.app_port
    to_port         = var.app_port
    protocol        = "tcp"
    security_groups = [aws_security_group.alb_sg.id]
  }

  # Allow SSH only from your IP
  ingress {
    description = "SSH access (developer)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-webapp-sg"
    Environment = var.environment
  }
}
