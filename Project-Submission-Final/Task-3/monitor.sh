#!/bin/bash
# ═══════════════════════════════════════════════════════════════
#  monitor.sh — Container Resource Monitor
#  CWL DevOps Internship Assignment | Task 3
#
#  Captures CPU & Memory usage of the Docker container
#  with timestamps and stores logs in /opt/container-monitor/logs/
# ═══════════════════════════════════════════════════════════════

# ── Configuration ────────────────────────────────────────────
CONTAINER_NAME="devops-container"
LOG_DIR="/opt/container-monitor/logs"
LOG_FILE="$LOG_DIR/monitor_$(date +%Y-%m-%d).log"
SEPARATOR="─────────────────────────────────────────────────────"

# ── Ensure log directory exists ───────────────────────────────
mkdir -p "$LOG_DIR"

# ── Timestamp ─────────────────────────────────────────────────
TIMESTAMP=$(date "+%Y-%m-%d %H:%M:%S")

# ── Check if container is running ─────────────────────────────
CONTAINER_STATUS=$(docker inspect --format='{{.State.Status}}' "$CONTAINER_NAME" 2>/dev/null)

if [ "$CONTAINER_STATUS" != "running" ]; then
    echo "[$TIMESTAMP] WARNING: Container '$CONTAINER_NAME' is not running (status: ${CONTAINER_STATUS:-not found})" >> "$LOG_FILE"
    exit 1
fi

# ── Fetch resource stats (no-stream = single snapshot) ────────
STATS=$(docker stats "$CONTAINER_NAME" --no-stream --format \
    "{{.CPUPerc}}|{{.MemUsage}}|{{.MemPerc}}|{{.NetIO}}|{{.BlockIO}}|{{.PIDs}}")

# ── Parse fields ──────────────────────────────────────────────
CPU_USAGE=$(echo "$STATS"   | cut -d'|' -f1)
MEM_USAGE=$(echo "$STATS"   | cut -d'|' -f2)
MEM_PERC=$(echo "$STATS"    | cut -d'|' -f3)
NET_IO=$(echo "$STATS"      | cut -d'|' -f4)
BLOCK_IO=$(echo "$STATS"    | cut -d'|' -f5)
PIDS=$(echo "$STATS"        | cut -d'|' -f6)

# ── Write structured log entry ────────────────────────────────
{
    echo "$SEPARATOR"
    echo "  TIMESTAMP   : $TIMESTAMP"
    echo "  CONTAINER   : $CONTAINER_NAME"
    echo "  CPU USAGE   : $CPU_USAGE"
    echo "  MEM USAGE   : $MEM_USAGE  ($MEM_PERC)"
    echo "  NETWORK I/O : $NET_IO"
    echo "  BLOCK  I/O  : $BLOCK_IO"
    echo "  PROCESSES   : $PIDS PIDs"
    echo "$SEPARATOR"
    echo ""
} >> "$LOG_FILE"

# ── Also write a CSV-format line for easy parsing ─────────────
CSV_FILE="$LOG_DIR/monitor_$(date +%Y-%m-%d).csv"

# Write CSV header if file doesn't exist
if [ ! -f "$CSV_FILE" ]; then
    echo "timestamp,container,cpu_percent,mem_usage,mem_percent,net_io,block_io,pids" >> "$CSV_FILE"
fi

echo "$TIMESTAMP,$CONTAINER_NAME,$CPU_USAGE,$MEM_USAGE,$MEM_PERC,$NET_IO,$BLOCK_IO,$PIDS" >> "$CSV_FILE"

exit 0
