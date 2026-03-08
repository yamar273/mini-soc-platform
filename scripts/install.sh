#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SUDO=""
if [[ "${EUID}" -ne 0 ]]; then
  SUDO="sudo"
fi

if [[ -f /etc/os-release ]]; then
  # shellcheck disable=SC1091
  source /etc/os-release
  if [[ "${ID}" != "ubuntu" ]]; then
    echo "[WARN] This installer is tested on Ubuntu 22.04+ (detected: ${ID})."
  fi
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "[INFO] Installing Docker Engine and Compose plugin..."
  $SUDO apt-get update
  $SUDO apt-get install -y docker.io docker-compose-plugin curl jq ca-certificates
fi

$SUDO systemctl enable --now docker

if [[ ! -f .env && -f .env.example ]]; then
  cp .env.example .env
  echo "[INFO] Created .env from .env.example. Update API keys and secrets."
fi

echo "[INFO] Pulling images..."
docker compose pull

echo "[INFO] Starting Mini-SOC stack..."
docker compose up -d

echo "[INFO] Running post-deployment setup scripts..."
bash "$ROOT_DIR/scripts/setup-wazuh.sh" || true
bash "$ROOT_DIR/scripts/setup-suricata.sh" || true
bash "$ROOT_DIR/scripts/setup-elk.sh" || true
bash "$ROOT_DIR/scripts/setup-thehive.sh" || true
bash "$ROOT_DIR/scripts/setup-misp.sh" || true

echo "[DONE] Mini-SOC platform deployed."
echo "- Kibana: http://<server-ip>:5601"
echo "- TheHive: http://<server-ip>:9000"
echo "- Cortex: http://<server-ip>:9001"
echo "- MISP: http://<server-ip>:8080"
echo "- Wazuh API: https://<server-ip>:55000"
