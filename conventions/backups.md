# Backups

![Home Assistant creates the backups, they live in two places, and the key lives somewhere else again. You watch the result, not the schedule: the owner only hears about it when the last successful backup is too old.](../images/backups.png)

A backup only counts if you can restore it: on new hardware, on a bad day, without the
old machine. This page describes a setup that needs no attention while it works and tells
you when it stops working.

It builds on [Source sensors](source-sensors.md) and [Notifications](notifications.md).

## In short

- **Git is not a backup.** It holds your YAML, not the state Home Assistant keeps for you.
- **Home Assistant makes the backups**, on a schedule. Anything else only copies them
  somewhere.
- **Two places**: one on the machine, one off it. One copy is not a backup.
- **The encryption key lives in your password manager.** Without it, an encrypted backup is
  just noise.
- **Watch the result, not the schedule**: one sensor for "last successful backup", one
  notification to the owner when it is too old.
- **Restore once**, before you need to.

## The full rules: the `ha-backups` skill

The complete rules, with the examples and the checklist, are the `ha-backups` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/#ha-backups).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
