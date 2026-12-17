#!/bin/bash
# Simple Health Check Script for STDE202 DevOps Project
# Checks Disk, Memory, CPU, and the app /health endpoint.
# Logs everything with timestamps and warns if thresholds are crossed.

set -u

LOG_FILE="/var/log/webapp/health_check.log"
HEALTH_URL="${HEALTH_URL:-http://127.0.0.1:8080/health}"

# Warning thresholds (in percent)
DISK_LIMIT=80
MEM_LIMIT=80
CPU_LIMIT=80

TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")
STATUS=0

# Ensure log directory exists; fall back to /tmp if not writable
if ! mkdir -p "$(dirname "$LOG_FILE")" 2>/dev/null || [ ! -w "$(dirname "$LOG_FILE")" ]; then
    LOG_FILE="/tmp/health_check.log"
fi

log_msg() {
    echo "[$TIMESTAMP] $1" | tee -a "$LOG_FILE"
}

# 1. Check Disk Usage (root partition %)
DISK_USED=$(df / | awk 'NR==2 {gsub("%",""); print $5}')
if [ "$DISK_USED" -ge "$DISK_LIMIT" ]; then
    log_msg "WARNING: Disk usage is high (${DISK_USED}% >= ${DISK_LIMIT}%)"
    STATUS=1
else
    log_msg "OK: Disk usage is ${DISK_USED}%"
fi

# 2. Check Memory Usage (%)
MEM_USED=$(free | awk '/Mem:/ {printf("%.0f", $3/$2 * 100)}')
if [ "$MEM_USED" -ge "$MEM_LIMIT" ]; then
    log_msg "WARNING: Memory usage is high (${MEM_USED}% >= ${MEM_LIMIT}%)"
    STATUS=1
else
    log_msg "OK: Memory usage is ${MEM_USED}%"
fi

# 3. Check CPU Usage (% busy from top/vmstat)
CPU_IDLE=$(vmstat 1 2 | tail -1 | awk '{print $15}')
CPU_USED=$((100 - CPU_IDLE))
if [ "$CPU_USED" -ge "$CPU_LIMIT" ]; then
    log_msg "WARNING: CPU usage is high (${CPU_USED}% >= ${CPU_LIMIT}%)"
    STATUS=1
else
    log_msg "OK: CPU usage is ${CPU_USED}%"
fi

# 4. Check Web App /health Endpoint
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$HEALTH_URL" || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
    log_msg "OK: App /health responded with HTTP $HTTP_CODE"
else
    log_msg "WARNING: App /health check failed (HTTP $HTTP_CODE from $HEALTH_URL)"
    STATUS=1
fi

exit "$STATUS"
