#!/usr/bin/env bash
# ==============================================================================
# EMS Health Verification Script (Linux & macOS)
# ==============================================================================

AI_PORT="${EMS_AI_PORT:-8000}"
API_PORT="${EMS_API_PORT:-4000}"
WEB_PORT="${EMS_WEB_PORT:-3000}"

echo ""
echo "================================================================="
echo "   Educational Management System (EMS) - Health Verification     "
echo "================================================================="
printf "%-30s %-8s %-10s %-20s\n" "Service" "Port" "Status" "Details"
printf "%-30s %-8s %-10s %-20s\n" "-------" "----" "------" "-------"

# FastAPI AI
if curl -sf "http://127.0.0.1:${AI_PORT}/health" >/dev/null 2>&1; then
  printf "%-30s %-8s %-10s %-20s\n" "FastAPI AI Microservice" "${AI_PORT}" "UP" "HTTP 200 OK"
else
  printf "%-30s %-8s %-10s %-20s\n" "FastAPI AI Microservice" "${AI_PORT}" "DOWN" "Unreachable"
fi

# NestJS API
if curl -sf "http://127.0.0.1:${API_PORT}/api/v1/health" >/dev/null 2>&1; then
  printf "%-30s %-8s %-10s %-20s\n" "NestJS Backend API" "${API_PORT}" "UP" "HTTP 200 OK"
else
  printf "%-30s %-8s %-10s %-20s\n" "NestJS Backend API" "${API_PORT}" "DOWN" "Unreachable"
fi

# Next.js Web
if curl -sf "http://127.0.0.1:${WEB_PORT}" >/dev/null 2>&1; then
  printf "%-30s %-8s %-10s %-20s\n" "Next.js Frontend Web" "${WEB_PORT}" "UP" "HTTP 200 OK"
else
  printf "%-30s %-8s %-10s %-20s\n" "Next.js Frontend Web" "${WEB_PORT}" "DOWN" "Unreachable"
fi

echo "================================================================="
echo ""
