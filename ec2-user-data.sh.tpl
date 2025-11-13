#!/bin/bash
set -e

echo "===== EC2 USER DATA START ====="

APP_DIR="/opt/csye6225/app"
ENV_FILE="$APP_DIR/.env"
LOG_FILE="/opt/csye6225/app.log"

# Ensure directory structure exists
mkdir -p $APP_DIR

# ============================================================
# Fetch DB password from AWS Secrets Manager
# ============================================================
echo "Fetching DB password from Secrets Manager..."

DB_PASSWORD=$(aws secretsmanager get-secret-value \
  --secret-id "${db_password_secret_arn}" \
  --region "${aws_region}" \
  --query 'SecretString' \
  --output text)

# ============================================================
# 1️⃣ Write environment variables (.env)
# ============================================================
cat <<EOF > $ENV_FILE
DB_HOST=$(echo ${db_host} | cut -d':' -f1)
DB_PORT=${db_port}
DB_USER=${db_user}
DB_PASSWORD=$DB_PASSWORD
DB_NAME=${db_name}
PORT=${app_port}
S3_BUCKET_NAME=${s3_bucket_name}
SNS_TOPIC_ARN=${sns_topic_arn}
AWS_REGION=${aws_region}
EOF

# Set ownership and permissions
chown -R csye6225:csye6225 /opt/csye6225
chmod 600 $ENV_FILE

echo "Environment file created at $ENV_FILE"
cat $ENV_FILE

# ============================================================
# 2️⃣ Start Amazon CloudWatch Agent (using Packer-baked config)
# ============================================================
echo "Starting Amazon CloudWatch Agent..."

# Ensure log directories exist
mkdir -p /opt/aws/amazon-cloudwatch-agent/logs

# Wait for IAM role attachment to propagate
echo "Waiting 10s for IAM role propagation..."
sleep 10

# ✅ Use the baked config under /etc (placed by Packer)
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
  -s

sudo systemctl enable amazon-cloudwatch-agent || true
sudo systemctl restart amazon-cloudwatch-agent || true

echo "CloudWatch Agent started successfully using /etc config."

# ============================================================
# 3️⃣ Install Node.js (if not installed)
# ============================================================
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt-get install -y nodejs
fi

# ============================================================
# 4️⃣ Start Application
# ============================================================
cd $APP_DIR

echo "Installing dependencies..."
npm install --omit=dev || true

# Run DB migrations if sequelize-cli exists
if npx --no-install sequelize-cli db:migrate; then
  echo "Migrations executed successfully."
else
  echo "Skipping migrations — sequelize-cli not found or not needed."
fi

# Prepare log file and permissions
touch $LOG_FILE
chown csye6225:csye6225 $LOG_FILE
chmod 644 $LOG_FILE

# Start application via systemd
echo "Starting application via systemd..."
systemctl daemon-reload || true
systemctl enable csye6225.service || true
systemctl restart csye6225.service || true

echo "Application started by systemd. Logs: $LOG_FILE"
echo "===== EC2 USER DATA END ====="
