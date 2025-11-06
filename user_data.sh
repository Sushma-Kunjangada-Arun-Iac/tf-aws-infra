#!/bin/bash
set -Eeuo pipefail
echo "[user_data] Starting user_data execution..." >> /var/log/user-data.log

# --- Write /etc/webapp.env ---
tmpfile=$(mktemp)
cat >"$tmpfile" <<ENVEOF
DB_ENGINE=mysql
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_pass}

AWS_REGION=${region}
S3_BUCKET=${s3_bucket}
S3_PREFIX=users
MAX_IMAGE_MB=10
APP_PORT=8080
ENVEOF

echo "[user_data] Installing /etc/webapp.env..." >> /var/log/user-data.log
install -o root -g root -m 0640 "$tmpfile" /etc/webapp.env
rm -f "$tmpfile"

# --- Create log directory for webapp ---
echo "[user_data] Creating /opt/webapp/logs directory..." >> /var/log/user-data.log
mkdir -p /opt/webapp/logs
chown csye6225:csye6225 /opt/webapp/logs
chmod 775 /opt/webapp/logs

# --- CloudWatch Agent Configuration ---
echo "[user_data] Writing CloudWatch Agent configuration..." >> /var/log/user-data.log
cat <<'CWEOF' >/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/opt/webapp/logs/webapp.log",
            "log_group_name": "webapp-logs",
            "log_stream_name": "{instance_id}",
            "timezone": "UTC"
          }
        ]
      }
    }
  },
  "metrics": {
    "append_dimensions": {
      "InstanceId": "$${aws:InstanceId}"
    },
    "metrics_collected": {
      "statsd": {
        "service_address": ":8125",
        "metrics_collection_interval": 60,
        "metrics_aggregation_interval": 60
      },
      "mem": {
        "measurement": ["mem_used_percent"],
        "metrics_collection_interval": 60
      },
      "disk": {
        "measurement": ["used_percent"],
        "metrics_collection_interval": 60
      }
    }
  }
}
CWEOF

# --- Ensure CloudWatch Agent starts every boot ---
echo "[user_data] Enabling CloudWatch Agent service..." >> /var/log/user-data.log
systemctl enable amazon-cloudwatch-agent || true
systemctl daemon-reload || true
systemctl restart amazon-cloudwatch-agent || true
echo "[user_data] CloudWatch Agent restarted." >> /var/log/user-data.log

# --- Wait for and restart webapp service ---
for i in {1..10}; do
  if systemctl list-units --type=service | grep -q webapp.service; then break; fi
  echo "[user_data] Waiting for webapp.service to register ($i/10)..." >> /var/log/user-data.log
  sleep 3
done

if systemctl is-enabled webapp.service >/dev/null 2>&1; then
  echo "[user_data] Reloading and restarting webapp..." >> /var/log/user-data.log
  systemctl daemon-reload || true
  systemctl restart webapp || true
else
  echo "[user_data] webapp.service not enabled; skipping restart." >> /var/log/user-data.log
fi

echo "[user_data] Completed successfully." >> /var/log/user-data.log
