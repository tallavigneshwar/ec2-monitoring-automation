#!/usr/bin/env bash
# Archive a directory and upload it to S3.
# Usage: ./backup_to_s3.sh SOURCE_DIR S3_BUCKET
source "$(dirname "$0")/common.sh"

SRC="${1:?Usage: $0 SOURCE_DIR S3_BUCKET}"
BUCKET="${2:?Usage: $0 SOURCE_DIR S3_BUCKET}"
STAMP=$(date +%Y%m%d-%H%M%S)
ARCHIVE="/tmp/${APP_NAME}-${STAMP}.tar.gz"

tar -czf "$ARCHIVE" -C "$(dirname "$SRC")" "$(basename "$SRC")"
aws s3 cp "$ARCHIVE" "s3://${BUCKET}/backups/$(basename "$ARCHIVE")" --region "$AWS_REGION"
rm -f "$ARCHIVE"
log INFO "Backup of $SRC uploaded to s3://${BUCKET}/backups/"
