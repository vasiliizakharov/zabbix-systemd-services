# Triggers

| Name | Severity | Condition |
|------|----------|-----------|
| systemd: there are failed units | Warning | `failed.count > 0` |
| {#UNIT}: not active | Average | `active[{#UNIT}] = 0` |
| {#UNIT}: failed state | High | `substate[{#UNIT}] = "failed"` |
| {#UNIT}: restart spike | Warning | `change(restarts[{#UNIT}]) > {$SYSTEMD.RESTART.LIMIT}` |

## Filtering

The discovery key takes a shell glob as its only argument:

- `{$SYSTEMD.SERVICES.MASK}` = `*.service` — every unit (default)
- `{$SYSTEMD.SERVICES.MASK}` = `nginx*.service` — only nginx units
- `{$SYSTEMD.SERVICES.MASK}` = `mysql*.service mariadb*.service` —
  multiple globs (passed verbatim to `systemctl list-units`)

Pair with LLD filters to whitelist or blacklist specific units inside the
template.
