# Deployment security

This is an isolated lab. Do not use real incident data or expose management endpoints publicly.

- Generate distinct random database passwords and application secrets. Keep local configuration outside version control.
- Management ports bind to loopback. Use an SSH tunnel for remote administration.
- Before allowing remote Wazuh agents, configure authenticated enrollment and restrict agent ports to trusted networks.
- Elasticsearch authentication and TLS are not enabled in this baseline. Enabling them requires coordinated changes to Kibana, Logstash, TheHive and Cortex.
- Cortex uses the Docker socket, which grants powerful host access. Run this stack in a dedicated disposable VM; do not share the socket with production workloads.
- Review component support and image compatibility before upgrades. Pin tested image digests for reproducible releases.
- The CI checks syntax, Compose configuration and Git history for secrets; it does not prove that services start or integrations work.
- The MIT license covers original project material only; third-party components retain their own licenses.
