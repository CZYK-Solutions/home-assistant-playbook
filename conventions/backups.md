# Backups

![Home Assistant creates the backups, they live in two places, and the key lives somewhere else again. You watch the result, not the schedule: the owner only hears about it when the last successful backup is too old.](../images/backups.png)

A backup only counts if you can restore it: on new hardware, on a bad day, without the
old machine. This page describes a setup that needs no attention while it works and tells
you when it stops working.

It builds on [Source sensors](source-sensors.md) and [Notifications](notifications.md).

## In short

- **Git is not a backup.** It holds your YAML, not the state Home Assistant keeps for you.
- **Home Assistant makes the backups**, on a schedule. Anything else only copies them
  somewhere.
- **Two places**: one on the machine, one off it. One copy is not a backup.
- **The encryption key lives in your password manager.** Without it, an encrypted backup is
  just noise.
- **Watch the result, not the schedule**: one sensor for "last successful backup", one
  notification to the owner when it is too old.
- **Restore once**, before you need to.

## Git is not a backup

Keeping configuration in git is a good habit, and it is the base of the rest of this
playbook. It does not replace a backup:

| | In git | In a backup |
| --- | --- | --- |
| YAML packages, scripts, dashboards in YAML mode | yes | yes |
| Integrations, devices, entity settings, UI helpers (`.storage`) | no, and it should not be | yes |
| History and long-term statistics | no | yes, if included |
| Secrets, tokens, certificates | never | yes, encrypted |
| Add-ons and their settings | no | yes |

Git tells you *what changed and why*. A backup gets a broken or stolen machine running
again. You want both.

## Let Home Assistant make the backups

Home Assistant has a built-in backup system (Settings > System > Backups) with a schedule,
retention per location, and encryption on by default. Use it as the one place that *creates*
backups:

- **Automatic backup, daily**, at the time Home Assistant suggests (after its own database
  cleanup).
- **Include history.** Losing a year of energy statistics hurts more than a few hundred
  megabytes of storage.
- **Retention**: a few days locally is enough; keep more off the machine.
- **Before updates**: let Home Assistant make its own backup before an add-on or core update.

If you use an add-on or a script to move backups to cloud storage, let it *only upload and
clean up*. Two tools that both create backups on their own schedule end up with two sets
of backups, two retention policies and twice the storage, and sometimes with backups
encrypted twice.

## Two places

A backup on the same disk dies with that disk. Add at least one location off the machine:

- a backup location integration for cloud storage (Google Drive, OneDrive and others) or
  the paid Home Assistant cloud;
- network storage or a NAS at home;
- an add-on that uploads the local backups somewhere else.

Pick what you already trust for other files. Two things to check before you rely on it:

- **What can it reach?** Prefer access limited to the files the backup tool creates, over
  access to the whole account. Consider a separate account just for backups.
- **How does the login stay valid?** Some cloud connections expire after a few days unless
  their app registration is set up for production use. A backup that silently stopped
  uploading a month ago is the most common failure.

## The encryption key

Home Assistant encrypts backups with a key it generates, and offers it as a downloadable
emergency kit. Put that key in your password manager the day you set it up, next to the
login for the backup location. Never store it in the same place as the backups, and never
in git.

If you change the key, keep the old one as well: backups made before the change still need
it.

## Watch the result

A schedule says what *should* happen. Watch what *did* happen: the time of the last
successful backup. Home Assistant's backup integration exposes it as a sensor; an upload
add-on may expose its own. Wrap them in one [source sensor](source-sensors.md) that takes
the newest:

```yaml
template:
  - sensor:
      - name: system_source_backup_last_successful
        unique_id: system_source_backup_last_successful
        device_class: timestamp
        availability: >
          {% set src_core = 'sensor.backup_last_successful_automatic_backup' %}
          {{ states(src_core) | as_datetime(none) is not none }}
        state: >
          {% set src_core = 'sensor.backup_last_successful_automatic_backup' %}
          {{ (states(src_core) | as_datetime).isoformat() }}
```

Then one binary sensor that says whether that is too long ago, with the threshold as a
helper so you can change it without editing YAML:

```yaml
input_number:
  system_backup_overdue_after_days:
    name: Backup too old after
    min: 2
    max: 30
    step: 1
    unit_of_measurement: d
    mode: box

template:
  - binary_sensor:
      - name: system_backup_overdue
        unique_id: system_backup_overdue
        device_class: problem
        state: >
          {% set last = states('sensor.system_source_backup_last_successful') | as_datetime(none) %}
          {% set days = states('input_number.system_backup_overdue_after_days') | float(3) %}
          {{ last is none or (now() - last).total_seconds() > days * 86400 }}
```

"Never" counts as overdue: a fresh install without a backup should complain too.

Notify the owner, not whoever is home, with a fixed tag so the message disappears by itself
after the next successful backup. See [Notifications](notifications.md). A failed backup
is a *warning*, not *critical*: it can wait until morning.

Do the same for the copy off the machine if the upload can fail on its own, for example
"last upload older than 7 days".

## Metered or intermittent connections

A vehicle or a cabin on mobile data cannot upload a full backup every night. Keep the daily
local backup, and make the upload conditional:

- a switch "upload allowed" (or your data-saving mode) that the upload step checks;
- upload when the switch allows it, or when a cheap connection is available;
- the "off-site copy too old" warning from above, with a threshold that fits how often you
  are on a good connection.

The local backup still protects against a bad update. The off-site copy protects against
losing the machine; how old it may get is a choice, so make it a visible one.

## Restore once

Restore a backup at least once, before you need it: onto a spare device, a virtual machine,
or the new hardware when you replace the old. You find out whether you have the key, whether
the backup location still answers, how long it takes, and which add-ons need attention
afterwards. Write those findings down next to the configuration.

## Checklist

- [ ] Configuration in git; `.storage`, secrets and the database stay out of it.
- [ ] Daily automatic backup by Home Assistant, history included.
- [ ] At least one location off the machine; only one tool creates backups.
- [ ] Encryption key (and any old key) in the password manager, not next to the backups.
- [ ] Source sensor for the last successful backup, overdue binary sensor with a threshold
      helper, notification to the owner that clears itself.
- [ ] On metered connections: upload switch and an "off-site copy too old" warning.
- [ ] One restore done, findings written down.
