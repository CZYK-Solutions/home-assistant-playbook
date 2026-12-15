# Colours

![Status colours mean the same everywhere and are the only colours on the overview. Measured values get a fixed scale on the detail screens, with comfortable always green, and the limits live in helpers instead of in each card.](../images/colours.png)

A colour is read before any number. That makes it the quickest signal on a dashboard, and
the easiest one to make meaningless: if green means "fine" on one card and "charging" on
the next, people stop trusting colours altogether.

This page gives fixed colour scales for the values that show up on most dashboards, and a
[Jinja file](../templates/colours.jinja) that implements them, so every card uses the same
colours for the same meaning.

It builds on [UI and UX](ui-ux.md) (calm by default, colours with one meaning).

## In short

- **Status colours mean one thing everywhere**: green fine, amber attention soon, red action
  now. On the overview, these are the only colours.
- **Scales for measured values**: temperature, humidity, power and state of charge each get a
  fixed scale, used on detail screens.
- **Comfortable is green** on every scale, so "all green" still means "all fine".
- **Thresholds are helpers**, not numbers in a card: a camper and a house need different
  limits, and you change them in the UI.
- **One place for the colours**: a Jinja file with one macro per scale; cards call the macro.
- **Grey means off or idle**, never a problem.

## The full rules: the `ha-colours` skill

The complete rules, with the examples and the checklist, are the `ha-colours` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-colours/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
