#!/usr/bin/env bash
# Pushes memory %, disk %, and process count as custom CloudWatch metrics.
# (The CloudWatch agent can do this too; this is the manual shell version.)
source "$(dirname "$0")/common.sh"

ID=$(instance_id)
NS="Custom/$APP_NAME"

mem=$(free | awk '/Mem:/ {printf "%.1f", $3/$2*100}')
disk=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
procs=$(ps -e --no-headers | wc -l)

put() {
  aws cloudwatch put-metric-data --region "$AWS_REGION" --namespace "$NS" \
    --metric-name "$1" --value "$2" --unit "$3" --dimensions InstanceId="$ID"
}

put MemoryUsedPercent "$mem" Percent
put DiskUsedPercent "$disk" Percent
put ProcessCount "$procs" Count
log INFO "Metrics sent: mem=${mem}% disk=${disk}% procs=${procs}"
