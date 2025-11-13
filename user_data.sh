#!/bin/bash
set -Eeox pipefail
exec > >(tee -a /var/log/user-data.log) 2>&1
echo "[user_data] Starting user_data execution..."

###############################################
# 0. Install AWS CLI + jq (required for Secrets Manager)
###############################################
apt-get update -y
apt-get install -y awscli jq

###############################################
# 1. Retrieve DB Password from Secrets Manager
###############################################
echo "[user_data] Fetching DB password from Secrets Manager..."

DB_PASSWORD=$(aws secretsmanager get-secret-value \
  --secret-id "${app_name}-db-password" \
  --region "${region}" \
  --query SecretString \
  --output text | jq -r '.password')

echo "[user_data] Retrieved DB password successfully."

###############################################
# 2. Write /etc/webapp.env
###############################################
echo "[user_data] Creating /etc/webapp.env..."

{
cat <<EOF
DB_ENGINE=${db_engine}
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD="${db_password}"
AWS_REGION=${region}
S3_BUCKET=${s3_bucket}
S3_PREFIX=users
MAX_IMAGE_MB=10
APP_PORT=8080
SNS_TOPIC_ARN=${sns_topic_arn}
DDB_TABLE=${ddb_table_name}
EOF
} >/etc/webapp.env


chmod 640 /etc/webapp.env
chown root:root /etc/webapp.env
echo "[user_data] Environment file created."

###############################################
# 3. Prepare log directory
###############################################
echo "[user_data] Preparing /opt/webapp/logs directory..."
mkdir -p /opt/webapp/logs
chown csye6225:csye6225 /opt/webapp/logs
chmod 775 /opt/webapp/logs
echo "[user_data] Log directory ready."

###############################################
# 4. Restart and validate CloudWatch Agent
###############################################
echo "[user_data] Restarting CloudWatch Agent..."
systemctl daemon-reload || true
systemctl enable amazon-cloudwatch-agent.service || true
systemctl restart amazon-cloudwatch-agent.service || true
sleep 5
echo "[user_data] Checking CloudWatch Agent status..."
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a status || true
/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl -a fetch-config -m ec2 -s || true

###############################################
# 5. Restart and validate SSM Agent
###############################################
echo "[user_data] Restarting and validating SSM Agent..."
systemctl daemon-reload || true
systemctl enable snap.amazon-ssm-agent.amazon-ssm-agent.service || true
systemctl restart snap.amazon-ssm-agent.amazon-ssm-agent.service || true
sleep 5

if systemctl is-active --quiet snap.amazon-ssm-agent.amazon-ssm-agent.service; then
  echo "[ok] SSM Agent is active and running."
else
  echo "[warn] SSM Agent failed to start."
fi

###############################################
# 6. Start webapp service
###############################################
echo "[user_data] Ensuring webapp.service is active..."
if ! systemctl list-unit-files | grep -q webapp.service; then
  echo "[warn] webapp.service not found."
else
  systemctl daemon-reexec || true
  systemctl daemon-reload || true
  systemctl enable webapp.service || true
  systemctl restart webapp.service || true
fi

###############################################
# 7. Verify all services
###############################################
echo "[user_data] Verifying services..."
for svc in amazon-cloudwatch-agent snap.amazon-ssm-agent.amazon-ssm-agent webapp; do
  if systemctl is-active --quiet "$svc"; then
    echo "[ok] $svc is active."
  else
    echo "[warn] $svc failed to start."
  fi
done

echo "[user_data] Completed successfully."
