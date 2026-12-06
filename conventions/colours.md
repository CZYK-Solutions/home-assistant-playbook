# Colours

![Status colours mean the same everywhere and are the only colours on the overview. Measured values get a fixed scale on the detail screens, with comfortable always green, and the limits live in helpers instead of in each card.](../images/colours.png)

A colour is read before any number. That makes it the quickest signal on a dashboard, and
the easiest one to make meaningless: if green means "fine" on one card and "charging" on
the next, people stop trusting colours altogether.

This page gives fixed colour scales for the values that show up on most dashboards, and a
[Jinja file](../templates/colours.jinja) that implements them, so every card uses the same
colours for the same meaning.

It builds on [UI and UX](ui-ux.md) (calm by default, colours with one meaning).

## In short

- **Status colours mean one thing everywhere**: green fine, amber attention soon, red action
  now. On the overview, these are the only colours.
- **Scales for measured values**: temperature, humidity, power and state of charge each get a
  fixed scale, used on detail screens.
- **Comfortable is green** on every scale, so "all green" still means "all fine".
- **Thresholds are helpers**, not numbers in a card: a camper and a house need different
  limits, and you change them in the UI.
- **One place for the colours**: a Jinja file with one macro per scale; cards call the macro.
- **Grey means off or idle**, never a problem.

## Status

| | Colour | Hex | Meaning |
| --- | --- | --- | --- |
| 🟩 | green | `#16A34A` | Normal, nothing to do |
| 🟨 | amber | `#FFC107` | Needs attention soon |
| 🟥 | red | `#EF4444` | Needs action now |
| ⬜ | grey | `#8F95A3` | Off, idle or unknown |

Use these for badges, status cards and anything on the overview. A device that is not on
Auto (see [Manual first](manual-first.md)) is amber: not wrong, but worth knowing.

## Switches

| | Colour | Hex | State |
| --- | --- | --- | --- |
| ⬜ | grey | `#8F95A3` | Off |
| ⬜ | light grey | `#D0D5DD` | On, in the background (a fan on low, standby) |
| ⬜ | white | `#F2F4F7` | On |

A switch that is on is not a status: it gets no green. Green is reserved for "fine".

## Temperature (indoor)

| | Colour | Hex | Default range |
| --- | --- | --- | --- |
| 🟦 | blue | `#155EEF` | Very cold, below 10 °C |
| 🟦 | teal | `#00A3A3` | Cold, 10 to 18 °C |
| 🟩 | green | `#16A34A` | Comfortable, 18 to 24 °C |
| 🟧 | orange | `#F97316` | Warm, 24 to 28 °C |
| 🟥 | red | `#EF4444` | Hot, above 28 °C |

## Humidity (indoor)

| | Colour | Hex | Default range |
| --- | --- | --- | --- |
| 🟫 | brown | `#8B4513` | Very dry, below 30 % |
| 🟧 | orange | `#F97316` | Dry, 30 to 40 % |
| 🟩 | green | `#16A34A` | Comfortable, 40 to 60 % |
| 🟦 | blue | `#155EEF` | Humid, 60 to 70 % |
| 🟪 | indigo | `#4B0082` | Very humid, above 70 % |

## Air quality

| | Colour | CO₂ (default) | PM2.5 (default) |
| --- | --- | --- | --- |
| 🟩 | green | below 800 ppm | below 15 µg/m³ |
| 🟨 | amber | 800 to 1200 ppm | 15 to 35 µg/m³ |
| 🟥 | red | above 1200 ppm | above 35 µg/m³ |

The PM2.5 limits follow the WHO daily guideline. For CO₂ in a small space, such as a camper,
lower the first limit (600 ppm): the air gets stale faster.

## Power

Charging and discharging get different families, so you see the direction before the
number. Negative is charging (into the battery), positive is discharging.

| | Charging | Hex | | Discharging | Hex |
| --- | --- | --- | --- | --- | --- |
| ⬜ | 0 W | `#D0D5DD` | ⬜ | 0 to 20 W | `#D0D5DD` |
| ⬜ | up to 20 W | `#8F95A3` | ⬜ | 20 to 100 W | `#F2F4F7` |
| 🟩 | 20 to 100 W | `#16A34A` | 🟨 | 100 to 200 W | `#FACC15` |
| 🟦 | 100 to 200 W | `#00A3A3` | 🟧 | 200 to 250 W | `#F97316` |
| 🟦 | 200 to 250 W | `#155EEF` | 🟥 | above 250 W | `#EF4444` |
| 🟪 | above 250 W | `#6A00F4` | | | |

These steps fit a small off-grid system (a camper battery). For a house, scale the steps
with the system: what counts as "a lot" is a helper too.

## State of charge

| | Colour | Hex | Default range |
| --- | --- | --- | --- |
| 🟩 | green | `#16A34A` | above 75 % |
| 🟩 | lime | `#C0FF00` | 50 to 75 % |
| 🟨 | amber | `#FFC107` | 30 to 50 % |
| 🟧 | orange | `#F97316` | 20 to 30 % |
| 🟥 | red | `#EF4444` | 20 % or less |

## Thresholds as helpers

The ranges above are starting points. A house kept at 20 °C and a camper heated to 18 °C at
night need different limits for "cold". Put each limit in an `input_number` with a clear
name, and let the colour macro read it:

```yaml
input_number:
  climate_temperature_cold_below:
    name: Temperature cold below
    min: 10
    max: 22
    step: 0.5
    unit_of_measurement: "°C"
    mode: box
```

A new `input_number` starts at its minimum. Set the value once after creating it, or choose
the minimum so that it is a sensible default.

## One place for the colours

Put the scales in one Jinja file in `custom_templates/` and import the macro in a card:

```jinja
{% from 'colours.jinja' import colour_temperature %}
{{ colour_temperature(states('sensor.living_room_temperature'),
                      cold=states('input_number.climate_temperature_cold_below')) }}
```

[`templates/colours.jinja`](../templates/colours.jinja) has a macro per scale, with the
defaults from this page and every limit as an optional argument. Copy it to
`custom_templates/colours.jinja`; after a change, `homeassistant.reload_custom_templates`
picks it up without a restart.

## Where colours go

- **Overview (level 0)**: status colours only, and only on what needs attention.
- **Detail (levels 1 and 2)**: scales on the values themselves, such as temperature, humidity,
  power and charge.
- **Graphs (level 3)**: the same colours as bands or thresholds, so a graph and a card agree.

## Checklist

- [ ] Green, amber and red only for status; grey for off or idle.
- [ ] A fixed scale per measured value, with comfortable as green.
- [ ] Limits in helpers, set once for each place.
- [ ] One Jinja file with the scales; cards call the macro.
- [ ] Status colours on the overview, scales on detail screens.
