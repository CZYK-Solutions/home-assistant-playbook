# Lighting

![Scenes with names, made in the light system's app, set the light for a moment. Presence and darkness switch between them, motion only lights the passages, and the app and the wall switch always work. A change by hand wins until the room is empty.](../images/lighting.png)

Light is the part of a smart home people touch most often, so it is where clever automation
annoys the quickest: a lamp that goes off while someone reads, a bright light at three in the
morning, a wall switch that no longer does what it says. This pattern keeps light simple:
named moments instead of percentages, automation only where nobody has to think about it, and
a switch that always works.

It builds on [Manual first](../conventions/manual-first.md),
[UI and UX](../conventions/ui-ux.md) and the [Presence](presence.md) pattern.

The general principle underneath: [Smart is a layer, not a condition](https://solutions.czyk.nl/principles/smart-is-a-layer/). This page is how it works out in Home Assistant.

## In short

- **The switch on the wall always works**: with or without Home Assistant.
- **Scenes named after moments, made in the light system's app**: Day, Evening, Night, Cleaning. Home
  Assistant activates them; the app and a wall button still work without it.
- **Presence switches the scene**: asleep fades to Night, away fades everything out, coming
  home in the dark turns on a soft light.
- **Dark is measured, not a time**: the sun's elevation or a light sensor.
- **Motion only for passages**: hall, bathroom, outside. Never in a room where people sit
  still.
- **At night, never bright**: motion at night gives a dim, warm light.
- **A change by hand wins** until the room is empty.
- **Fade, do not switch**: light that goes off slowly does not startle.

## The full rules: the `ha-lighting` skill

The complete rules, with the examples and the checklist, are the `ha-lighting` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-lighting/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
