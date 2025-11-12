#!/bin/bash
set -euo pipefail

TARGET="${1:-latest}"
BACKUP_DIR="/backups"
PG_URI="postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:${POSTGRES_PORT}/${POSTGRES_DB}"

if [ "${TARGET}" = "latest" ]; then
  BACKUP_FILE=$(ls -1t ${BACKUP_DIR}/iot_system_*.dump 2>/dev/null | head -n1 || true)
  if [ -z "${BACKUP_FILE}" ]; then
    echo "[restore] no backups found" >&2
    exit 1
  fi
else
  BACKUP_FILE="${BACKUP_DIR}/${TARGET}"
  if [ ! -f "${BACKUP_FILE}" ]; then
    echo "[restore] backup file ${BACKUP_FILE} does not exist" >&2
    exit 1
  fi
fi

echo "[restore] Restoring from ${BACKUP_FILE}" >&2

pg_restore --clean --if-exists --no-owner --dbname="${PG_URI}" "${BACKUP_FILE}"

echo "[restore] Restore completed" >&2
