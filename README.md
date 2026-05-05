# zabbix-systemd-services

Zabbix 7.0 template that discovers `systemd` units and tracks
ActiveState / SubState / NRestarts / MemoryCurrent for each one.

## What it monitors

- LLD of services matching `{$SYSTEMD.SERVICES.MASK}` (defaults to all)
- ActiveState as `0`/`1`
- SubState as text (`running`, `dead`, `failed`, `exited`, ...)
- NRestarts (counter)
- MemoryCurrent (bytes)
- Total failed units on the host

## Requirements

- Zabbix agent 5.0+ on a systemd-based Linux distribution
- `systemctl` available to the agent process

## Install

```sh
sudo ./install.sh
```

Then import `template/template.yaml` in the Zabbix UI.

## Items

- `systemd.service.discovery[mask]` (LLD)
- `systemd.service.active[name]`
- `systemd.service.substate[name]`
- `systemd.service.restarts[name]`
- `systemd.service.memory[name]`
- `systemd.units.failed.count`

## Triggers

See [docs/triggers.md](docs/triggers.md).

## Macros

| Macro | Default |
|-------|---------|
| `{$SYSTEMD.SERVICES.MASK}` | `*.service` |
| `{$SYSTEMD.RESTART.LIMIT}` | `5` |
| `{$SYSTEMD.MEMORY.HIGH.BYTES}` | `1073741824` |

Override `{$SYSTEMD.SERVICES.MASK}` per host to limit discovery, e.g.
`nginx*.service mariadb*.service`.

## Troubleshooting

- `systemctl show` returns empty: ensure the agent runs as a user with
  read access to the system bus (default for Zabbix agent on most distros).
- LLD finds zero units: check that the mask reaches `systemctl list-units`
  unchanged. Spaces inside Zabbix macros must be quoted at the host level.

## License

MIT — see [LICENSE](LICENSE).
