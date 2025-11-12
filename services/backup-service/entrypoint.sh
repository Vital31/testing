#!/bin/bash
set -euo pipefail

crontab /app/crontab

touch /var/log/backup.log

# Run an initial backup at start-up to guarantee the first restore point
/app/backup.sh >> /var/log/backup.log 2>&1 || true

tail -F /var/log/backup.log &

exec crond -f -l 2
