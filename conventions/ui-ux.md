# UI and UX

![The overview stays quiet and only speaks up when something needs attention. Every tap goes one level deeper, and the technical part waits at the bottom.](../images/ui-ux.png)

A Home Assistant dashboard is not a control room. The people who live in the house want to
know whether everything is fine, and to change something now and then. The person who
built it also wants to debug it. One screen cannot serve both, and a dashboard that shows
everything helps nobody.

The guiding idea: **inform as little and as gently as possible, and only when it is
relevant.** The house should give rest, not attention. Whoever wants more, taps through and
gets more depth at every step.

This page collects what makes that work: a clear purpose, a few fixed meanings, and **screens that go from overview to detail, one level at a time, with the
technical part at the bottom.**

It builds on [Naming](naming.md) and [Manual first](manual-first.md).

The general principle underneath: [Technology should give rest, not ask for attention](https://solutions.czyk.nl/principles/give-rest-not-attention/). This page is how it works out in Home Assistant.

## In short

- **Calm by default.** Inform only when it is relevant, in the least intrusive way that
  works. Depth is there on demand, one tap at a time.
- The overview answers one question: **do I need to do something?** If not, it looks almost
  empty, and that is the point.
- **No news, no badge.** Badges only for something that needs attention.
- **Colours mean one thing everywhere**: green is fine, amber needs attention soon, red needs
  action now.
- **Status in words**, from a sensor that does the thinking; the dashboard computes nothing.
- **Screens in levels**: overview, friendly detail with the controls, settings, and the
  technical part at the bottom. Every link goes one level deeper.
- **Controls through the control mode**, plain words until the technical level, nothing
  twice, and only what does something in the current state.
- The best interface is often **no screen**: a wall switch, a button, an NFC tag.

## The full rules: the `ha-ui-ux` skill

The complete rules, with the examples and the checklist, are the `ha-ui-ux` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-ui-ux/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
