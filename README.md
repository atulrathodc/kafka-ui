---
title: kafka-ui-dev
emoji: 🚀
colorFrom: blue
colorTo: indigo
sdk: docker
app_port: 3000
pinned: false
---

# Kafka UI + Kafka Broker

All-in-one Docker setup for [Kafka UI](https://github.com/provectus/kafka-ui) (`provectuslabs/kafka-ui:latest`), pre-configured with two clusters:

- **`kafka-dev`**: Bridged over WebSocket (`websocat`) from `127.0.0.1:9092` to `wss://kafka.buildurgent.com/ws` (`KAFKA_REMOTE_WS_URL`).
- **`local`**: Embedded single-node Apache Kafka broker (`apache/kafka:latest`, KRaft mode on `127.0.0.1:9094`).

Configured for Hugging Face Spaces (Nginx on `0.0.0.0:7860`, `8080`, and `3000`, `X-Frame-Options` stripped, `DYNAMIC_CONFIG_ENABLED=true`, and non-root UID `1000`).

## Build & Run

```bash
docker build -t kafka-ui .
docker run --rm -p 7860:7860 -p 8080:8080 -p 9094:9094 kafka-ui
```

Open **http://localhost:7860** (or **http://localhost:8080**)—both `kafka-dev` and `local` are pre-configured, and you can also add external clusters from the UI.

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `KAFKA_REMOTE_WS_URL` | `wss://kafka.buildurgent.com/ws` | WebSocket endpoint for the `kafka-dev` tunnel on `127.0.0.1:9092`. |
| `DYNAMIC_CONFIG_ENABLED` | `true` | Allows adding/editing clusters directly in the UI. |
| `KAFKA_HEAP_OPTS` | `-Xms256m -Xmx512m` | JVM heap options for the embedded Kafka broker. |
| `JAVA_OPTS` | `-Xms128m -Xmx512m` | Extra JVM options for Kafka UI. |
| `KAFKA_LOG_DIRS` | `/var/lib/kafka/data` | Broker data directory (e.g., `/data/kafka-logs` with HF persistent storage). |