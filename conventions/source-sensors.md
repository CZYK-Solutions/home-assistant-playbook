# Source sensors

![Every external entity enters through one source sensor. Replace the device and you change one line; everything that reads the source sensor stays as it is.](../images/source-sensors.png)

Devices and integrations come and go. A sensor breaks and you buy another brand, an
integration is removed and added again, a firmware update renames its entities. If the
entity ID of that device appears in twenty templates and automations, each change means
searching the whole configuration.

A **source sensor** is a small template entity that wraps one external entity. Your own
logic reads only the source sensor. When the device changes, you change one line.

It builds on [Naming](naming.md) and [Packages per domain](packages.md).

## In short

- Every external entity (integration, device, MQTT, weather) enters your configuration
  through **one source sensor**.
- The external entity ID appears **only there**, in a `src_` variable.
- All other templates, automations and dashboards read the source sensor, never the
  external entity.
- The source sensor is the place to make the value clean: availability, unit, rounding,
  meaning of on and off.
- Keep all source sensors together, so one file shows everything your configuration
  depends on.

## What it looks like

```yaml
# packages/system/sources.yaml: the only file with external entity IDs.
# Living room: a CO2 meter over Bluetooth.

template:
  - sensor:
      - name: system_source_climate_living_room_co2
        unique_id: system_source_climate_living_room_co2
        unit_of_measurement: "ppm"
        device_class: carbon_dioxide
        state_class: measurement
        availability: >
          {% set src_co2 = 'sensor.meter_pro_co2_a1b2_carbon_dioxide' %}
          {{ states(src_co2) | is_number }}
        state: >
          {% set src_co2 = 'sensor.meter_pro_co2_a1b2_carbon_dioxide' %}
          {{ states(src_co2) | float | round(0) }}
```

The climate domain now reads `sensor.system_source_climate_living_room_co2`. Which meter
delivers it, and how, is no longer its concern. Replace the meter and only `src_co2` changes;
history, dashboards and automations stay as they are.

A short comment above each source helps: which device, how it is connected, since when.
That is the information you look for when it stops working.

## Naming

The name says what the value means to you, not where it comes from.

| Setup | Pattern | Example |
| --- | --- | --- |
| Started in the UI, no domains yet | `source_<concept>` | `sensor.source_living_room_co2` |
| Packages per domain | `system_source_<domain>_<concept>` | `sensor.system_source_climate_living_room_co2` |

With domains, the source sensors live in the `system/` folder (the adapter layer, see
[Packages per domain](packages.md#step-2-a-folder-per-domain)), and the domain in the name
tells you who uses it. Units and suffixes follow [Naming](naming.md): `_c`, `_w`, `_kwh`,
`_percentage`.

## The `src_` variable

Put the external entity ID in a Jinja variable starting with `src_`, and only use that
variable in the template:

```jinja
{% set src_power = 'sensor.plug_a1b2_power' %}
{{ states(src_power) | float(0) | round(0) }}
```

Two reasons:

- A search for `src_` lists every external dependency in your configuration.
- The rule "external IDs only in `src_` variables" is easy to check by eye, by a script or
  by an AI agent: any external entity ID outside a source sensor is a mistake.

Use `src_` only for external entities. Your own entities you reference directly.

## Make the value clean

The source sensor is where an outside value becomes your value. Do it here, once, so the
rest of the configuration can trust it.

- **Availability.** If the device is offline, the source sensor is `unavailable`, not `0`.
  A zero CO2 or zero power reading is a real value that triggers automations; unavailable
  is not.
- **Units.** Convert once: W or kW, °F to °C, a 0-1 fraction to a percentage.
- **Rounding.** A temperature with six decimals only creates recorder noise.
- **Meaning of on and off.** A contact sensor that reports `off` for open becomes a
  `binary_sensor.system_source_climate_window_open` that is `on` when the window is open.
- **Signs.** Decide once whether a battery current is positive when charging, and
  turn it around here if the device thinks otherwise.

## Fallback sources

Sometimes there are two sources for one value: an outdoor sensor when it is in range, the
weather forecast otherwise. The source sensor chooses, and says which one it used:

```yaml
- name: system_source_climate_outdoor_temperature_c
  unique_id: system_source_climate_outdoor_temperature_c
  unit_of_measurement: "°C"
  device_class: temperature
  state_class: measurement
  availability: >
    {% set src_sensor = 'sensor.outdoor_thermometer_temperature' %}
    {% set src_weather = 'weather.home' %}
    {{ states(src_sensor) | is_number
       or state_attr(src_weather, 'temperature') | is_number }}
  state: >
    {% set src_sensor = 'sensor.outdoor_thermometer_temperature' %}
    {% set src_weather = 'weather.home' %}
    {% if states(src_sensor) | is_number %}
      {{ states(src_sensor) | float | round(1) }}
    {% else %}
      {{ state_attr(src_weather, 'temperature') | float | round(1) }}
    {% endif %}
  attributes:
    source: >
      {% set src_sensor = 'sensor.outdoor_thermometer_temperature' %}
      {{ 'sensor' if states(src_sensor) | is_number else 'weather' }}
```

A sensor that stopped reporting can keep its last value for hours. If that matters, also
check `last_reported` and treat a stale value as missing.

## Things you switch

The same idea works for devices you control. A template switch wraps the real switch:

```yaml
template:
  - switch:
      - name: system_source_climate_heater
        unique_id: system_source_climate_heater
        availability: >
          {% set src_switch = 'switch.plug_c3d4' %}
          {{ states(src_switch) in ['on', 'off'] }}
        state: >
          {% set src_switch = 'switch.plug_c3d4' %}
          {{ is_state(src_switch, 'on') }}
        turn_on:
          - action: switch.turn_on
            target:
              entity_id: switch.plug_c3d4
        turn_off:
          - action: switch.turn_off
            target:
              entity_id: switch.plug_c3d4
```

Automations switch `switch.system_source_climate_heater`. A new smart plug means changing
this block only. The external ID appears a few times here, but all within the one source
entity.

## What does not need a source sensor

- **Entities you own.** Your own template sensors, helpers and scripts are already yours.
- **Home Assistant itself**: `sun.sun`, `zone.home`, the time. You can still wrap them
  when you want a cleaner value (say, the sun's elevation as a plain number).
- **Dashboards that show a device page** for debugging. A technical "sources" section on a
  deep dashboard may show the raw entities next to the source sensors; that is where you
  look when a source goes unavailable.

## Moving an existing configuration

You do not need to convert everything at once:

1. Create the source sensor next to the external entity.
2. Point the templates and automations of one concept to it.
3. Repeat when you touch the next concept.

Because the source sensor gets a new entity ID, its history starts fresh. For values where
long-term statistics matter (energy, for instance), keep reading the old entity for the
Energy dashboard until you are ready to start the new history.

## Checklist

1. Is the entity external (integration, device, MQTT)? Then it gets a source sensor.
2. The external entity ID appears only in that source sensor, in a `src_` variable.
3. Unavailable when the device is offline, not zero.
4. Units, rounding and on/off meaning are settled here.
5. A comment says which device it is and how it is connected.
