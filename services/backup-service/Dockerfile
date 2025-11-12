FROM alpine:3.19

RUN apk add --no-cache bash curl tzdata postgresql15-client ca-certificates && \
    update-ca-certificates

# Install MinIO client
RUN curl -L https://dl.min.io/client/mc/release/linux-amd64/mc -o /usr/local/bin/mc && \
    chmod +x /usr/local/bin/mc

WORKDIR /app

COPY backup.sh restore.sh entrypoint.sh crontab /app/
RUN chmod +x /app/backup.sh /app/restore.sh /app/entrypoint.sh

VOLUME ["/backups"]

ENV TZ=UTC \
    POSTGRES_HOST=postgres-master \
    POSTGRES_PORT=5432 \
    POSTGRES_DB=iot_system \
    POSTGRES_USER=iot_user \
    POSTGRES_PASSWORD=iot_password \
    MINIO_ENDPOINT=minio:9000 \
    MINIO_ACCESS_KEY=minioadmin \
    MINIO_SECRET_KEY=minioadmin123 \
    MINIO_BUCKET=iot-backups \
    RETENTION_DAYS=7 \
    UPLOAD_TO_MINIO=true

ENTRYPOINT ["/app/entrypoint.sh"]
