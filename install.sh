#!/usr/bin/env bash
# Idempotent installer for zabbix-systemd-services.
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>

set -euo pipefail

if ! id zabbix >/dev/null 2>&1; then
  echo "ERROR: user 'zabbix' not found." >&2
  exit 1
fi

CONF_DIR=/etc/zabbix/zabbix_agentd.d
SCRIPT_DIR=/usr/local/bin
SELF=$(cd "$(dirname "$0")" && pwd)

install -d -m 0755 "$CONF_DIR"
install -m 0644 "$SELF/userparameter_systemd.conf" -t "$CONF_DIR/"
install -m 0755 "$SELF/scripts/zbx_systemd.sh" -t "$SCRIPT_DIR/"

if systemctl restart zabbix-agent2 2>/dev/null; then
  echo "Restarted zabbix-agent2"
elif systemctl restart zabbix-agent 2>/dev/null; then
  echo "Restarted zabbix-agent"
fi

echo "Installed."
