#!/usr/bin/env bash
# Creates CloudWatch alarms that email you through an SNS topic.
# Usage: ./create_alarms.sh INSTANCE_ID YOUR_EMAIL
set -euo pipefail

INSTANCE_ID="${1:?Usage: $0 INSTANCE_ID EMAIL}"
EMAIL="${2:?Usage: $0 INSTANCE_ID EMAIL}"
REGION="${AWS_REGION:-ap-south-1}"
APP="${APP_NAME:-myapp}"

TOPIC_ARN=$(aws sns create-topic --name "${APP}-alerts" --region "$REGION" \
  --query TopicArn --output text)
aws sns subscribe --topic-arn "$TOPIC_ARN" --protocol email \
  --notification-endpoint "$EMAIL" --region "$REGION" >/dev/null
echo "Confirm the subscription email sent to $EMAIL"

alarm() { # name metric namespace threshold operator
  aws cloudwatch put-metric-alarm --region "$REGION" \
    --alarm-name "$1" --metric-name "$2" --namespace "$3" \
    --dimensions Name=InstanceId,Value="$INSTANCE_ID" \
    --statistic Average --period 300 --evaluation-periods 2 \
    --threshold "$4" --comparison-operator "$5" \
    --treat-missing-data breaching \
    --alarm-actions "$TOPIC_ARN"
  echo "Created alarm $1"
}

alarm "${APP}-HighCPU"    CPUUtilization       AWS/EC2           80 GreaterThanThreshold
alarm "${APP}-HighMemory" mem_used_percent     CWAgent           80 GreaterThanThreshold
alarm "${APP}-HighDisk"   disk_used_percent    CWAgent           85 GreaterThanThreshold
alarm "${APP}-AppDown"    AppHealth            "Custom/${APP}"    1 LessThanThreshold
