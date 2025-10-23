#!/bin/bash
set -e

echo "===== EC2 USER DATA START ====="

APP_DIR="/opt/csye6225"
ENV_FILE="$APP_DIR/.env"

# Ensure directory exists
mkdir -p $APP_DIR

# Write environment variables
cat <<EOF > $ENV_FILE
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_USER=${db_user}
DB_PASSWORD=${db_password}
DB_NAME=${db_name}
PORT=${app_port}
EOF

chown -R ubuntu:ubuntu $APP_DIR
chmod 600 $ENV_FILE

echo "Environment file created at $ENV_FILE"
cat $ENV_FILE

# Install Node.js (if not already)
if ! command -v node >/dev/null 2>&1; then
  curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
  apt-get install -y nodejs
fi

cd $APP_DIR

# Install production dependencies only
npm install --omit=dev || true

# Conditionally run DB migrations (only if sequelize-cli exists)
if npx --no-install sequelize-cli db:migrate; then
  echo "Migrations executed successfully."
else
  echo "Skipping migrations — sequelize-cli not found or not needed."
fi

# Start the application
nohup npm start > /opt/csye6225/app.log 2>&1 &

echo "===== EC2 USER DATA END ====="
