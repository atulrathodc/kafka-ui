---
title: kafka-ui-dev
emoji: 🚀
colorFrom: blue
colorTo: indigo
sdk: docker
app_port: 3000
pinned: false
---

# Kafka UI

Simple Docker setup for [Kafka UI](https://github.com/provectus/kafka-ui) (`provectuslabs/kafka-ui:latest`), configured for Hugging Face Spaces (Nginx listening on `0.0.0.0:7860`, `8080`, and `3000`, stripping `X-Frame-Options` for iframe embedding, dynamic cluster management enabled, and non-root UID `1000`).

## Build & Run

```bash
docker build -t kafka-ui .
docker run --rm -p 7860:7860 -p 8080:8080 kafka-ui
```

Open **http://localhost:7860** (or **http://localhost:8080**) and add a cluster from the UI, or pass cluster settings via environment variables:

```bash
docker run --rm -p 7860:7860 \
  -e KAFKA_CLUSTERS_0_NAME=local \
  -e KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS=host.docker.internal:9092 \
  kafka-ui
```

## Configuration

| Variable | Default | Description |
| --- | --- | --- |
| `DYNAMIC_CONFIG_ENABLED` | `true` | Allows adding/editing clusters directly in the UI. |
| `KAFKA_CLUSTERS_0_NAME` | — | Display name for the first cluster. |
| `KAFKA_CLUSTERS_0_BOOTSTRAPSERVERS` | — | Comma-separated Kafka bootstrap servers. |
| `JAVA_OPTS` | `""` | Extra JVM options (e.g. `-Xmx512m`). |