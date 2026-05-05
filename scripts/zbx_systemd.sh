#!/usr/bin/env bash
# systemd helper for Zabbix.
# Usage:
#   zbx_systemd.sh discovery [pattern]   LLD with optional shell glob
#   zbx_systemd.sh active <name>         1 if ActiveState=active else 0
#   zbx_systemd.sh substate <name>       SubState text
#   zbx_systemd.sh restarts <name>       NRestarts integer
#   zbx_systemd.sh memory <name>         MemoryCurrent bytes
#   zbx_systemd.sh failed_count          number of failed units
# Author: Vasilii Zakharov <vasiliiazakharov@gmail.com>

set -euo pipefail

mode="${1:-}"
arg="${2:-*.service}"

discovery() {
  local pattern="${arg:-*.service}"
  local first=1
  printf '{"data":['
  while IFS= read -r unit; do
    [[ -z "$unit" ]] && continue
    if [[ $first -eq 1 ]]; then first=0; else printf ','; fi
    printf '{"{#UNIT}":"%s"}' "$unit"
  done < <(systemctl list-units --type=service --all --no-legend --plain "$pattern" 2>/dev/null \
            | awk '{print $1}')
  printf ']}\n'
}

show_field() {
  local unit="$1" field="$2"
  systemctl show -p "$field" --value "$unit" 2>/dev/null
}

active() {
  local v
  v=$(show_field "$arg" ActiveState)
  [[ "$v" == "active" ]] && echo 1 || echo 0
}

substate() {
  show_field "$arg" SubState
}

restarts() {
  local v
  v=$(show_field "$arg" NRestarts)
  echo "${v:-0}"
}

memory() {
  local v
  v=$(show_field "$arg" MemoryCurrent)
  # systemd reports "[not set]" as 18446744073709551615; treat as 0.
  if [[ -z "$v" || "$v" == "[not set]" || "$v" == "18446744073709551615" ]]; then
    echo 0
  else
    echo "$v"
  fi
}

failed_count() {
  systemctl list-units --type=service --state=failed --no-legend --plain 2>/dev/null | wc -l
}

case "$mode" in
  discovery)    discovery ;;
  active)       active ;;
  substate)     substate ;;
  restarts)     restarts ;;
  memory)       memory ;;
  failed_count) failed_count ;;
  *) echo "usage: $0 {discovery|active|substate|restarts|memory|failed_count} [arg]" >&2; exit 2 ;;
esac
