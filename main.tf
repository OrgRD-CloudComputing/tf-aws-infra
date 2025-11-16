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
  kms_key_arn       = module.kms_s3.kms_key_arn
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
# 8. New Security Group
# ============================================================
module "security" {
  source      = "./modules/security"
  project     = var.project
  environment = var.environment
  vpc_id      = aws_vpc.main.id
  app_port    = var.app_port
  ssh_cidr    = var.ssh_cidr
}

# ============================================================
# 9. RDS Module (PostgreSQL)
# ============================================================
module "rds" {
  source             = "./modules/rds"
  vpc_id             = aws_vpc.main.id
  private_subnet_ids = aws_subnet.private[*].id
  app_sg_id          = module.security.webapp_sg_id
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
  source        = "./modules/iam"
  project       = var.project
  environment   = var.environment
  bucket_arn    = module.s3.bucket_arn
  sns_topic_arn = module.sns.sns_topic_arn
}

# ============================================================
# ALB Module
# ============================================================
module "alb" {
  source            = "./modules/alb"
  project           = var.project
  environment       = var.environment
  vpc_id            = aws_vpc.main.id
  public_subnet_ids = aws_subnet.public[*].id
  alb_sg_id         = module.security.alb_sg_id
  app_port          = var.app_port
  health_check_path = "/healthz"

  # Pass certificate only for demo
  certificate_arn = var.environment == "demo" ? var.demo_certificate_arn : ""
}


# ============================================================
# AUTO SCALING GROUP MODULE
# ============================================================
module "asg" {
  source                = "./modules/asg"
  project               = var.project
  environment           = var.environment
  ami_id                = var.ami_id
  instance_type         = var.instance_type
  key_name              = var.key_name
  instance_profile_name = module.iam.instance_profile_name
  public_subnet_ids     = aws_subnet.public[*].id

  db_host        = module.rds.rds_endpoint
  db_port        = module.rds.rds_port
  db_user        = var.db_username
  db_password    = var.db_password
  db_name        = var.db_name
  app_port       = var.app_port
  s3_bucket_name = module.s3.bucket_name
  webapp_sg_id   = module.security.webapp_sg_id
  user_data_path = "${path.module}/ec2-user-data.sh.tpl"

  # NEW: attach ASG to ALB Target Group
  target_group_arn = module.alb.target_group_arn

  sns_topic_arn  = module.sns.sns_topic_arn
  aws_region     = var.aws_region
  ec2_kms_key_id = module.kms_ec2.kms_key_arn

}

module "dns" {
  source       = "./modules/dns"
  subdomain    = var.environment # "demo" or "dev"
  root_domain  = var.root_domain # "rutujad.me"
  alb_dns_name = module.alb.alb_dns_name
  alb_zone_id  = module.alb.alb_zone_id
}

module "sns" {
  source = "./modules/sns"
}

module "lambda" {
  source           = "./modules/lambda"
  project          = var.project
  environment      = var.environment
  sns_topic_arn    = module.sns.sns_topic_arn
  domain           = var.sub_domain
  source_email     = var.source_email
  sendgrid_api_key = var.sendgrid_api_key
}

data "aws_caller_identity" "current" {}

# PHASE 0: Create only one test KMS key (not used anywhere yet)
module "kms_test" {
  source = "./modules/kms"

  key_alias       = "${var.project}-${var.environment}-test-kms"
  key_description = "Test KMS Key for ${var.environment} (Phase 0)"
  account_id      = data.aws_caller_identity.current.account_id

  # No IAM roles yet
  allowed_roles = []
  aws_region    = var.aws_region
}

# ----------------------------------------
# PHASE 1: KMS key for S3 bucket
# ----------------------------------------
module "kms_s3" {
  source = "./modules/kms"

  key_alias       = "${var.project}-${var.environment}-s3-kms"
  key_description = "KMS key for S3 bucket encryption in ${var.environment} environment"
  aws_region      = var.aws_region
  account_id      = data.aws_caller_identity.current.account_id
  allowed_roles   = [module.iam.ec2_role_arn] # we can add IAM roles later if needed
}

module "kms_ec2" {
  source = "./modules/kms"

  key_alias       = "${var.project}-${var.environment}-ec2-kms"
  key_description = "KMS key for EC2 EBS volume encryption in ${var.environment}"

  account_id    = data.aws_caller_identity.current.account_id
  allowed_roles = [module.iam.ec2_role_arn]
  aws_region    = var.aws_region

}



