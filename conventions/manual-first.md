# Manual first

![Automation is a layer on top of things that already work by hand. Your choice per device wins over automation, and only a short safety list wins over your choice.](../images/manual-first.png)

Everything in the house must work by hand. Automation is a layer on top, and for every
device there is a way back to a state where the smart part stays out of the way.

That sounds obvious, until an automation switches the bathroom fan off a minute after you
turned it on, a thermostat overrules the panel on the heater, or the only way to stop a
controller is to pull its plug.

It also matters when the smart part is gone. The server crashes, the internet goes down,
an update breaks an integration, the Wi-Fi drops: the lights, the heating and the fan still
have to work, with their own switches, panels and remotes. Never build something that can
only be operated through Home Assistant.

This page describes a small pattern for both: a **control mode per device**.

It builds on [Naming](naming.md) and [Packages per domain](packages.md).

The general principle underneath: [Smart is a layer, not a condition](https://solutions.czyk.nl/principles/smart-is-a-layer/). This page is how it works out in Home Assistant.

## In short

- Every device that automations control gets a **control mode**: Auto, plus one or more
  manual states.
- Every automation that drives the device **checks the mode first**.
- A short **safety list** is the only thing that wins over a manual choice.
- The mode **never returns to Auto by itself**. Instead, make visible what is not on Auto.
- Logic that runs on the device itself (an ESP, a thermostat) gets its own switch that
  follows the mode and remembers it.
- A choice made **on the device** is not overwritten: send commands only when something
  changes in Home Assistant.
- Every device keeps working **without Home Assistant**: its own switch, panel or remote,
  and device-side logic that does not depend on the server.

## The full rules: the `ha-manual-first` skill

The complete rules, with the examples and the checklist, are the `ha-manual-first` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-manual-first/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
