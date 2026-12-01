#!/usr/bin/env bash

PROCESS_NAME="test"
MONITORING_URL="https://test.com/monitoring/test/api"
LOG_FILE="/var/log/monitoring.log"
PID_FILE="/tmp/test_monitor.pid"
#ищем процесс, берем первый если их несколько
CURRENT_PID=$(pgrep -x "$PROCESS_NAME" | head -n 1)

if [ -z "$CURRENT_PID" ]
then
  exit 0
fi
if [ -f "$PID_FILE" ]; then
    OLD_PID=$(cat "$PID_FILE")
    # проверяем чтобы не пустой был
    if [ -n "$OLD_PID" ] && [ "$CURRENT_PID" != "$OLD_PID" ]; then
      echo "$(date '+%Y-%m-%d %H:%M:%S') Process $PROCESS_NAME restarted (old PID: $OLD_PID, new PID: $CURRENT_PID)" >> "$LOG_FILE"
    fi
fi

echo "$CURRENT_PID" > "$PID_FILE"
#запрос на сервер
if ! curl -fsS --max-time 10 -o /dev/null "$MONITORING_URL"; then
    echo "$(date '+%Y-%m-%d %H:%M:%S') Monitoring server $MONITORING_URL is unavailable" >> "$LOG_FILE"
fi
