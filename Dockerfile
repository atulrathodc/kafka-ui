FROM provectuslabs/kafka-ui:latest AS kafka-ui

FROM apache/kafka:latest

USER root
RUN apk add --no-cache nginx websocat && \
    mkdir -p /opt/kafka/logs /etc/kafkaui && \
    chown -R appuser:appuser /opt/kafka/logs /opt/kafka/config /var/lib/kafka /etc/kafka /mnt/shared/config /usr/logs /etc/kafkaui /var/lib/nginx /var/log/nginx && \
    printf '%s\n' \
      'kafka:' \
      '  clusters:' \
      '    - name: kafka-dev' \
      '      bootstrapServers: 127.0.0.1:9092' \
      '    - name: local' \
      '      bootstrapServers: 127.0.0.1:9094' \
      > /etc/kafkaui/dynamic_config.yaml && \
    chown appuser:appuser /etc/kafkaui/dynamic_config.yaml && \
    printf '%s\n' \
      'worker_processes auto;' \
      'pid /tmp/nginx.pid;' \
      'error_log /tmp/nginx-error.log warn;' \
      'events { worker_connections 1024; }' \
      'http {' \
      '    include /etc/nginx/mime.types;' \
      '    default_type application/octet-stream;' \
      '    server_tokens off;' \
      '    client_max_body_size 50m;' \
      '    client_body_temp_path /tmp/nginx_client_body;' \
      '    proxy_temp_path /tmp/nginx_proxy;' \
      '    fastcgi_temp_path /tmp/nginx_fastcgi;' \
      '    uwsgi_temp_path /tmp/nginx_uwsgi;' \
      '    scgi_temp_path /tmp/nginx_scgi;' \
      '    access_log off;' \
      '    map $http_upgrade $connection_upgrade { default upgrade; "" close; }' \
      '    server {' \
      '        listen 0.0.0.0:7860;' \
      '        listen 0.0.0.0:8080;' \
      '        listen 0.0.0.0:3000;' \
      '        location / {' \
      '            proxy_pass http://127.0.0.1:8081;' \
      '            proxy_http_version 1.1;' \
      '            proxy_read_timeout 3600s;' \
      '            proxy_set_header Host $http_host;' \
      '            proxy_set_header X-Real-IP $remote_addr;' \
      '            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;' \
      '            proxy_set_header Upgrade $http_upgrade;' \
      '            proxy_set_header Connection $connection_upgrade;' \
      '            proxy_hide_header X-Frame-Options;' \
      '        }' \
      '    }' \
      '}' > /etc/nginx/nginx.conf

COPY --from=kafka-ui /kafka-ui-api.jar /kafka-ui-api.jar
USER appuser

ENV PATH="${PATH}:/opt/kafka/bin" \
    DYNAMIC_CONFIG_ENABLED=true \
    KAFKA_REMOTE_WS_URL="wss://kafka.buildurgent.com/ws" \
    KAFKA_HEAP_OPTS="-Xms256m -Xmx512m" \
    KAFKA_NODE_ID=1 \
    KAFKA_PROCESS_ROLES=broker,controller \
    KAFKA_LISTENERS=PLAINTEXT://0.0.0.0:9094,CONTROLLER://0.0.0.0:9095 \
    KAFKA_ADVERTISED_LISTENERS=PLAINTEXT://127.0.0.1:9094 \
    KAFKA_CONTROLLER_LISTENER_NAMES=CONTROLLER \
    KAFKA_LISTENER_SECURITY_PROTOCOL_MAP=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT \
    KAFKA_CONTROLLER_QUORUM_VOTERS=1@127.0.0.1:9095 \
    KAFKA_INTER_BROKER_LISTENER_NAME=PLAINTEXT \
    KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR=1 \
    KAFKA_TRANSACTION_STATE_LOG_REPLICATION_FACTOR=1 \
    KAFKA_TRANSACTION_STATE_LOG_MIN_ISR=1 \
    KAFKA_LOG_DIRS=/var/lib/kafka/data

EXPOSE 7860 8080 3000

CMD ["/bin/sh", "-c", "nginx -e /tmp/nginx-error.log && websocat -E -b -B 1048576 --ping-interval 30 --ping-timeout 60 tcp-l:127.0.0.1:9092 \"${KAFKA_REMOTE_WS_URL}\" & (for v in $(env | sed -n 's/^\\(KAFKA_CLUSTERS_[^=]*\\)=.*/\\1/p' ; echo KAFKA_REMOTE_WS_URL); do unset \"$v\"; done; exec /etc/kafka/docker/run) & KAFKA_PID=$!; until nc -z 127.0.0.1 9094; do kill -0 \"$KAFKA_PID\" 2>/dev/null || exit 1; sleep 1; done; exec java -Djava.net.preferIPv4Stack=true --add-opens java.rmi/javax.rmi.ssl=ALL-UNNAMED ${JAVA_OPTS:--Xms128m -Xmx512m} -jar /kafka-ui-api.jar --server.port=8081 --server.address=127.0.0.1"]
