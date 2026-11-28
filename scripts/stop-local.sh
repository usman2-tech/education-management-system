#!/usr/bin/env bash
# ==============================================================================
# EMS Local Stack Shutdown Script (Linux & macOS)
# Safely stops verified EMS processes
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"

PID_FILE="${SCRIPT_DIR}/.ems_pids"

echo "================================================================="
echo "  Stopping Educational Management System (EMS) Local Services    "
echo "================================================================="

if [ -f "${PID_FILE}" ]; then
  while IFS=: read -r svc pid; do
    if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
      echo "Stopping $svc (PID: $pid)..."
      kill -TERM "$pid" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
      echo "  ✔ Stopped $svc"
    fi
  done < "${PID_FILE}"
  rm -f "${PID_FILE}"
fi

# Fallback check on ports 3000, 4000, 8000
for port in 3000 4000 8000; do
  pids=$(lsof -Pi :${port} -sTCP:LISTEN -t 2>/dev/null || true)
  for pid in $pids; do
    if [ -n "$pid" ]; then
      cmd=$(ps -p "$pid" -o cmd= 2>/dev/null || true)
      if echo "$cmd" | grep -qE "apps/(api|web|ai-service)|next|nest|uvicorn"; then
        echo "Stopping verified EMS process on port ${port} (PID: ${pid})..."
        kill -TERM "$pid" 2>/dev/null || kill -KILL "$pid" 2>/dev/null || true
      fi
    fi
  done
done

echo "================================================================="
echo "  EMS local services stopped successfully.                       "
echo "================================================================="
