#!/bin/bash
set -euo pipefail

TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="/backups"
BACKUP_FILE="${BACKUP_DIR}/iot_system_${TIMESTAMP}.dump"

PG_URI="postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@${POSTGRES_HOST}:${POSTGRES_PORT}/${POSTGRES_DB}"

mkdir -p "${BACKUP_DIR}"

pg_dump --format=custom --blobs --verbose --dbname="${PG_URI}" --file="${BACKUP_FILE}"

echo "[backup] Backup created at ${BACKUP_FILE}" >&2

if [ "${UPLOAD_TO_MINIO}" = "true" ] || [ "${UPLOAD_TO_MINIO}" = "TRUE" ]; then
  mc alias set minio "http://${MINIO_ENDPOINT}" "${MINIO_ACCESS_KEY}" "${MINIO_SECRET_KEY}" >/dev/null 2>&1 || true
  mc mb --ignore-existing "minio/${MINIO_BUCKET}" >/dev/null 2>&1
  mc cp "${BACKUP_FILE}" "minio/${MINIO_BUCKET}/" >/dev/null 2>&1
  echo "[backup] Uploaded ${BACKUP_FILE##*/} to MinIO bucket ${MINIO_BUCKET}" >&2
fi

# Cleanup old backups
find "${BACKUP_DIR}" -type f -mtime +"${RETENTION_DAYS}" -name 'iot_system_*.dump' -print -delete
