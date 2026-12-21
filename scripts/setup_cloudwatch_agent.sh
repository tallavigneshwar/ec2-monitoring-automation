#!/usr/bin/env bash
# Installs the CloudWatch agent on Amazon Linux and starts it with our config.
# Requires: EC2 IAM role with the CloudWatchAgentServerPolicy attached.
set -euo pipefail
CONFIG="$(cd "$(dirname "$0")/.." && pwd)/cloudwatch/cloudwatch-agent-config.json"

sudo yum install -y amazon-cloudwatch-agent
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -c "file:${CONFIG}" -s
sudo systemctl status amazon-cloudwatch-agent --no-pager
