# Home Assistant Playbook

Conventions, patterns, scripts and AI-agent skills for Home Assistant configurations that last.

This is how [CZYK. Solutions](https://solutions.czyk.nl) builds and maintains Home Assistant
setups for homes and off-grid vehicles, each with its own instance, all kept in git.
The playbook collects what turned out to work, written so you can use it in your own
configuration. For an illustrated overview of every part, see the
[project page](https://solutions.czyk.nl/projects/home-assistant-playbook/).

## Who it is for

You have more than a handful of automations, or more than one instance, and you want a
configuration you still understand a year from now. Take what is useful; nothing here depends
on the rest.

## Use it with your AI agent

Every convention and pattern here is also a skill on
[mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/). The skills
hold the full rules; the pages in this repository give the short version and the reasoning.
Add the server and your agent applies them while it works:

```bash
claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
```

## What you find here

| Part | What it covers |
| --- | --- |
| [Naming](conventions/naming.md) | Boundaries around concepts, starting specific, `_raw` sensors and storage; the full rules are the [`ha-naming` skill](https://mcp.czyk.nl/solutions/ha-playbook/) |
| [Packages per domain](conventions/packages.md) | From one file per concept to a folder per domain, public and internal sensors, who may read whom |
| [Source sensors](conventions/source-sensors.md) | One wrapper per external entity, so a new device means changing one line |
| [Manual first](conventions/manual-first.md) | A control mode per device, a short safety list, and automation that never takes the switch away |
| [UI and UX](conventions/ui-ux.md) | Calm dashboards: one question per card, fixed colours, status in words, screens in levels, physical controls |
| [Colours](conventions/colours.md) | Status colours with one meaning, fixed scales for temperature, humidity, air, power and charge, limits as helpers, one [Jinja file](templates/colours.jinja) |
| [Notifications](conventions/notifications.md) | Only when someone has to act: audiences, severity channels, fixed tags that clear themselves |
| [Backups](conventions/backups.md) | Git is not a backup, Home Assistant creates them, two places, the key in a password manager, a warning when the last one is too old |
| [Release](conventions/release.md) | Git as the source, one [script](scripts/release.sh) that commits UI changes, syncs, and decides between nothing, reload and restart |
| [AI agents](conventions/ai-agents.md) | One `AGENTS.md` with rules instead of a tour, links instead of copies, skills for procedures, hard boundaries, read-only live access, and a [template](templates/AGENTS.md) |

## Patterns

The conventions above are about how to build. A pattern is a model of the home itself, built
with those conventions, that most configurations end up needing.

| Pattern | What it covers |
| --- | --- |
| [Presence](patterns/presence.md) | One model with away, asleep, home and empty; intent wins over signals, carbon dioxide as a source instead of a level |
| [Ventilation](patterns/ventilation.md) | CO2 advice in plain words: thresholds as helpers, the highest room, steps, context, silent once followed, and a cooking and shower mode |
| [Heating](patterns/heating.md) | Presets with names picked by presence, zones, one owner of the schedule, a window that pauses the room, and what Home Assistant does for each way to heat: a setpoint, a valve per room, or heaters it switches itself |
| [Lighting](patterns/lighting.md) | The wall switch always works, scenes with names, presence and darkness switch them, motion only for passages, and a change by hand wins until the room is empty |
| [Energy and prices](patterns/energy.md) | One all-in price as a level in words, shift what can wait to the cheapest window that is still on time, own solar first, a battery only when it pays, and by hand always wins |
| [Security](patterns/security.md) | The alarm modes follow presence, triggers per mode, a silent and a loud response, always a code, a siren that stops, and a trial period before it is real |

The playbook grows step by step, as new conventions and patterns prove themselves in practice.

## Background

More about the approach, including how it applies domain-driven design to Home Assistant, is
on [solutions.czyk.nl](https://solutions.czyk.nl).

Related open-source ESPHome packages:

- [esphome-maxxfan-ir](https://github.com/CZYK-Solutions/esphome-maxxfan-ir)
- [esphome-plant-waterer](https://github.com/CZYK-Solutions/esphome-plant-waterer)
- [esphome-vevor-diesel-heater-ble](https://github.com/CZYK-Solutions/esphome-vevor-diesel-heater-ble)

## License

[MIT](LICENSE). Issues and suggestions are welcome; there is no support promise.
