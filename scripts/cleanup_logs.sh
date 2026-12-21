#!/usr/bin/env bash
# Compress logs older than 1 day, delete those older than RETENTION_DAYS.
# Usage: ./cleanup_logs.sh [LOG_DIR] [RETENTION_DAYS]
source "$(dirname "$0")/common.sh"

LOG_DIR="${1:-/var/log/myapp}"
RETENTION_DAYS="${2:-7}"

[[ -d "$LOG_DIR" ]] || { log ERROR "$LOG_DIR not found"; exit 1; }

before=$(du -sm "$LOG_DIR" | cut -f1)
find "$LOG_DIR" -type f -name '*.log' -mtime +1 -exec gzip -f {} \;
find "$LOG_DIR" -type f -name '*.gz' -mtime +"$RETENTION_DAYS" -delete
after=$(du -sm "$LOG_DIR" | cut -f1)

log INFO "Log cleanup done: ${before}MB -> ${after}MB"
