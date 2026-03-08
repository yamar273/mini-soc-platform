#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "[INFO] Waiting for MISP service..."
for _ in {1..90}; do
  if curl -fsS "http://localhost:8080/users/login" >/dev/null 2>&1; then
    break
  fi
  sleep 3
done

if grep -q "CHANGE_ME" "$ROOT_DIR/misp/config.php"; then
  echo "[WARN] MISP config placeholders are still present in misp/config.php"
fi

echo "[INFO] MISP setup completed."
