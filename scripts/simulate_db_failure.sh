#!/bin/bash
set -euo pipefail

PROJECT_NAME=${COMPOSE_PROJECT_NAME:-$(basename "$(pwd)")}
MASTER_VOLUME="${PROJECT_NAME}_postgres_master_data"
SLAVE_VOLUME="${PROJECT_NAME}_postgres_slave_data"

read -p "Это удалит данные master БД. Продолжить? (y/N): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  echo "Отмена."
  exit 0
fi

echo "[failover] Остановка PostgreSQL master/slave"
docker-compose stop postgres-master postgres-slave

echo "[failover] Удаление контейнеров"
docker-compose rm -f postgres-master postgres-slave

echo "[failover] Удаление volume ${MASTER_VOLUME}"
docker volume rm "${MASTER_VOLUME}" || true

echo "[failover] Перезапуск master"
docker-compose up -d postgres-master

sleep 10

echo "[failover] Перезапуск slave"
docker-compose up -d postgres-slave

echo "[failover] Master перезапущен. Запустите скрипт восстановления:"
echo "  docker-compose exec backup-service /app/restore.sh"
