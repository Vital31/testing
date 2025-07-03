#!/bin/bash

API="http://http://192.168.1.13"  # Замените на ваш IP
DEVICES=20
DATA_PER_DEVICE=50
PARALLEL=10

set -e

function check_url() {
    url="$1"
    code=$(curl -s -o /dev/null -w "%{http_code}" "$url" || echo "000")
    echo -n "Проверка $url ... "
    echo "$code"
}

echo "=== Проверка доступности сервисов ==="
check_url "$API/"
check_url "$API/api/docs"
check_url "$API/api/devices/"
check_url "$API:15672"
check_url "$API:3000"
check_url "$API:9090"

echo "=== Массовое добавление устройств ==="
DEVICE_IDS=()
for i in $(seq 1 $DEVICES); do
    resp=$(curl -s -X POST "$API/api/devices/" \
        -H "Content-Type: application/json" \
        -d "{\"name\": \"Device_$i\", \"type\": \"sensor\"}")
    id=$(echo "$resp" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')
    DEVICE_IDS+=($id)
    echo "Добавлено устройство $i с id=$id"
done

echo "=== Массовая отправка данных (нагрузка, $DATA_PER_DEVICE точек на устройство) ==="
for id in "${DEVICE_IDS[@]}"; do
    for j in $(seq 1 $DATA_PER_DEVICE); do
        (
        curl -s -X POST "$API/api/devices/$id/data" \
            -H "Content-Type: application/json" \
            -d "{\"value\": $RANDOM, \"timestamp\": \"$(date -Iseconds)\"}" > /dev/null
        ) &
        # Параллелим отправку
        if (( $(jobs -r | wc -l) >= $PARALLEL )); then
            wait -n
        fi
    done
done
wait

echo "=== Проверка получения данных ==="
for id in "${DEVICE_IDS[@]}"; do
    count=$(curl -s "$API/api/devices/$id/data" | grep -o 'value' | wc -l)
    echo "Устройство $id: получено $count точек данных"
done

echo "=== Проверка отказоустойчивости (остановка device-service-2) ==="
docker-compose stop device-service-2
sleep 5
id=${DEVICE_IDS[0]}
resp=$(curl -s "$API/api/devices/$id/data")
echo "Данные после остановки одного сервиса: $(echo $resp | head -c 100)..."
docker-compose start device-service-2

echo "=== Проверка кэширования (повторные запросы) ==="
start=$(date +%s%3N)
curl -s "$API/api/devices/$id/data" > /dev/null
mid=$(date +%s%3N)
curl -s "$API/api/devices/$id/data" > /dev/null
end=$(date +%s%3N)
echo "Первый запрос: $((mid-start)) ms, второй (кэш): $((end-mid)) ms"

echo "=== Проверка логов на критические ошибки ==="
docker-compose logs | grep -iE 'error|fail|exception|traceback' | tail -n 20

echo "=== Проверка мониторинга ==="
echo "Откройте Grafana ($API:3000) и Prometheus ($API:9090) — метрики должны обновляться."

echo "=== Тест завершён ===" 