# Notifications

![A value only becomes a message once it has settled and someone has to act. Then it goes to an audience, not a phone, with a severity the recipient controls, and it disappears again by itself once the problem is gone.](../images/notifications.png)

A notification interrupts someone. That is its job, and also its cost: every message that
did not need to be sent makes the next one easier to ignore. This page describes how to
send fewer notifications that matter more.

It builds on [UI and UX](ui-ux.md) (calm by default, the quietest signal that still works)
and [Source sensors](source-sensors.md).

The general principle underneath: [Technology should give rest, not ask for attention](https://solutions.czyk.nl/principles/give-rest-not-attention/). This page is how it works out in Home Assistant.

## In short

- **Only when someone has to act**, and only to the people who can.
- **One script per audience** ("whoever is home", "the owner"); automations never name a
  phone.
- **Severity decides how loud**: info, warning and critical each get their own channel, so
  every person chooses on the phone itself how each level sounds.
- **A fixed tag per subject**: a new message replaces the old one, and the message
  disappears by itself once the problem is gone.
- **Trigger on a condition that has settled**, not on a raw value: a binary sensor with a
  delay and hysteresis.
- **Once**, not every five minutes. Only critical may repeat or escalate.
- **A button where the next step is obvious**: silence, navigate, turn off.

## The full rules: the `ha-notifications` skill

The complete rules, with the examples and the checklist, are the `ha-notifications` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-notifications/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
