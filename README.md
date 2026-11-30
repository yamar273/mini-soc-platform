# Mini-SOC Platform

> Experimental isolated lab only. Not production-ready. Elasticsearch authentication is disabled, Cortex has access to the Docker socket, and Wazuh enrollment requires a locally provisioned password. Do not expose this stack to untrusted networks. Use a dedicated lab VM.

Mini-SOC Platform is a Docker-based SOC stack for Ubuntu Server 22.04+ that integrates:

- **Wazuh** for SIEM and correlation
- **Suricata** for IDS/IPS detections
- **ELK Stack** (Elasticsearch, Logstash, Kibana) for log analytics and dashboards
- **TheHive** for incident response case management
- **Cortex** for automated analysis/responders
- **MISP** for threat intelligence and IOC feeds

## Architecture and Data Flow

1. **Suricata -> Wazuh**
   - Suricata writes `eve.json` into a shared volume.
   - Wazuh reads this file as JSON and applies custom SOC rules.

2. **Wazuh -> Elasticsearch**
   - Wazuh alert files are consumed by Logstash.
   - Logstash normalizes and forwards alerts to Elasticsearch.

3. **Elasticsearch -> Kibana**
   - Kibana visualizes `wazuh-alerts-*`, `suricata-eve-*`, and `misp-enrichment-*` indices.

4. **Wazuh -> TheHive**
   - Wazuh custom integration (`custom-thehive`) creates TheHive alerts for high-severity events.

5. **Cortex automation**
   - TheHive is configured to call Cortex analyzers/responders.

6. **MISP IOC feed + enrichment**
   - TheHive can consume MISP feeds.
   - Wazuh custom integration (`misp-enrich`) queries MISP for IOC hits and emits enrichment logs.

7. **TheHive <-> Cortex integration**
   - Configured in `thehive/application.conf` and `cortex/application.conf`.

8. **Wazuh <-> MISP enrichment**
   - Implemented via `wazuh/integrations/misp-enrich` with REST lookups to MISP.

## Project Structure

```text
mini-soc-platform/
+-- docker-compose.yml
+-- install.sh
+-- .env.example
+-- README.md
+-- wazuh/
¦   +-- wazuh-manager.conf
¦   +-- agent.conf
¦   +-- decoders/local_decoder.xml
¦   +-- rules/local_rules.xml
¦   +-- integrations/
¦       +-- custom-thehive
¦       +-- misp-enrich
+-- suricata/
¦   +-- suricata.yaml
¦   +-- rules/local.rules
+-- elk/
¦   +-- elasticsearch.yml
¦   +-- logstash.conf
¦   +-- kibana.yml
+-- thehive/
¦   +-- application.conf
+-- cortex/
¦   +-- application.conf
+-- misp/
¦   +-- config.php
+-- scripts/
¦   +-- install.sh
¦   +-- setup-wazuh.sh
¦   +-- setup-suricata.sh
¦   +-- setup-elk.sh
¦   +-- setup-thehive.sh
¦   +-- setup-misp.sh
+-- dashboards/
¦   +-- kibana-security-dashboard.json
+-- systemd/
    +-- mini-soc-platform.service
```

## Prerequisites

- Ubuntu Server 22.04+ (fresh or existing)
- Internet access to pull Docker images
- Minimum recommended resources:
  - 8 vCPU
  - 16 GB RAM
  - 100 GB disk

## Deploy Option A (Automated)

```bash
chmod +x install.sh scripts/*.sh
./install.sh
```

This script installs Docker if needed. On first run it creates `.env` and stops. Set unique database passwords and review all configuration placeholders before rerunning. Management ports bind to localhost by default. Remote Wazuh agents require an explicitly configured trusted bind address and firewall restrictions.

## Deploy Option B (Manual)

```bash
cp .env.example .env
# Edit .env and config placeholders before production use

docker compose pull
docker compose up -d

bash scripts/setup-wazuh.sh
bash scripts/setup-suricata.sh
bash scripts/setup-elk.sh
bash scripts/setup-thehive.sh
bash scripts/setup-misp.sh
```

## Service Endpoints

- Kibana: `http://localhost:5601`
- Elasticsearch API: `http://localhost:9200`
- Wazuh API: `https://localhost:55000`
- TheHive: `http://localhost:9000`
- Cortex: `http://localhost:9001`
- MISP: `http://localhost:8080`

## Required Post-Deployment Key Wiring

The following placeholders must be replaced with real API keys:

- `wazuh/wazuh-manager.conf`
  - `CHANGE_THEHIVE_API_KEY`
  - `CHANGE_MISP_API_KEY`
- `thehive/application.conf`
  - `CHANGE_CORTEX_API_KEY`
  - `CHANGE_MISP_API_KEY`
- `misp/config.php`
  - `CHANGE_CORTEX_API_KEY`

After key updates:

```bash
docker compose restart wazuh-manager thehive misp
bash scripts/setup-wazuh.sh
```

## Dashboard Import

Use Kibana UI:

1. Go to **Stack Management -> Saved Objects -> Import**
2. Import `dashboards/kibana-security-dashboard.json`

## Operational Verification

### Check health

```bash
docker compose ps
curl -s http://localhost:9200 | jq .
```

### Generate Suricata test signal

```bash
curl -H 'Host: testmyids.com' http://example.com || true
```

Then inspect events in Kibana or with:

```bash
docker compose logs --tail=200 wazuh-manager
docker compose logs --tail=200 logstash
```

## Systemd Service (Optional)

For boot persistence via native systemd:

1. Copy `systemd/mini-soc-platform.service` to `/etc/systemd/system/`
2. Update `WorkingDirectory` to your project path
3. Run:

```bash
sudo systemctl daemon-reload
sudo systemctl enable --now mini-soc-platform.service
```

## Security Hardening Checklist

- Provision a unique Wazuh enrollment password in `/var/ossec/etc/authd.pass` before allowing remote agents.
- Isolate Cortex and its Docker socket access in a dedicated lab VM.
- Enable Elasticsearch authentication and TLS before any non-lab deployment.
- Never commit edited configuration files containing real keys.

- Replace all placeholder secrets/API keys.
- Restrict exposed ports with firewall rules.
- Enable TLS for TheHive, Cortex, Kibana, and MISP.
- Move secrets from plain config files to Docker secrets or vault.
- Add backup/retention policies for Elasticsearch and MISP DB.

## Notes

- The stack is designed for lab and mini-SOC environments.
- Tune JVM heap and Suricata capture mode for production workloads.

## License

Original project code is licensed under MIT (see [LICENSE](LICENSE)). Third-party components retain their own licenses.

See [deployment security](docs/deployment-security.md) before starting the lab.
