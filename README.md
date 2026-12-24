# EC2 Monitoring & Automation

Shell scripts that automate routine server tasks and CloudWatch monitoring for an application running on AWS EC2.

**Tools:** Shell scripting, Linux, AWS CloudWatch, EC2 (plus cron, SNS, S3, AWS CLI)

## What it does
| Component | Purpose |
|---|---|
| `health_check.sh` | Checks the app URL, auto-restarts the service if down, reports status to CloudWatch |
| `cleanup_logs.sh` | Compresses and deletes old logs to stop the disk filling up |
| `backup_to_s3.sh` | Archives app data and uploads to S3 |
| `system_metrics.sh` | Sends memory, disk and process metrics as custom CloudWatch metrics |
| `setup_cloudwatch_agent.sh` | Installs and configures the CloudWatch agent (metrics + log shipping) |
| `create_alarms.sh` | Creates CPU / memory / disk / app-down alarms with email alerts via SNS |
| `cron/crontab.txt` | Schedules everything |

## Architecture
```
EC2 instance
 ├─ cron ──> shell scripts ──> aws cli ──> CloudWatch custom metrics
 ├─ CloudWatch agent ───────────────────> CloudWatch metrics + logs
 └─ app logs ───────────────────────────> CloudWatch Logs
CloudWatch alarms ──> SNS ──> email
```

## Setup
1. Launch an EC2 instance (Amazon Linux 2023) and attach an IAM role using `cloudwatch/iam-policy.json` (or the managed `CloudWatchAgentServerPolicy`).
2. Clone this repo on the instance and run `chmod +x scripts/*.sh`.
3. Edit `APP_NAME`, `AWS_REGION`, log paths and bucket name to match your app.
4. Install the agent: `./scripts/setup_cloudwatch_agent.sh`
5. Create alarms (from any machine with AWS CLI access): `./scripts/create_alarms.sh i-0abc123 you@example.com` and confirm the email.
6. Schedule jobs: `crontab cron/crontab.txt`

## Testing
- Stop your app service, wait 5 minutes: the health check restarts it and the `AppDown` alarm fires.
- Run `stress --cpu 2 --timeout 600` to trigger the CPU alarm.
- Check CloudWatch > Metrics > `CWAgent` and `Custom/myapp`, and Logs > `/ec2/myapp/*`.

## Results (fill in after you run it)
- Replaced N manual tasks with cron jobs
- Alerts reach email within ~5 minutes of an incident
- Disk usage kept under X% through automated log cleanup
  

## Author

**Vigneshwar** Talla – https://github.com/tallavigneshwar

## License

This project is open source and available under the [MIT License](LICENSE).
