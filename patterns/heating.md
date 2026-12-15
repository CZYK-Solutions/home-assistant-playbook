# Heating

![Presence picks a preset and the preset sets the target per zone. How the target is reached depends on the way you heat: a setpoint on a boiler or heat pump, a valve per room, or heaters Home Assistant switches. A short safety list sits on top.](../images/heating.png)

Heating is where a smart home can save the most and annoy the most. Too clever, and the
house fights the person who just turned the heating up; too simple, and it heats an empty
house all day. This pattern keeps the decisions small and in plain words: how warm, where,
and why, and leaves the heating usable by hand at all times.

There are many ways to heat and to control it. Most homes already have a modulating boiler
or heat pump that reaches a setpoint by itself, often through a smart thermostat such as
Tado, Honeywell, Nest or Netatmo. Others add a valve on every radiator, or use heaters that
Home Assistant switches itself. The first part of this pattern is the same for all of
them. The last part, [Ways to heat](#ways-to-heat), says what Home Assistant does for each.

It builds on [Manual first](../conventions/manual-first.md),
[Source sensors](../conventions/source-sensors.md), [Notifications](../conventions/notifications.md)
and the [Presence](presence.md) and [Ventilation](ventilation.md) patterns.

The general principle underneath: [Smart is a layer, not a condition](https://solutions.czyk.nl/principles/smart-is-a-layer/). This page is how it works out in Home Assistant.

## In short

- **Presets with names**: Holiday, Away, Eco, Home and Comfort, each a temperature in a
  helper.
- **Presence picks the preset**: away means Away, asleep means Eco, home means Home. A
  change by hand wins until the situation changes.
- **Zones**: a warm living room, cooler bedrooms and the coolest hall. The difference also
  drives the air through the house.
- **One owner of the schedule**: the device's own schedule or Home Assistant, never both.
- **A window open pauses that room**.
- **Manual first**: on manual, Home Assistant changes nothing.
- **A short safety list**: no temperature reading, a fault, a room that does not get warm; more
  when Home Assistant switches the heaters itself.
- **Leave to the device what it does well**: a modulating boiler or heat pump gets a
  setpoint, not a burner.

## The full rules: the `ha-heating` skill

The complete rules, with the examples and the checklist, are the `ha-heating` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-heating/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
