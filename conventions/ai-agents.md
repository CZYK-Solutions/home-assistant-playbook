# AI agents

![The agent starts from rules in layers, with the most local file winning. It may look at the running system, but only reads; every change goes through git and a release, so it stays visible in history.](../images/ai-agents.png)

An AI coding agent can write a template sensor, a package or a dashboard in seconds. It also
writes them with the same confidence when it has misunderstood your setup. The difference is
almost never the model; it is what the agent knows about *your* configuration before it
starts.

This page describes how to give an agent that knowledge once, in the repository, so every
session starts from the same rules. It applies to any agent that reads instructions from the
repository (Claude Code, Codex, Cursor, Copilot and others).

## In short

- **One instruction file in the repository root**, `AGENTS.md`. Other tool-specific files
  (`CLAUDE.md`, `.cursorrules`) only point to it.
- **Rules, not a tour.** The agent can read the code; write down what the code does not say.
- **Link, do not copy.** Generic conventions live in one place (for example this playbook);
  the repository adds what is specific to it.
- **Layers**: a shared file for all your instances, a file per repository, a file per folder
  where it matters. The most local file wins.
- **Skills for procedures** that come back: a release, a dashboard review, a migration.
- **Hard boundaries**: secrets, UI storage, deleting things, restarting. Written down, not
  assumed.
- **Read-only live access** by default. Changes go through git and a release.
- **Plan first for large changes**, fix small things directly, and always say what was not
  tested.

## The full rules: the `ha-ai-agents` skill

The complete rules, with the examples and the checklist, are the `ha-ai-agents` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-ai-agents/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
