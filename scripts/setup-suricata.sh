#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "[INFO] Ensuring Suricata container is running..."
docker compose up -d suricata >/dev/null

echo "[INFO] Restarting Suricata to ensure latest rules are loaded..."
docker compose restart suricata >/dev/null

echo "[INFO] Suricata setup completed."
