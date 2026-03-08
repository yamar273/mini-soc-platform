#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "[INFO] Waiting for Elasticsearch..."
for _ in {1..60}; do
  if curl -fsS "http://localhost:9200" >/dev/null 2>&1; then
    break
  fi
  sleep 2
done

curl -fsS -X PUT "http://localhost:9200/_index_template/wazuh-alerts-template" \
  -H "Content-Type: application/json" \
  -d '{
    "index_patterns": ["wazuh-alerts-*"],
    "priority": 100,
    "template": {
      "settings": {"number_of_shards": 1, "number_of_replicas": 0}
    }
  }' >/dev/null || true

curl -fsS -X PUT "http://localhost:9200/_index_template/suricata-template" \
  -H "Content-Type: application/json" \
  -d '{
    "index_patterns": ["suricata-eve-*"],
    "priority": 100,
    "template": {
      "settings": {"number_of_shards": 1, "number_of_replicas": 0}
    }
  }' >/dev/null || true

curl -fsS -X PUT "http://localhost:9200/_index_template/misp-enrichment-template" \
  -H "Content-Type: application/json" \
  -d '{
    "index_patterns": ["misp-enrichment-*"],
    "priority": 100,
    "template": {
      "settings": {"number_of_shards": 1, "number_of_replicas": 0}
    }
  }' >/dev/null || true

echo "[INFO] ELK setup completed."
