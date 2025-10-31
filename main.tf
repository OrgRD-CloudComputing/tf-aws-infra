# ============================================================
# 0. Data Sources
# ============================================================
data "aws_availability_zones" "available" {}

# ============================================================
# 1. S3 Module (Private Encrypted Bucket for Image Storage)
# ============================================================
module "s3" {
  source            = "./modules/s3"
  environment       = var.environment
  project           = var.project
  s3_force_destroy  = var.s3_force_destroy
  s3_lifecycle_days = var.s3_lifecycle_days
}

# ============================================================
# 2. VPC
# ============================================================
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name        = "${var.project}-${var.environment}-vpc"
    Environment = var.environment
  }
}

# ============================================================
# 3. Public Subnets (3)
# ============================================================
resource "aws_subnet" "public" {
  count                   = length(data.aws_availability_zones.available.names)
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 4, count.index)
  availability_zone       = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project}-${var.environment}-public-${count.index + 1}"
    Environment = var.environment
  }
}
# ============================================================
# 4. Private Subnets (3)
# ============================================================
resource "aws_subnet" "private" {
  count  = length(data.aws_availability_zones.available.names)
  vpc_id = aws_vpc.main.id

  # Offset private subnets so they start after all public subnets
  cidr_block = cidrsubnet(
    var.vpc_cidr,
    4,
    count.index + length(data.aws_availability_zones.available.names)
  )

  availability_zone = data.aws_availability_zones.available.names[count.index]

  tags = {
    Name        = "${var.project}-${var.environment}-private-${count.index + 1}"
    Environment = var.environment
  }
}

# ============================================================
# 5. Internet Gateway
# ============================================================
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project}-${var.environment}-igw"
    Environment = var.environment
  }
}

# ============================================================
# 6. Public Route Table + Route + Associations
# ============================================================
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project}-${var.environment}-public-rt"
    Environment = var.environment
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public_assoc" {
  count          = length(data.aws_availability_zones.available.names)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

# ============================================================
# 7. Private Route Table + Associations
# ============================================================
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name        = "${var.project}-${var.environment}-private-rt"
    Environment = var.environment
  }
}

resource "aws_route_table_association" "private_assoc" {
  count          = length(data.aws_availability_zones.available.names)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

# ============================================================
# 8. Application Security Group
# ============================================================
resource "aws_security_group" "app_sg" {
  name        = "${var.project}-${var.environment}-app-sg"
  description = "Security group for the web application"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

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

  ingress {
    description = "Allow App Port"
    from_port   = var.app_port
    to_port     = var.app_port
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-app-sg"
    Environment = var.environment
  }
}

# ============================================================
# 9. RDS Module (PostgreSQL)
# ============================================================
module "rds" {
  source             = "./modules/rds"
  vpc_id             = aws_vpc.main.id
  private_subnet_ids = aws_subnet.private[*].id
  app_sg_id          = aws_security_group.app_sg.id
  project            = var.project
  environment        = var.environment
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
  db_instance_class  = "db.t3.micro"
}

# ============================================================
# IAM Role + Instance Profile Module
# ============================================================

module "iam" {
  source      = "./modules/iam"
  project     = var.project
  environment = var.environment
  bucket_arn  = module.s3.bucket_arn
}


# ============================================================
# 10. EC2 Instance (App Server with Auto Config)
# ============================================================
resource "aws_instance" "app" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.public[0].id
  vpc_security_group_ids      = [aws_security_group.app_sg.id]
  associate_public_ip_address = true

  iam_instance_profile = module.iam.instance_profile_name

  # Auto-configure DB & start app
  user_data = templatefile("${path.module}/ec2-user-data.sh.tpl", {
    db_host        = module.rds.rds_endpoint
    db_port        = module.rds.rds_port
    db_user        = var.db_username
    db_password    = var.db_password
    db_name        = var.db_name
    app_port       = var.app_port
    s3_bucket_name = module.s3.bucket_name
  })

  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  tags = {
    Name        = "${var.project}-${var.environment}-app-instance"
    Environment = var.environment
  }
}
# ============================================================
# 11. DNS
# ============================================================
module "dns" {
  source        = "./modules/dns"
  subdomain     = var.environment
  root_domain   = var.root_domain
  ec2_public_ip = aws_instance.app.public_ip
}


