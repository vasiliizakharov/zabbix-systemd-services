#!/usr/bin/env bash
set -euo pipefail
rm -f /etc/zabbix/zabbix_agentd.d/userparameter_systemd.conf
rm -f /usr/local/bin/zbx_systemd.sh
systemctl restart zabbix-agent2 2>/dev/null || systemctl restart zabbix-agent 2>/dev/null || true
echo "Uninstalled."
