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

Pick the most specific name that is true today. If there is one CO2 sensor in the living
room, call it `living_room_co2`, not `co2`. If a second room gets one later, nothing collides.
If you later want a house-wide value, you add `house_co2_max` next to it.

Going the other way is expensive. A generic `sensor.co2` that later has to mean "the living
room" in one automation and "the highest of all rooms" in another has to be untangled
reference by reference.

Read more: [Let software emerge](https://solutions.czyk.nl/articles/let-software-emerge/#emerge), on duplicating before you abstract.

### When your configuration grows

Once a concept has more than a few entities, it helps to give it its own YAML file in
[packages](https://www.home-assistant.io/docs/configuration/packages/). Related concepts can
then be grouped in a folder (a domain), and the prefix follows the folder path:
`packages/energy/storage/battery.yaml` holds `sensor.energy_storage_battery_percentage`.
That is how CZYK. Solutions structures larger setups; see [Packages per domain](packages.md). Starting with concept names makes that step a matter of moving code, not renaming.

## Suffixes

| Suffix | Meaning | Example |
| --- | --- | --- |
| `_raw` | Fast-changing source value, excluded from the recorder, never shown on a dashboard | `sensor.solar_power_raw` |
| `_int` | Internal step inside a concept, never read from outside | `sensor.heat_pump_demand_int` |
| `_percentage` | Percentage from 0 to 100 | `sensor.battery_percentage` |
| `_pct` | Fraction from 0 to 1 (say so in a comment) | `sensor.living_room_ventilation_duty_pct` |
| `_today` | Counter that resets every day | `sensor.solar_energy_today` |
| `_daily` | Calculated daily average, not a counter | `sensor.house_energy_consumption_daily` |
| `_total` | Running total that never resets | `sensor.grid_energy_total` |
| `_status` | Text status (`charging`, `idle`, `cold`, `critical`) | `sensor.battery_status` |
| `_mean_5m`, `_change_24h` | Statistics: what it computes plus the window | `sensor.living_room_co2_mean_5m` |

`_today` and `_daily` are easy to mix up. A counter you read at 18:00 that shows what happened
since midnight is `_today`. The average per day over the last weeks is `_daily`.

### Units

Add the unit only where the default would be wrong or unclear:

| Quantity | Default (no suffix) | Suffix when different |
| --- | --- | --- |
| Power | W | `_kw` |
| Energy | kWh | `_wh` |
| Temperature | always explicit | `_c` |
| Voltage | always explicit | `_v` |
| Current | always explicit | `_a` |
| Money | always explicit | `_eur`, `_ct` |

Thresholds for prices are always in the same unit everywhere (pick cents or euros, not both).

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

## Display names

Entity IDs are for you and your code. Names are for the people using the dashboard, so they
may be in your own language and in plain words:

```yaml
template:
  - sensor:
      - name: living_room_temperature_c
        unique_id: living_room_temperature_c
        # `name` sets the entity ID when the entity is first created. Give it a friendly
        # name for people afterwards in the UI, or set one on the dashboard card.
        # A template sensor made in the UI works the same way: name it after the ID first,
        # then change the name.
```

Setting `unique_id` equal to `name` makes the entity editable in the UI and keeps the link
between YAML and the entity registry obvious.

## Logic reads sensors, not controls

A helper such as `input_boolean.heat_pump_eco_mode` is something a person changes. Logic that
depends on it reads a sensor instead, for example `binary_sensor.heat_pump_eco_mode`. Later the
value may come from a schedule, a price or a device; then only that one sensor changes, not
every automation that uses it.

## Renaming safely

- Rename additively: create the new entity next to the old one, move references, and remove
  the old one only when the new one is stable. That keeps history.
- An automation's entity ID comes from its `alias` when it is first created, not from its
  `id:`. Changing `id:` does not rename the entity; rename it in the entity registry.
- Search the whole config before renaming (`grep -rn "old_prefix_" .`), including dashboards
  and other instances that read the entity over MQTT or the API.
- Removing old entities from the registry is done in the UI, not by editing `.storage` by hand.

## Checklist for a new entity

1. Which concept does it belong to? That gives the prefix.
2. What is the property? `{concept}_{property}`, as specific as is true today.
3. Which suffix: is it volatile (`_raw`), internal (`_int`), a percentage, a day counter?
4. Is the unit the default, or does it need a suffix?
5. `unique_id` equal to `name`, display name in plain words.
