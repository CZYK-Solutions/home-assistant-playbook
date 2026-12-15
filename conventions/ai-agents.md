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

## What goes in the file

An agent reads your YAML well. What it cannot read is *why* things are the way they are, and
what you have agreed with yourself. Good instruction files are short and full of those:

| Write down | Example |
| --- | --- |
| Where things go | packages per domain in `packages/<domain>/`, external entities only through source sensors in `packages/system/` |
| How things are named | English entity IDs, local UI labels, `{concept}_{property}`; link to [Naming](naming.md) |
| What may not be touched | `secrets.yaml`, `.storage/` except when asked, the database |
| How a change goes live | `./scripts/release.sh` on the machine; see [Release](release.md) |
| How you work with git | straight to `main`, or a pull request for anything that needs review |
| Decisions that are not visible in code | "never switch a device back to Automatic by itself", "the overview stays calm" |
| How to check a change | config check, your own scripts, which dashboards to open |

Leave out what the agent finds by itself: a list of every package, the history of a refactor,
or general knowledge about Home Assistant. Every line it has to read costs attention that the
rules need.

Write a date or a short reason next to a decision ("since 2026-11: notifications only through
the audience scripts"). It tells the agent, and you a year later, which rule is newer when two
seem to disagree.

## Link, do not copy

Generic conventions change. If every repository carries its own copy, they drift apart and
the agent follows whichever copy it read. Keep one source and link to it:

```markdown
## Naming
- General rules: the `ha-naming` skill on [mcp.czyk.nl](https://mcp.czyk.nl/solutions/ha-playbook/).
- Here: entity IDs of the camper start with `vehicle_`; UI labels are in Dutch.
```

The local file only says what it adds or where it deviates.

## Layers

With more than one instance, put what they share in one place and let each repository add to
it:

1. **Shared**: a repository or folder with the rules for all your instances, plus shared
   skills and scripts.
2. **Per repository**: `AGENTS.md` in the root of each configuration, starting with a link to
   the shared rules.
3. **Per folder**, only where it helps: `packages/AGENTS.md` for package rules,
   `dashboards/AGENTS.md` for dashboard rules.

State the order explicitly in each file: "local rules win over shared rules". Agents follow
that well; they do not guess it.

## Skills for procedures

Some work is a fixed sequence of steps: releasing, reviewing a dashboard against
[UI and UX](ui-ux.md), adding a device with a source sensor and a control mode. Write each as
a skill, a short Markdown file with a name, one line on when to use it, and the steps:

```markdown
---
name: dashboard-review
description: Review a dashboard against the screen levels. Use for every new or changed view.
---

1. List the views of the theme with their level.
2. Per view, check: jumps to a level too deep, technical detail too high, duplicate badges.
3. Write findings as a proposal; build after approval.
4. Run the dashboard checks.
```

Keep skills next to the shared rules, so every instance uses the same version.

A skill can also come from an MCP server, so every agent and every repository reads the same
version without a copy. This playbook does that: its skills, such as `ha-naming`, are served
at [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/). Add the
server once and link to the skill from your `AGENTS.md` instead of copying its rules.

## Boundaries

Write the boundaries as plain rules. The ones that matter most for a Home Assistant
configuration:

- **Never** read, write or commit secrets: `secrets.yaml`, `.env`, tokens, SSH keys.
- **UI storage** (`.storage/`) is changed through the UI, not through git, unless you ask for
  it. A running Home Assistant overwrites it anyway.
- **Nothing is deleted** (helpers, entities, devices, backups) without an explicit yes.
- **No restart without a config check.**
- **Nothing is published** from a private configuration repository; a public repository is a
  separate, clean one.

## Live access: read-only by default

An agent that can see the running system finds problems faster: which entity is unavailable,
what an automation's trace says, what a template renders. If your Home Assistant offers an MCP
server or an API token, give the agent read-only access by default.

Changes still go the normal way: through git, a review where needed, and a
[release](release.md). That keeps every change visible in history, and keeps an agent from
switching a heater or a lock while it is "just testing".

## How the agent works

- **Small fix**: do it, check it, say what changed.
- **Larger change** (a new package, a new screen, a refactor): first a short plan with the
  choices to make, then build after approval. Plans live in the conversation or an issue, not
  in the repository.
- **Always check** before handing over: the config check, your own scripts, and a clear line
  on what was *not* tested ("not run against a live system", "not flashed").
- **Follow the conventions in new code**, and move old code over when touching it anyway,
  not in a separate big refactor.

## A starting point

[`templates/AGENTS.md`](../templates/AGENTS.md) is a short template for the root of a
configuration repository. Copy it, delete what does not apply, and add your own decisions as
you make them.

## Checklist

- [ ] `AGENTS.md` in the repository root; tool-specific files point to it.
- [ ] Rules and decisions, not a tour of the code.
- [ ] Generic conventions linked, local additions written down.
- [ ] Order of layers stated: local wins.
- [ ] Skills for procedures that come back.
- [ ] Boundaries for secrets, UI storage, deleting and restarting.
- [ ] Live access read-only; changes through git and a release.
- [ ] Plans first for larger changes; every hand-over says what was not tested.
