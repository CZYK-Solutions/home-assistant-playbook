# Ventilation

![The room with the most carbon dioxide decides how much to open. Indoor spreads the air to a fresher room, outdoor brings in new air, and either only works when a temperature difference, wind or a fan moves it.](../images/ventilation.png)

Fresh air is the part of the indoor climate people notice last: carbon dioxide rises slowly,
and by the time the room feels stuffy, concentration and sleep have already suffered. A
CO2 meter makes it visible. This pattern turns that number into advice someone can act on,
and leaves the windows to the people who live there.

It builds on [Colours](../conventions/colours.md), [Manual first](../conventions/manual-first.md),
[Notifications](../conventions/notifications.md) and the [Presence](presence.md) pattern.

The general principle underneath: [Measure before you decide](https://solutions.czyk.nl/principles/measure-before-you-decide/). This page is how it works out in Home Assistant.

## In short

- **Advice, not automation**: windows and doors are for people. Only a fan or mechanical
  ventilation is switched, and it has a control mode like any other device.
- **Two thresholds as helpers**: "good up to" and "ventilate from", with sensible defaults.
- **The highest room, not the average**: one full bedroom disappears in an average.
- **Steps instead of one alarm**: the further above "good", the more to open.
- **Context in the advice**: cold outside means a short airing; air that is already
  improving needs nothing; a fresher room next door may be enough.
- **Indoor or outdoor**: an inner door spreads the air that is there, a window or outside
  door brings in new air; both need a temperature difference, wind or a fan to move it.
- **Silent when it is already done**: an open window or fast-falling CO2 means the advice
  was followed.
- **Cooking and showering get their own mode**: a quick rise switches a fan to extract for a
  while, and back when the air is clean.
- **Humidity relative to the rooms around it**: not a fixed percentage, which in a damp
  climate makes a bathroom fan run all day.

## The full rules: the `ha-ventilation` skill

The complete rules, with the examples and the checklist, are the `ha-ventilation` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-ventilation/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
