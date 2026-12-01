# syntax=docker/dockerfile:1

# =============================================================================
# Kafka UI (provectus/kafka-ui) — multi-stage build
# =============================================================================
# Stage 1: download the pre-built Spring Boot fat jar from the official release.
# Stage 2: run it inside a small, non-root JRE image.
# =============================================================================

# ---- Build stage: fetch the release jar -------------------------------------
FROM eclipse-temurin:21-jre AS download
LABEL org.opencontainers.image.title="kafka-ui"
LABEL org.opencontainers.image.source="https://github.com/provectus/kafka-ui"

# Override to pin a specific release, e.g. v0.7.2
ARG KAFKA_UI_VERSION=v0.7.2
ARG JAR_URL="https://github.com/provectus/kafka-ui/releases/download/${KAFKA_UI_VERSION}/kafka-ui-api-${KAFKA_UI_VERSION}.jar"

ENV KAFKA_UI_VERSION=${KAFKA_UI_VERSION}
WORKDIR /build

RUN --mount=type=cache,target=/root/.cache/download \
    curl -fL --retry 3 --retry-delay 2 -o kafka-ui-api.jar "${JAR_URL}" && \
    echo "Downloaded Kafka UI ${KAFKA_UI_VERSION}"

# ---- Runtime stage: lean JRE, non-root user --------------------------------
FROM eclipse-temurin:21-jre

# JVM tuning for containerized use. Override at runtime if needed, e.g.
#   -e JAVA_OPTS="-Xms256m -Xmx512m"
ENV JAVA_OPTS="-XX:MaxRAMPercentage=75 -XX:+UseContainerSupport"
# Kafka UI listens on this port. Override with KAFKA_UI_SERVER_PORT if needed.
ENV KAFKA_UI_SERVER_PORT=8080

# Create a non-root user to run the application.
RUN groupadd --system kafkaui && \
    useradd --system --gid kafkaui --home-dir /home/kafkaui kafkaui

COPY --from=download /build/kafka-ui-api.jar /opt/kafka-ui/kafka-ui.jar

USER kafkaui
WORKDIR /opt/kafka-ui

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
    CMD ["sh", "-c", "exec curl -fsS -o /dev/null http://127.0.0.1:${KAFKA_UI_SERVER_PORT}/ || exit 1"]

# Start the app, passing through any JVM options and the configured port.
CMD ["sh", "-c", "exec java $JAVA_OPTS -jar /opt/kafka-ui/kafka-ui.jar --server.port=${KAFKA_UI_SERVER_PORT}"]
