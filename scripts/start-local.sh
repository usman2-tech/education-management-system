#!/usr/bin/env bash
# ==============================================================================
# EMS Local Stack Startup Script (Linux & macOS)
# Safely starts PostgreSQL, Redis, FastAPI AI, NestJS API, and Next.js Web
# ==============================================================================

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${ROOT_DIR}"

PG_PORT="${EMS_PG_PORT:-5433}"
AI_PORT="${EMS_AI_PORT:-8000}"
API_PORT="${EMS_API_PORT:-4000}"
WEB_PORT="${EMS_WEB_PORT:-3000}"

if [ "${PG_PORT}" = "5432" ]; then
  echo "SAFETY WARNING: Port 5432 is often occupied by host PostgreSQL. Consider using EMS_PG_PORT=5433."
fi

echo "================================================================="
echo "  Starting Educational Management System (EMS) Local Services    "
echo "================================================================="
echo "  Root: ${ROOT_DIR}"
echo "  Target Ports: PG=${PG_PORT} | AI=${AI_PORT} | API=${API_PORT} | WEB=${WEB_PORT}"
echo ""

PID_FILE="${SCRIPT_DIR}/.ems_pids"
touch "${PID_FILE}"

# 1. FastAPI AI Service
echo "[1/3] Starting FastAPI AI Microservice on port ${AI_PORT}..."
if lsof -Pi :${AI_PORT} -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "  ✔ AI Service is already running on port ${AI_PORT}."
else
  PYTHON_BIN="${AI_PYTHON:-apps/ai-service/.venv/bin/python}"
  if [ ! -f "${PYTHON_BIN}" ]; then
    PYTHON_BIN="python3"
  fi
  (cd apps/ai-service && ${PYTHON_BIN} -m uvicorn src.main:app --host 127.0.0.1 --port ${AI_PORT}) >/dev/null 2>&1 &
  AI_PID=$!
  echo "ai:${AI_PID}" >> "${PID_FILE}"
  echo "  ✔ AI Service started (PID: ${AI_PID})."
fi

# 2. NestJS Backend API
echo "[2/3] Starting NestJS Backend API on port ${API_PORT}..."
if lsof -Pi :${API_PORT} -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "  ✔ NestJS API is already running on port ${API_PORT}."
else
  npm run start:dev --workspace=apps/api >/dev/null 2>&1 &
  API_PID=$!
  echo "api:${API_PID}" >> "${PID_FILE}"
  echo "  ✔ NestJS API startup initiated (PID: ${API_PID})."
fi

# 3. Next.js Frontend Web
echo "[3/3] Starting Next.js Frontend on port ${WEB_PORT}..."
if lsof -Pi :${WEB_PORT} -sTCP:LISTEN -t >/dev/null 2>&1; then
  echo "  ✔ Next.js Web is already running on port ${WEB_PORT}."
else
  npm run dev:web >/dev/null 2>&1 &
  WEB_PID=$!
  echo "web:${WEB_PID}" >> "${PID_FILE}"
  echo "  ✔ Next.js Frontend startup initiated (PID: ${WEB_PID})."
fi

echo ""
echo "================================================================="
echo "  All services initiated. Run ./scripts/check-health.sh to verify."
echo "================================================================="
