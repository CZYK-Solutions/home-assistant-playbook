# Naming

![Everything about one concept shares its prefix. Starting specific keeps the door open: a second room or a house-wide value is a new name next to the old ones, not a rename.](../images/naming.png)

Entity IDs are the API of your Home Assistant configuration. Automations, dashboards, scripts
and other instances all depend on them, and renaming later is expensive: history, statistics
and every reference have to move along. These rules keep names predictable, searchable and
stable for years.

## In short

- Draw a **boundary around a logical concept** (the battery, the heat pump, the living room
  climate) and name its entities after that concept: `{concept}_{property}`.
- **Start specific.** Renaming a specific name to a more generic one later is cheap; untangling
  a generic name that turned out to mean several things is not.
- Entity IDs are in **English**, lowercase snake_case. Display names may be in your own
  language.
- A **suffix** tells you what kind of value it is (`_raw`, `_percentage`, `_today`, ...).
- Logic reads **sensors**, not controls.

## The full rules: the `ha-naming` skill

The complete rules (every suffix, units, display names, renaming, a checklist for a new
entity) are the `ha-naming` skill on mcp.czyk.nl. That is the one source; this page explains
the ideas behind them.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-naming/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```

## Boundaries around concepts

Most people start by creating template sensors and helpers in the UI. That is fine; the name
you give decides the entity ID, so it pays to choose it on purpose.

Before you name something, ask which **concept** it belongs to. A concept is a thing with a
clear boundary that you can talk about on its own: the house battery, the heat pump, the
climate in the living room, the solar panels. Everything that describes or controls that
thing lives inside its boundary and shares its prefix:

```text
{concept}_{property}
```

| Concept | Entities |
| --- | --- |
| House battery | `sensor.battery_percentage`, `sensor.battery_power`, `binary_sensor.battery_charging` |
| Heat pump | `sensor.heat_pump_power`, `sensor.heat_pump_flow_temperature_c`, `input_select.heat_pump_control_mode` |
| Living room climate | `sensor.living_room_temperature_c`, `sensor.living_room_co2`, `binary_sensor.living_room_ventilation_advice` |
| Solar panels | `sensor.solar_power`, `sensor.solar_energy_today`, `sensor.solar_forecast_energy_today` |

Typing the prefix in the entity picker then shows everything about that concept, and nothing
else. This is the core idea of domain-driven design: a boundary around one concept, with its
own language inside it. You do not need more theory than that to start.

Read more: [Domain-Driven Design keeps it readable](https://solutions.czyk.nl/articles/let-software-emerge/#architecture), in *Let software emerge*.

### Start specific, generalise later

Pick the most specific name that is true today: `living_room_co2`, not `co2`. A second room or
a house-wide value (`house_co2_max`) is then a new name next to it. A generic `sensor.co2` that
later has to mean several things has to be untangled reference by reference.

This is the CZYK. Solutions principle
[Specific first, generic later](https://solutions.czyk.nl/principles/specific-first/).

### When your configuration grows

Once a concept has more than a few entities, it helps to give it its own YAML file in
[packages](https://www.home-assistant.io/docs/configuration/packages/). Related concepts can
then be grouped in a folder (a domain), and the prefix follows the folder path:
`packages/energy/storage/battery.yaml` holds `sensor.energy_storage_battery_percentage`.
That is how CZYK. Solutions structures larger setups; see [Packages per domain](packages.md). Starting with concept names makes that step a matter of moving code, not renaming.

## `_raw` and stable mirrors

Some sources change every second: power, voltage, CO2. Storing all of that in the recorder
slows down the database and makes graphs noisy. Mark those sensors `_raw` and exclude them in
one line:

```yaml
recorder:
  exclude:
    entity_globs:
      - sensor.*_raw
```

Then expose a stable sensor (a mean over a few minutes, or a rounded value) for dashboards,
history and logic. Dashboards never show a `_raw` or `_int` sensor in their main cards; at most
in a technical "sources" section.

A `_int` that is only copied one-to-one into a public sensor adds nothing. Put the logic in the
public sensor and drop the `_int`.

### Run it on an SSD, not an SD card

The recorder writes all the time, and every sensor that changes often adds to it. On a
Raspberry Pi with an SD card that costs both speed and the card's lifetime: the Home Assistant
docs [warn about exactly that](https://www.home-assistant.io/integrations/recorder/), and name
failing flash storage as a usual cause of a corrupt database.

- **Prefer an SSD**: NVMe or SATA inside the machine, or USB-attached. On Home Assistant OS
  you can keep the SD card for booting and
  [move the data to an external disk](https://www.home-assistant.io/common-tasks/os/#using-external-data-disk)
  (Settings > System > Storage > Move data disk). The data disk also holds Core and the
  apps, so the whole system gets faster.
- **Stuck with an SD card?** Use an
  [A2 card](https://www.home-assistant.io/installation/raspberrypi/), exclude what you do not
  need (the `_raw` glob above), and consider a higher `commit_interval` for the recorder.
- **An SSD is not a backup.** Disks fail too; see [Backups](backups.md).
