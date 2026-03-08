#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if ! docker compose ps --services --filter status=running | grep -q "wazuh-manager"; then
  echo "[WARN] wazuh-manager is not running yet."
  exit 0
fi

echo "[INFO] Applying Wazuh integration permissions..."
docker compose exec -T wazuh-manager /bin/bash -lc "chmod +x /var/ossec/integrations/custom-thehive /var/ossec/integrations/misp-enrich"

echo "[INFO] Wazuh setup completed."
