# Naming

Entity IDs are the API of your Home Assistant configuration. Automations, dashboards, scripts
and other instances all depend on them, and renaming later is expensive: history, statistics
and every reference have to move along. These rules keep names predictable, searchable and
stable for years.

## In short

- Entity IDs are in **English**, lowercase snake_case. Display names may be in your own
  language.
- An ID follows `{folder_path}_{concept}_{property}`: the prefix comes from where the
  entity is defined.
- A **suffix** tells you what kind of value it is (`_raw`, `_percentage`, `_today`, ...).
- Set `unique_id` equal to the `name` of the entity in YAML.
- Logic reads **sensors**, not controls.

## The pattern

```text
{folder_path}_{concept}_{property}
```

The folder path is where the entity lives in your packages (see `packages/` in your config).
Each folder level becomes part of the prefix, so typing the prefix in the entity picker shows
everything from that module.

| Package file | Prefix | Example |
| --- | --- | --- |
| `packages/energy/sources/solar.yaml` | `energy_source_solar` | `sensor.energy_source_solar_input_power` |
| `packages/energy/storage/battery.yaml` | `energy_storage_battery` | `sensor.energy_storage_battery_percentage` |
| `packages/climate/indoor.yaml` | `climate_indoor` | `sensor.climate_indoor_temperature_c` |
| `packages/climate/climate.yaml` | `climate` | `sensor.climate_status` |

A top-level folder is a domain on its own (`energy`, `climate`, `security`, `system`, ...).
Never nest one domain inside another: there is no `packages/energy/climate/` and so never an
`energy_climate_*` entity. Nesting is only for modules *within* one domain
(`energy/sources/solar`).

Folder names may be plural (`sources`); the prefix uses the singular (`energy_source_`) when
that reads better. Pick one way and keep it.

### Concept names instead of the domain prefix

A module may name its entities after a concept instead of the folder path, when that concept
is distinctive enough to never collide in Home Assistant's flat namespace. For example, a
solar forecast module under `packages/planning/` can use `solar_forecast_*` instead of
`planning_solar_forecast_*`.

Only do this for distinctive concepts. Generic words (`consumption`, `days_remaining`,
`status`) keep their domain prefix, or they will collide sooner or later. Write down which
module owns the concept in that folder's README.

## Suffixes

| Suffix | Meaning | Example |
| --- | --- | --- |
| `_raw` | Fast-changing source value, excluded from the recorder, never shown on a dashboard | `sensor.energy_source_solar_power_raw` |
| `_int` | Internal step inside a module, never read from outside | `sensor.climate_heating_demand_int` |
| `_percentage` | Percentage from 0 to 100 | `sensor.energy_storage_battery_percentage` |
| `_pct` | Fraction from 0 to 1 (say so in a comment) | `sensor.climate_ventilation_duty_pct` |
| `_today` | Counter that resets every day | `sensor.energy_source_solar_energy_today` |
| `_daily` | Calculated daily average, not a counter | `sensor.energy_consumption_daily` |
| `_total` | Running total that never resets | `sensor.energy_source_grid_energy_total` |
| `_status` | Text status (`charging`, `idle`, `cold`, `critical`) | `sensor.energy_storage_battery_status` |
| `_mean_5m`, `_change_24h` | Statistics: what it computes plus the window | `sensor.climate_indoor_co2_mean_5m` |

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

## Display names

Entity IDs are for you and your code. Names are for the people using the dashboard, so they
may be in your own language and in plain words:

```yaml
template:
  - sensor:
      - name: climate_indoor_temperature_c
        unique_id: climate_indoor_temperature_c
        # `name` sets the entity ID when the entity is first created. Give it a friendly
        # name for people afterwards in the UI, or set one on the dashboard card.
```

Setting `unique_id` equal to `name` makes the entity editable in the UI and keeps the link
between YAML and the entity registry obvious.

## Logic reads sensors, not controls

A helper such as `input_boolean.climate_eco_mode` is something a person changes. Logic that
depends on it reads a sensor instead, for example `binary_sensor.climate_eco_mode`. Later the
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

1. Which folder does it belong to? That gives the prefix.
2. What is the concept and the property? `{prefix}_{concept}_{property}`.
3. Which suffix: is it volatile (`_raw`), internal (`_int`), a percentage, a day counter?
4. Is the unit the default, or does it need a suffix?
5. `unique_id` equal to `name`, display name in plain words.
