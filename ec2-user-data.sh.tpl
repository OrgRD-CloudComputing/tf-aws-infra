#!/bin/bash
set -e

echo "===== EC2 USER DATA START ====="

APP_DIR="/opt/csye6225/app"
ENV_FILE="$APP_DIR/.env"
LOG_FILE="/opt/csye6225/app.log"

# Ensure directory structure exists
mkdir -p $APP_DIR

# Write environment variables (.env)
cat <<EOF > $ENV_FILE
DB_HOST=$(echo ${db_host} | cut -d':' -f1)
DB_PORT=${db_port}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
DB_NAME=${db_name}
PORT=${app_port}
S3_BUCKET_NAME=${s3_bucket_name}
EOF

# Set ownership and permissions
chown -R csye6225:csye6225 /opt/csye6225
chmod 600 $ENV_FILE

echo "Environment file created at $ENV_FILE"
cat $ENV_FILE

# Install Node.js if not installed
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt-get install -y nodejs
fi

# Navigate to app directory
cd $APP_DIR

# Install production dependencies (omit dev)
echo "Installing dependencies..."
npm install --omit=dev || true

# Run DB migrations if sequelize-cli exists
if npx --no-install sequelize-cli db:migrate; then
  echo "Migrations executed successfully."
else
  echo "Skipping migrations — sequelize-cli not found or not needed."
fi

# Start application as csye6225 user
echo "Starting application..."
sudo -u csye6225 bash -c "cd $APP_DIR && nohup npm start > $LOG_FILE 2>&1 &"

echo "Application started. Logs: $LOG_FILE"
echo "===== EC2 USER DATA END ====="
