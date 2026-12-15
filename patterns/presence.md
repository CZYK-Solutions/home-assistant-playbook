# Presence

![Away and asleep come from something you do on purpose, and no sensor overrules them. Only then do the signals decide between home and empty. Everything else reads this one model instead of making its own guess.](../images/presence.png)

"Is someone home?" sounds like one question, but a configuration that grows ends up with
several answers to it. The climate card counts carbon dioxide, the energy forecast looks at
the last hour of consumption, the alarm knows you left. Sooner or later they disagree: the
climate card says someone is home while the alarm is set to away, because the CO2 from this
morning has not dropped yet.

This pattern describes one presence model that everything else reads.

It builds on [Source sensors](../conventions/source-sensors.md) and [Packages per domain](../conventions/packages.md), and
[Notifications](../conventions/notifications.md) and [Manual first](../conventions/manual-first.md) lean on it.

## In short

- **One model, four states**: away, asleep, home and empty. Every automation, card and
  forecast reads this sensor instead of its own guess.
- **Intent wins over signals.** Away and asleep come from something a person does on purpose:
  setting the alarm, an away switch, a sleep mode. No sensor can overrule them.
- **Signals only decide between home and empty**: recent activity, motion and
  carbon dioxide.
- **Carbon dioxide as a source, not a level**: count how fast people add it, not how high it is.
- **Leave out what runs without people**, such as a schedule or a timer.
- **A reason next to the state**, so you can see why the model thinks what it thinks.
- **A manual choice** next to Auto, for the days the model gets it wrong.

## The full rules: the `ha-presence` skill

The complete rules, with the examples and the checklist, are the `ha-presence` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/#ha-presence).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
