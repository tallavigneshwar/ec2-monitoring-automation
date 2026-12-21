#!/usr/bin/env bash
# Shared helpers sourced by every script.
set -euo pipefail

LOG_FILE="${LOG_FILE:-/var/log/ec2-automation.log}"
APP_NAME="${APP_NAME:-myapp}"
AWS_REGION="${AWS_REGION:-ap-south-1}"

log() {
  local level="$1"; shift
  local msg
  msg="$(date '+%Y-%m-%d %H:%M:%S') [$level] $*"
  echo "$msg"
  echo "$msg" >> "$LOG_FILE" 2>/dev/null || true
}

# Get EC2 instance id using IMDSv2
instance_id() {
  local token
  token=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" \
    -H "X-aws-ec2-metadata-token-ttl-seconds: 60")
  curl -s -H "X-aws-ec2-metadata-token: $token" \
    http://169.254.169.254/latest/meta-data/instance-id
}
