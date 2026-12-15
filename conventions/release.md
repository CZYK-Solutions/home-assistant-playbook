# Release

![Changes from your editor and from the UI meet in git. The release looks at what came in and does the least that is needed: nothing, a reload or a restart, always after the config check.](../images/release.png)

With the configuration in git, changes come from two sides: from your editor (or an AI agent)
through a push, and from Home Assistant itself when you change something in the UI. A release
brings both together and makes the change live, with as little disruption as possible.

This page describes one command that does that, and the [script](../scripts/release.sh) that
implements it.

The general principle underneath: [Make change boring](https://solutions.czyk.nl/principles/make-change-boring/). This page is how it works out in Home Assistant.

## In short

- **Git is the source.** You edit anywhere and push; the Home Assistant machine pulls.
- **What Home Assistant wrote is committed first**, under a fixed message, so nothing made in the
  UI gets lost.
- **One command**: commit, `pull --rebase`, push, decide, check, apply.
- **The change decides**: documentation needs nothing, an automation needs a reload, a new
  integration needs a restart. When in doubt, restart.
- **Config check first**, before every reload or restart. If it fails, nothing happens.
- **Never half**: a failed rebase is aborted, not left behind.
- **A button in the UI** for the same command, and a sensor for the last successful sync.

## The full rules: the `ha-release` skill

The complete rules, with the examples and the checklist, are the `ha-release` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-release/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
