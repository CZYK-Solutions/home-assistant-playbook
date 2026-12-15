# Security

![The alarm mode follows presence: off at home, night when asleep, away when away. Each mode has its own triggers, and a trigger gets a silent or a loud response. Cameras record only when armed and the clips leave the house right away. Devices live on their own network and are off when not needed. There is always a code, the siren always stops, and a new alarm starts with a trial period.](../images/security.png)

An alarm that goes off by mistake is worse than no alarm: after the second false alarm people
stop arming it. This pattern keeps security calm and predictable: the alarm follows the
situation people are already in, only the right sensors count in each mode, and nothing is
loud until it has proven itself.

It builds on [Manual first](../conventions/manual-first.md),
[Notifications](../conventions/notifications.md), [Lighting](lighting.md) and the
[Presence](presence.md) pattern.

## In short

- **The alarm panel is the source of truth** for away and asleep; presence follows it.
- **Modes in plain words**: Off, Night, Away, and Away without alarm.
- **Triggers per mode**: at night only the outside and the doors; when away also the windows and
  motion inside.
- **Silent or loud**: record and notify first; the siren only where it helps.
- **Record only when armed**, and move the clips off the machine right away.
- **Devices on their own network**, and without power when they are not needed.
- **Always a code**: on the panel, a keypad or a key tag. A logged-in dashboard may fill it in.
- **Delays**: time to leave and time to come in.
- **A siren that stops**: a time limit, and a stop button.
- **A trial period first**: no siren and no notifications until the false alarms are gone.

## The full rules: the `ha-security` skill

The complete rules, with the examples and the checklist, are the `ha-security` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/#ha-security).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
