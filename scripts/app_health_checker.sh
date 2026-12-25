#!/bin/bash

APP_URL="${1:-http://localhost:8080}"

echo "Checking application health for: $APP_URL"

HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$APP_URL")

if [ "$HTTP_STATUS" -ge 200 ] && [ "$HTTP_STATUS" -lt 400 ]; then
    echo "[UP] Application is healthy! (HTTP Status: $HTTP_STATUS)"
    exit 0
else
    echo "[DOWN] Application is unreachable or unhealthy! (HTTP Status: $HTTP_STATUS)"
    exit 1
fi
