# Source sensors

![Every external entity enters through one source sensor. Replace the device and you change one line; everything that reads the source sensor stays as it is.](../images/source-sensors.png)

Devices and integrations come and go. A sensor breaks and you buy another brand, an
integration is removed and added again, a firmware update renames its entities. If the
entity ID of that device appears in twenty templates and automations, each change means
searching the whole configuration.

A **source sensor** is a small template entity that wraps one external entity. Your own
logic reads only the source sensor. When the device changes, you change one line.

It builds on [Naming](naming.md) and [Packages per domain](packages.md).

The general principle underneath: [Flow runs one way](https://solutions.czyk.nl/principles/flow-runs-one-way/). This page is how it works out in Home Assistant.

## In short

- Every external entity (integration, device, MQTT, weather) enters your configuration
  through **one source sensor**.
- The external entity ID appears **only there**, in a `src_` variable.
- All other templates, automations and dashboards read the source sensor, never the
  external entity.
- The source sensor is the place to make the value clean: availability, unit, rounding,
  meaning of on and off.
- Keep all source sensors together, so one file shows everything your configuration
  depends on.

## The full rules: the `ha-source-sensors` skill

The complete rules, with the examples and the checklist, are the `ha-source-sensors` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-source-sensors/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
