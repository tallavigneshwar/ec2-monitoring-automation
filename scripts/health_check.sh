#!/usr/bin/env bash
# Checks the app and restarts its service if it is down.
# Usage: ./health_check.sh [URL] [SERVICE_NAME]
source "$(dirname "$0")/common.sh"

URL="${1:-http://localhost:8080/health}"
SERVICE="${2:-$APP_NAME}"

code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL" || echo 000)

if [[ "$code" == "200" ]]; then
  log INFO "Health OK ($URL -> $code)"
  value=1
else
  log ERROR "Health FAILED ($URL -> $code). Restarting $SERVICE"
  sudo systemctl restart "$SERVICE" || log ERROR "Restart of $SERVICE failed"
  value=0
fi

# Push result to CloudWatch so an alarm can watch it
aws cloudwatch put-metric-data --region "$AWS_REGION" \
  --namespace "Custom/$APP_NAME" \
  --metric-name AppHealth --value "$value" --unit Count \
  --dimensions InstanceId="$(instance_id)"
