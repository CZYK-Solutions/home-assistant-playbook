# Packages per domain

![Start in the UI and move to code when it grows: first one file per concept, then a folder per domain. Each domain keeps a small public surface, and dependencies run one way.](../images/packages.png)

Once a configuration has more than a few dozen entities, `configuration.yaml`,
`automations.yaml` and the UI helpers stop telling you what belongs together.
[Packages](https://www.home-assistant.io/docs/configuration/packages/) let you keep
everything about one concept in one file: its helpers, template sensors, automations and
scripts. This page describes how to grow from a single package to a structure of domains
that still reads clearly after years.

It builds on [Naming](naming.md): a boundary around a concept, and names that start
specific.

## In short

- **Start in the UI**, move to code when it grows.
- **One file per concept** when you move to code: `packages/battery.yaml` holds everything about the
  battery.
- When related concepts pile up, group them in a **folder per domain** (`energy/`,
  `climate/`, `security/`). The prefix of an entity follows the folder path.
- Each domain has a small **public surface**: the sensors other domains and dashboards may
  use. Everything else is internal.
- Write down **which domain may read which**, so dependencies stay one-way.
- Keep the whole configuration in YAML, so a fresh install works without clicking things
  back together.

## The full rules: the `ha-packages` skill

The complete rules, with the examples and the checklist, are the `ha-packages` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/#ha-packages).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
