#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "[INFO] Checking TheHive and Cortex reachability..."
for _ in {1..60}; do
  if curl -fsS "http://localhost:9000" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

for _ in {1..60}; do
  if curl -fsS "http://localhost:9001" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

if grep -q "CHANGE_CORTEX_API_KEY" "$ROOT_DIR/thehive/application.conf"; then
  echo "[WARN] TheHive Cortex API key placeholder still set in thehive/application.conf"
fi

if grep -q "CHANGE_MISP_API_KEY" "$ROOT_DIR/thehive/application.conf"; then
  echo "[WARN] TheHive MISP API key placeholder still set in thehive/application.conf"
fi

echo "[INFO] TheHive setup completed (final API key wiring is manual)."
