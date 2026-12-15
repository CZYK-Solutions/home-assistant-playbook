# Home Assistant Playbook

Scripts and templates for Home Assistant configurations that last, by
[CZYK. Solutions](https://solutions.czyk.nl).

The playbook itself, its conventions and patterns, lives as skills on
[mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/). Every skill
has its own page you can read, and your AI agent applies them while it works once you add the
server:

```bash
claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
```

For an illustrated overview of every part, see the
[project page](https://solutions.czyk.nl/projects/home-assistant-playbook/).

## What is in this repository

| File | What it is | Skill |
| --- | --- | --- |
| [`scripts/release.sh`](scripts/release.sh) | One command that commits UI changes, syncs with git and decides between nothing, a reload and a restart | [`ha-release`](https://mcp.czyk.nl/solutions/ha-playbook/ha-release/) |
| [`templates/colours.jinja`](templates/colours.jinja) | A Jinja macro per colour scale: status, temperature, humidity, air, power and charge | [`ha-colours`](https://mcp.czyk.nl/solutions/ha-playbook/ha-colours/) |
| [`templates/AGENTS.md`](templates/AGENTS.md) | A short `AGENTS.md` for the root of a Home Assistant configuration | [`ha-ai-agents`](https://mcp.czyk.nl/solutions/ha-playbook/ha-ai-agents/) |

## The skills

| Skill | What it covers |
| --- | --- |
| [`ha-naming`](https://mcp.czyk.nl/solutions/ha-playbook/ha-naming/) | Names after a concept, start specific, `_raw` sensors |
| [`ha-packages`](https://mcp.czyk.nl/solutions/ha-playbook/ha-packages/) | A folder per domain, public and internal sensors |
| [`ha-source-sensors`](https://mcp.czyk.nl/solutions/ha-playbook/ha-source-sensors/) | One wrapper per external entity |
| [`ha-manual-first`](https://mcp.czyk.nl/solutions/ha-playbook/ha-manual-first/) | A control mode per device; automation never takes the switch away |
| [`ha-ui-ux`](https://mcp.czyk.nl/solutions/ha-playbook/ha-ui-ux/) | Calm dashboards, screens in levels |
| [`ha-colours`](https://mcp.czyk.nl/solutions/ha-playbook/ha-colours/) | Status colours with one meaning, fixed scales |
| [`ha-notifications`](https://mcp.czyk.nl/solutions/ha-playbook/ha-notifications/) | Only when someone has to act |
| [`ha-backups`](https://mcp.czyk.nl/solutions/ha-playbook/ha-backups/) | Git is not a backup; two places, a warning when too old |
| [`ha-release`](https://mcp.czyk.nl/solutions/ha-playbook/ha-release/) | Git as the source, one release script |
| [`ha-ai-agents`](https://mcp.czyk.nl/solutions/ha-playbook/ha-ai-agents/) | One `AGENTS.md` with rules, links instead of copies |
| [`ha-presence`](https://mcp.czyk.nl/solutions/ha-playbook/ha-presence/) | Away, asleep, home and empty in one model |
| [`ha-ventilation`](https://mcp.czyk.nl/solutions/ha-playbook/ha-ventilation/) | CO2 advice in plain words, a cooking and shower mode |
| [`ha-heating`](https://mcp.czyk.nl/solutions/ha-playbook/ha-heating/) | Presets picked by presence, zones, a short safety list |
| [`ha-lighting`](https://mcp.czyk.nl/solutions/ha-playbook/ha-lighting/) | The wall switch always works, scenes with names |
| [`ha-energy`](https://mcp.czyk.nl/solutions/ha-playbook/ha-energy/) | One all-in price, shift what can wait to the cheapest window |
| [`ha-security`](https://mcp.czyk.nl/solutions/ha-playbook/ha-security/) | Alarm modes follow presence, a siren that stops |

The convention and pattern pages that used to be here are in the history of this repository,
up to [40b2619](https://github.com/CZYK-Solutions/home-assistant-playbook/tree/40b2619).

## License

[MIT](LICENSE). Issues and suggestions are welcome; there is no support promise.
