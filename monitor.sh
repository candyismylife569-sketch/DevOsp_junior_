#!/usr/bin/env bash

PROCESS_NAME="test"
MONITORING_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/tmp/test_monitor.pid"

CURRENT_PID=$(pgrep -x "$PROCESS_NAME")

# Если процесс не запущен — ничего не делаем
if [ -z "$CURRENT_PID" ]; then
    exit 0
fi

# Если прошлый PID сохранён и отличается от текущего — процесс перезапускался
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    if [ "$CURRENT_PID" != "$OLD_PID" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') Process $PROCESS_NAME restarted (old PID: $OLD_PID, new PID: $CURRENT_PID)" >> "$LOG_FILE"
    fi
fi

echo "$CURRENT_PID" > "$PID_FILE"

# Стучимся на сервер мониторинга
if ! curl -fsS -o /dev/null "$MONITORING_URL"; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') Monitoring server $MONITORING_URL is unavailable" >> "$LOG_FILE"
fi
