# Release

![Changes from your editor and from the UI meet in git. The release looks at what came in and does the least that is needed: nothing, a reload or a restart, always after the config check.](../images/release.png)

With the configuration in git, changes come from two sides: from your editor (or an AI agent)
through a push, and from Home Assistant itself when you change something in the UI. A release
brings both together and makes the change live, with as little disruption as possible.

This page describes one command that does that, and the [script](../scripts/release.sh) that
implements it.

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

## The flow

1. You change a package on your laptop, review it, commit and push.
2. On the Home Assistant machine, `./scripts/release.sh` commits anything Home Assistant changed
   itself (helpers, dashboards in storage mode, `automations.yaml` from the editor) as
   `updates from Home Assistant`.
3. It pulls with rebase, so your local UI commit lands on top of what came in, and pushes the
   result back. Your laptop and the machine now agree.
4. It looks at the commits that came in, skipping its own UI commit (that change is live
   already), and decides what they need.
5. It runs the config check, then reloads or restarts.

The log shows what it decided and why:

```text
🧭 Decided: reload (packages/climate/ventilation.yaml)
   packages/climate/ventilation.yaml
```

## What a change needs

| Changed | Action |
| --- | --- |
| Nothing from outside Home Assistant | nothing |
| `*.md`, `docs/`, `scripts/`, `www/`, dashboards in YAML mode | nothing; reload the page to see a dashboard change |
| `automations.yaml`, `scripts.yaml`, `scenes.yaml`, `custom_templates/` | check + reload |
| A package with only reloadable top-level keys (`template`, `automation`, `script`, `scene`, `group`, `input_*`, `timer`, `counter`, `schedule`, `command_line`, `rest`, `homeassistant`) | check + reload |
| A package with any other key (`sensor:`, `mqtt:`, `utility_meter:`, `shell_command:`, ...), in the old or the new version | check + restart |
| `configuration.yaml`, `custom_components/`, `blueprints/`, anything else | check + restart |

The heaviest action wins. A restart costs a minute of history and every integration
reconnecting; a reload costs nothing noticeable. Most daily changes are automations and
templates, so most releases end up as a reload.

Adapt the patterns to your layout. If your packages are listed one by one in
`configuration.yaml`, a new package is a change to that file and therefore a restart; with
`!include_dir_named` a reload is enough when the package only has reloadable keys.

## The script

[`scripts/release.sh`](../scripts/release.sh) runs on Home Assistant OS from the SSH add-on,
which has `git`, the `ha` CLI and the Supervisor token. Put it in `scripts/` of your
configuration repository.

```bash
./scripts/release.sh               # decide automatically
./scripts/release.sh --reload      # always check and reload
./scripts/release.sh --restart     # always check and restart
./scripts/release.sh --no-restart  # only sync
```

The reload uses `homeassistant.reload_all` and `homeassistant.reload_custom_templates`
through the Supervisor proxy. If that call fails, the script falls back to a restart, after
the config check.

## A button in the UI

Home Assistant itself has no git and no `ha` CLI, but it can start the script in the SSH
add-on over SSH. Run it detached: a release takes longer than the 60 seconds a
`shell_command` may take, and a restart would stop it halfway.

```yaml
shell_command:
  config_sync: >-
    ssh -p 22 -o StrictHostKeyChecking=no -i /config/ssh/id_ed25519 hassio@localhost
    "sudo sh -c 'cd /config && nohup ./scripts/release.sh > /config/release.log 2>&1 < /dev/null &'"

script:
  config_sync:
    alias: Config sync
    icon: mdi:source-branch-sync
    mode: single
    sequence:
      - action: shell_command.config_sync
```

Use the port of your SSH add-on, put its key in the add-on's authorized keys, and keep the
key, the log and the state folder out of git.

The script writes the time of the last successful sync to `/config/release_state/last_sync`.
A `command_line` sensor with `device_class: timestamp` makes it visible, for example as a small
line on a system screen two levels deep, not on the overview.

## What stays out of git

Git only works as the source if the repository holds configuration, not runtime state or
secrets. A starting point for `.gitignore`:

```gitignore
# Runtime
.HA_VERSION
.cache/
deps/
tts/
backups/
release_state/
*.log
*.db
*.db-shm
*.db-wal

# Secrets
secrets.yaml
ssh/
.env

# UI storage: integrations, devices, auth and tokens
.storage/
```

Track a file from `.storage/` only when you know what is in it, such as helper definitions,
and keep the repository private as long as it holds anything from there. A public
repository, like this playbook, is a separate and clean one.

## Checklist

- [ ] Configuration in a private git repository with a `.gitignore` for runtime state and secrets.
- [ ] `scripts/release.sh` in the repository, run from the SSH add-on.
- [ ] UI changes committed under a fixed message, so the script can tell them apart.
- [ ] Decision rules adapted to your layout; when in doubt, restart.
- [ ] Config check before every reload or restart.
- [ ] Optional: a button in the UI and a sensor for the last successful sync.
