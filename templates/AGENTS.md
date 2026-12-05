# Agent instructions

Instructions for AI agents working on this Home Assistant configuration. Tool-specific files
(`CLAUDE.md` and others) point here. Local files in subfolders add to this file and win where
they differ.

## Conventions

This configuration follows the
[Home Assistant Playbook](https://github.com/CZYK-Solutions/home-assistant-playbook).
Below is only what this repository adds or does differently.

- Naming: [naming.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/naming.md).
  Here: <language of UI labels, prefixes specific to this home>.
- Structure: [packages.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/packages.md).
  Here: <how packages are loaded, e.g. `!include_dir_named packages`>.
- External entities only through source sensors in `packages/system/`
  ([source-sensors.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/source-sensors.md)).
- Every device that automations control has a control mode
  ([manual-first.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/manual-first.md)).
- Screens and notifications: [ui-ux.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/ui-ux.md),
  [notifications.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/notifications.md).

## Git and release

- <Straight to `main` / a pull request for every change>.
- A change goes live with `./scripts/release.sh` on the Home Assistant machine
  ([release.md](https://github.com/CZYK-Solutions/home-assistant-playbook/blob/main/conventions/release.md)).

## Boundaries

- Never read, write or commit secrets: `secrets.yaml`, `.env`, tokens, keys.
- `.storage/` is changed through the UI, not through git, unless explicitly asked.
- Delete nothing (helpers, entities, devices, backups) without an explicit yes.
- No restart without a config check.
- Live access is read-only; changes go through git and a release.

## Working

- Small fix: do it, check it, say what changed.
- Larger change: a short plan with choices first, build after approval.
- Before handing over: config check, <your own check scripts>, and say what was not tested.

## Decisions

<!-- Add decisions with a date as you make them, for example:
- 2026-11-12: notifications only through the audience scripts in packages/system/notify.yaml.
-->
