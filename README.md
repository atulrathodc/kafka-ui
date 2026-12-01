---
title: kafka-ui-dev
emoji: 🚀
colorFrom: blue
colorTo: indigo
sdk: docker
app_port: 8080
pinned: false
---

# Kafka UI — Docker deployment

Dockerfile and compose stack for the [Kafka UI](https://github.com/provectus/kafka-ui)
web application (a UI for browsing topics, messages, consumers and clusters).

## Files

| File                | Purpose                                                        |
| ------------------- | -------------------------------------------------------------- |
| `Dockerfile`        | Multi-stage build: downloads the release jar, runs on a JRE.   |
| `.dockerignore`     | Keeps the build context small and clean.                       |
| `docker-compose.yml`| Full stack: Kafka cluster + Kafka UI, ready to run.            |
| `README.md`         | This file.                                                     |

## Quick start (full stack)

```bash
docker compose up -d
```

Then open **http://localhost:8080**. The compose stack spins up a Kafka broker
(`kafka:9092`) and pre-configures the UI to connect to it as the `kafka` cluster.

## Build & run just the UI

```bash
docker build -t kafka-ui:latest .
docker run --rm -p 8080:8080 \
  -e KAFKA_BOOTSTRAP_SERVERS=<your-bootstrap> \
  -e KAFKA_CLUSTER_NAME=my-cluster \
  kafka-ui:latest
```

## Configuration

The app is configured via environment variables (Spring Boot style). Common ones:

| Variable                  | Default        | Description                                  |
| ------------------------- | -------------- | -------------------------------------------- |
| `KAFKA_BOOTSTRAP_SERVERS` | —              | Comma-separated bootstrap servers. Required. |
| `KAFKA_CLUSTER_NAME`      | —              | Name of the cluster shown in the UI.         |
| `KAFKA_UI_AUTH_ENABLED`   | `true`         | Set to `false` to disable built-in auth.     |
| `KAFKA_UI_SERVER_PORT`    | `8080`         | HTTP port the app listens on.                |
| `JAVA_OPTS`               | container-tuned| Extra JVM options (e.g. `-Xmx512m`).         |

## Pinning a version

The Dockerfile downloads the jar from the official GitHub releases. Override the
release with `--build-arg`:

```bash
docker build --build-arg KAFKA_UI_VERSION=v0.7.2 -t kafka-ui:latest .
```