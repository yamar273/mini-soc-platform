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
  chmod 600 .env
  echo "[INFO] Created .env. Set unique database passwords and review configuration, then rerun."
  exit 1
fi

docker compose config --quiet

echo "[INFO] Pulling images..."
docker compose pull

echo "[INFO] Starting Mini-SOC stack..."
docker compose up -d

echo "[INFO] Running post-deployment setup scripts..."
bash "$ROOT_DIR/scripts/setup-wazuh.sh"
bash "$ROOT_DIR/scripts/setup-suricata.sh"
bash "$ROOT_DIR/scripts/setup-elk.sh"
bash "$ROOT_DIR/scripts/setup-thehive.sh"
bash "$ROOT_DIR/scripts/setup-misp.sh"

echo "[DONE] Mini-SOC platform deployed."
echo "- Kibana: http://localhost:5601"
echo "- TheHive: http://localhost:9000"
echo "- Cortex: http://localhost:9001"
echo "- MISP: http://localhost:8080"
echo "- Wazuh API: https://localhost:55000"
