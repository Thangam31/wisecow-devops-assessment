#!/bin/bash

CPU_THRESHOLD=80
MEM_THRESHOLD=80
DISK_THRESHOLD=80
LOG_FILE="system_health.log"

log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

log_message "=== Starting System Health Check ==="

CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int($2 + $4)}')
if [ "$CPU_USAGE" -gt "$CPU_THRESHOLD" ]; then
    log_message "ALERT: High CPU usage detected: ${CPU_USAGE}% (Threshold: ${CPU_THRESHOLD}%)"
else
    log_message "OK: CPU usage is normal: ${CPU_USAGE}%"
fi

MEM_USAGE=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    log_message "ALERT: High Memory usage detected: ${MEM_USAGE}% (Threshold: ${MEM_THRESHOLD}%)"
else
    log_message "OK: Memory usage is normal: ${MEM_USAGE}%"
fi

DISK_USAGE=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    log_message "ALERT: High Disk usage detected: ${DISK_USAGE}% (Threshold: ${DISK_THRESHOLD}%)"
else
    log_message "OK: Disk usage is normal: ${DISK_USAGE}%"
fi

log_message "Top 5 Processes by CPU:"
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 | tee -a "$LOG_FILE"
