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

## UI or code

Packages are code. Before you start with them, decide where you build: in the UI or in
files. Our advice: **start in the UI, and move to code once it grows.**

| | UI | Code (YAML files) |
| --- | --- | --- |
| Getting started | Click it together, see the result at once | Needs a setup: an editor, git, and a way to deploy |
| Finding things | Gets hard: a needle in a haystack of helpers and automations | Search, jump to definition, everything about a concept in one file |
| Changing many things | One by one, by hand | IDE and refactor tools, or an AI agent that edits the files |
| History | Hard to see what changed and why | Every change is a commit you can review and undo |

There is no need to choose once and for all. A helper or automation made in the UI keeps
working; move it into a package when you are working on that concept anyway. The same idea
as with names: start simple and specific, and make it more structured when you feel the
need.

Read more: [Play, build, rest, refactor](https://solutions.czyk.nl/articles/let-software-emerge/#steps), in *Let software emerge*.

Moving to code does ask for a workflow: the configuration in git, edits made outside Home
Assistant, and a step that brings those edits to the running instance (pull, config check,
reload or restart). A later page in this playbook covers such a release flow.

## Step 1: one file per concept

Turn packages on in `configuration.yaml`:

```yaml
homeassistant:
  packages: !include_dir_named packages
```

Every YAML file under `packages/` (also in subfolders) is now a package named after its file.
Because the name comes from the file name alone, file names must be unique across all
folders: `energy/battery.yaml` and `vehicle/battery.yaml` would clash. If you prefer full
control, list them explicitly instead:

```yaml
homeassistant:
  packages:
    energy_battery: !include packages/energy/battery.yaml
    climate_living_room: !include packages/climate/living_room.yaml
```

An explicit list makes adding a package a change to `configuration.yaml` (and a restart);
`!include_dir_named` picks new files up by itself. Both work; choose one per instance.

A package file holds whatever the concept needs, under the usual top-level keys:

```yaml
# packages/battery.yaml: the house battery.

input_number:
  battery_reserve_percentage:
    name: Reserve
    min: 0
    max: 100
    step: 5
    unit_of_measurement: "%"

template:
  - sensor:
      - name: battery_reserve_setting_percentage
        unique_id: battery_reserve_setting_percentage
        unit_of_measurement: "%"
        state: "{{ states('input_number.battery_reserve_percentage') | float(20) }}"
      - name: battery_percentage
        unique_id: battery_percentage
        unit_of_measurement: "%"
        device_class: battery
        state: "{{ states('sensor.inverter_battery_soc') | float(0) }}"

automation:
  - id: battery_low_notify
    alias: "Battery: below reserve"
    triggers:
      - trigger: template
        value_template: >
          {{ states('sensor.battery_percentage') | float(100)
             < states('sensor.battery_reserve_setting_percentage') | float(20) }}
    actions:
      - action: persistent_notification.create
        data:
          title: Battery low
          message: The battery is below its reserve.
```

Helpers you made in the UI can stay there at first. Move them into the package of the
concept that uses them when you touch that concept anyway.

## Step 2: a folder per domain

When a few concepts clearly belong together, put them in a folder. That folder is a
**domain**: an area with its own language and its own boundary. In domain-driven design this
is called a bounded context.

```text
packages/
  energy/
    energy.yaml            the domain's public summary
    README.md              what the domain promises to the rest
    sources/
      solar.yaml
      grid.yaml
    storage/
      battery.yaml
  climate/
    climate.yaml
    README.md
    living_room.yaml
    ventilation.yaml
  security/
    security.yaml
    alarm.yaml
    night.yaml
  system/
    sources.yaml           every external entity ID enters here
    backup.yaml
```

Rules that keep this readable:

- **A top-level folder is one domain.** Never put a domain inside another one; there is no
  `energy/climate/`. Subfolders are only for modules within one domain
  (`energy/sources/solar.yaml`).
- **A module is one file.** It owns one concept and usually one dashboard view.
- **The prefix follows the folder path.** `energy/storage/battery.yaml` defines
  `sensor.energy_storage_battery_percentage`. A module may use a distinctive concept name
  instead (`solar_forecast_*`), see [Naming](naming.md).
- **`system/` is the adapter layer.** Integration and device entities enter the
  configuration there, so the domains never depend on a specific device.

Moving from step 1 to step 2 means renaming entities. Do it per domain, additively: new
entities next to the old ones, references moved, old ones removed once stable. Starting with
specific concept names in step 1 keeps that move small.

## The public surface of a domain

A domain exposes a few sensors that others may rely on, and keeps the rest to itself.

| Kind | Who may read it | Example |
| --- | --- | --- |
| Public sensor | Any module, any domain, dashboards | `sensor.energy_storage_battery_percentage` |
| `_int` sensor | Only the module that defines it | `sensor.climate_ventilation_demand_int` |
| `_raw` sensor | The module itself, to compute a stable value | `sensor.energy_source_solar_power_raw` |
| Helper (`input_*`) | One bridge sensor in the same module, plus the settings screen | `input_number.climate_living_room_target_c` |

When a domain grows beyond a handful of modules, give it a root module named after the domain
(`energy/energy.yaml`) with the summary everyone needs, such as `sensor.energy_status`.
Dashboards and other domains start there and only go deeper when they need detail.

Two rules prevent a web of aliases:

1. **No one-to-one re-exposure.** A higher level never republishes a sensor under a new
   name. Consumers read the original public sensor directly.
2. **Bubble up only when you add meaning**: combining (solar plus wind becomes
   `energy_source_renewable_power`), or stabilising (a five-minute mean of a `_raw` value).

## Who may read whom

Dependencies between domains should run one way. A planning domain may read energy and
climate; energy should not need to know about planning. Write the allowed directions down,
for example in a small file outside `packages/`:

```yaml
# docs/dependencies.yaml: documentation only, Home Assistant does not load it.
energy:
  may_read: [system]
climate:
  may_read: [system, security]   # needs to know whether someone is home
planning:
  may_read: [system, energy, climate]
```

Keep it outside `packages/`: with `!include_dir_named`, every YAML file there is loaded as
a package. When a module needs something outside its list, add it as an exception with one line of why. A growing
list of exceptions is a sign the boundary is in the wrong place.

Read more: [Domain-Driven Design keeps it readable](https://solutions.czyk.nl/articles/let-software-emerge/#architecture), on boundaries and
dependencies that run one way.

## A README per domain

A short `README.md` in each domain folder is the contract for the rest of the configuration.
Keep it to what someone outside the domain needs:

```markdown
# Energy

Purpose: where power comes from, where it is stored, and how full the battery is.

Language:
- Source: something that delivers power (solar, grid).
- Storage: something that holds energy (the house battery).

Public sensors:
- sensor.energy_status: normal, saving or critical.
- sensor.energy_storage_battery_percentage

Decisions:
- 2026-03-02: the reserve is a setting, not a fixed 20 %.
```

Rules that only matter inside the domain stay in the YAML comments, next to the code they
describe.

## Everything in YAML

Aim for a configuration that works right after a fresh install or a database reset: helpers,
template sensors, automations and dashboards defined in files, kept in git. Things made in
the UI are not lost, but they live in `.storage`, which is hard to review and should never
be in a public repository.

Averages that need history (a daily consumption, for instance) can start from shorter
windows (1, 3, 6, 12 hours) and switch to the full window once enough data exists. Then a
reset gives sensible values within the hour instead of after a day.

## Checklist for a new module

1. Which concept is it, and which domain does it belong to?
2. Does that domain exist, or is this the first file of a new one?
3. Which sensors are public; which are `_raw` or `_int`?
4. Which other domains does it read, and is that direction allowed?
5. Helpers in the same file, read through one bridge sensor.
6. One dashboard view for the module, showing only its public sensors.
