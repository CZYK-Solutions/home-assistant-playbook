# Heating

![Presence picks a preset and the preset sets the target per zone. How the target is reached depends on the way you heat: a setpoint on a boiler or heat pump, a valve per room, or heaters Home Assistant switches. A short safety list sits on top.](../images/heating.png)

Heating is where a smart home can save the most and annoy the most. Too clever, and the
house fights the person who just turned the heating up; too simple, and it heats an empty
house all day. This pattern keeps the decisions small and in plain words: how warm, where,
and why, and leaves the heating usable by hand at all times.

There are many ways to heat and to control it. Most homes already have a modulating boiler
or heat pump that reaches a setpoint by itself, often through a smart thermostat such as
Tado, Honeywell, Nest or Netatmo. Others add a valve on every radiator, or use heaters that
Home Assistant switches itself. The first part of this pattern is the same for all of
them. The last part, [Ways to heat](#ways-to-heat), says what Home Assistant does for each.

It builds on [Manual first](../conventions/manual-first.md),
[Source sensors](../conventions/source-sensors.md), [Notifications](../conventions/notifications.md)
and the [Presence](presence.md) and [Ventilation](ventilation.md) patterns.

## In short

- **Presets with names**: Holiday, Away, Eco, Home and Comfort, each a temperature in a
  helper.
- **Presence picks the preset**: away means Away, asleep means Eco, home means Home. A
  change by hand wins until the situation changes.
- **Zones**: a warm living room, cooler bedrooms and the coolest hall. The difference also
  drives the air through the house.
- **One owner of the schedule**: the device's own schedule or Home Assistant, never both.
- **A window open pauses that room**.
- **Manual first**: on manual, Home Assistant changes nothing.
- **A short safety list**: no temperature reading, a fault, a room that does not get warm; more
  when Home Assistant switches the heaters itself.
- **Leave to the device what it does well**: a modulating boiler or heat pump gets a
  setpoint, not a burner.

## Presets with names

People think in situations, not in degrees. Give each situation a name and a helper with its
temperature:

| Preset | Default | When |
| --- | --- | --- |
| Holiday | 10 °C | away for days: only frost protection |
| Away | 15 °C | nobody home for the day |
| Eco | 17 °C | asleep, or a short absence |
| Home | 20 °C | someone home and awake |
| Comfort | 21 °C | by choice, for a cold evening |

Keep the preset in an `input_select` and the temperatures in `input_number` helpers. One
automation applies the preset: when the preset or the temperature of the active preset
changes, it sets the target of every zone. Changing "Home" from 20 to 19 °C then changes the
house, without touching an automation.

A new `input_number` starts at its minimum. Make the minimum the default, and nothing needs
to be set after the first release.

## Presence picks the preset

The [Presence](presence.md) model already knows the situation. Let it choose:

| Presence | Preset |
| --- | --- |
| away | Away; Holiday after a day away, or by hand |
| asleep | Eco |
| home | Home |
| empty | Eco |

A change by hand wins: someone who turns a room up in an app, on a thermostat or with a
preset in Home Assistant keeps that until the presence state changes, for example to asleep.
Then the model takes over again. Many thermostats have this built in as an override "until
the next change"; use it rather than fight it. Add a preset "Manual" for a target that
nothing changes until the person picks a preset again.

## Zones

A home is not one temperature. A good start:

| Zone | Home | Asleep |
| --- | --- | --- |
| Living room | 20 °C | 17 °C |
| Bedrooms | 17 °C | 17 °C |
| Hall | 16 °C | 16 °C |

Each zone has its own target, and the presets move them together: asleep lowers the living
room, not the bedroom.

Slow systems are the exception. Underfloor heating, and a heat pump on low flow temperatures in
general, take hours to warm up and cool down; the advice is to keep their temperature the same
day and night. Give those zones one target for Away, Eco, Home and Comfort, and lower them only
for Holiday. A night setback there saves little and costs comfort in the morning.

With the hall as the coolest zone, an open door makes the air of a
room mix with the hall, which is how indoor ventilation works (see
[Ventilation](ventilation.md#temperature-zones)). How many zones you can steer depends on the
way you heat; one thermostat for the whole home is one zone.

## One owner of the schedule

A thermostat with its own week schedule and Home Assistant with presets will undo each
other. Choose one owner:

- **The device's schedule**: Home Assistant only switches it to away and back, and leaves
  the times of day to the device. Simple, and it works without Home Assistant.
- **Home Assistant**: the device has no schedule, or one flat block, and presence picks the
  preset. More precise, because it follows what people do, not the clock.

Write down in the package which one it is.

## A window open pauses that room

Heating a room with the window open throws the heat outside. When a window or outside door
of a zone has been open for a few minutes, set that zone to off or frost protection, and
back to its preset when it closes. Many thermostats detect this themselves from a sudden
drop; with a contact sensor it is faster and certain. This is the heating side of "too much
open" in [Ventilation](ventilation.md#context).

## Manual first

The heating gets a [control mode](../conventions/manual-first.md): Automatic or Manual.

- **Automatic**: presence, presets and the window rule do their work.
- **Manual**: Home Assistant changes nothing. The thermostat, its app, the knobs and the panel
  on a heater work as they always did.

There is no automatic way back from manual. The person who chose it decides when it ends.

## Safety

Keep the safety rules in one list, in the package that owns the heating, so it is clear what
still happens on manual:

- **No temperature reading**: when a sensor stops reporting (battery, range, offline), Home
  Assistant keeps showing the last value. When a zone has no new reading for a long time, say
  so. Heating should never run blind.
- **A fault**: a boiler or heat pump error, or a thermostat offline, sends a notification.
- **Not getting warm**: a room that does not reach its target in hours says so.

Frost protection and overheating are usually built into the boiler, the heat pump or the
thermostat. Leave them on there; Home Assistant only adds them when it switches the heaters
itself.

## Ways to heat

Everything above is the same for each way. What Home Assistant does differs:

| Way | Examples | Home Assistant sets | The device does |
| --- | --- | --- | --- |
| A setpoint on a modulating boiler or heat pump | most homes, often via Tado, Honeywell, Nest or Netatmo | the setpoint and the mode | modulating, the flow temperature, its own timing |
| A valve per room | smart radiator valves, underfloor zones | a target per room | opening and closing the valve |
| Heaters Home Assistant switches | electric heaters on smart plugs, a heater with levels | everything: a thermostat and a controller | nothing but heating |

### A setpoint on a modulating boiler or heat pump

This is the common case. A modulating boiler or heat pump, with its thermostat, already
reaches a setpoint by itself, and better than an automation can: it modulates its power and
knows its own delays and its own home. Home Assistant talks to it through
its `climate` entity and only sets what a person could set in the app: the target, the mode,
sometimes a preset of the device. When Home Assistant is down, the heating keeps working.

### A valve per room

Smart radiator valves or underfloor zones turn every room into a zone. Home Assistant sets a
target per room from the preset and the zone table; the system decides how much heat each
room gets. A window rule per room fits here best.

### Heaters Home Assistant switches

Electric heaters on smart plugs, or a heater with power levels, have no brain of their own.
Then Home Assistant is the controller. Split the decision in two:

- **The thermostat** (`generic_thermostat`) holds the target, the presets and the on/off. It
  is what people see and use. Point its heater at a helper switch that is on as soon as any
  step runs.
- **A controller**, an automation, decides how to get there: which heater, which step.

Rules that keep it calm:

- **Steps, not on and off**: with two heaters or a heater with levels, move between
  neighbouring steps instead of between everything and nothing.
- **Look ahead**: if the temperature in five minutes (now plus the recent slope) is close
  enough, keep the step; the room is already warming up.
- **A minimum time per step**: five minutes saves relays and burners, except when heating up
  from cold, switching off or shedding power.
- **Far below the target**: all steps, to warm up fast. **Far above**: off.

**Learn the heat loss.** Over an hour, the energy balance of a space is simple:

```text
heater + internal heat - storage = UA × (T_inside - T_outside)
```

`UA` is the heat loss in watts per degree: ventilation plus the walls. Learn it from the
measured heater power, people and other appliances (everything electric ends up as heat),
and the temperatures inside and out. With `UA`, the controller knows the step that holds the
target, `UA × (target - outside)`, and drops back to it before the target, so it does not
overshoot. It also says, in plain words, how well a place keeps its heat.

**Manual** means here: nothing turns a heater on, off or to another step by itself; the panel
on the heater works, and it runs until someone turns it off.

**The safety list grows**, and wins on manual too:

- **Too hot inside**: above a safe maximum, the thermostat goes off and a notification says
  why.
- **No temperature reading**: after fifteen minutes without a temperature while heating, the
  thermostat goes off.
- **A device fault**: a plug or heater that reports overheating or overload.
- **A power limit**: when the total load goes over the limit, drop straight to the highest
  step that fits, the largest heater first, not everything. Step back up only when the next
  step fits for two minutes with a margin. Set the same limit in the plug or the breaker
  itself, so it also works without Home Assistant.
- **Frost**: below a minimum inside, with the heating off, ask once per cold period: "It is
  6 °C inside, turn on frost protection?" A yes sets the Away preset; a no is not asked again
  until it has been warmer for a while. Let it switch by itself only where that is agreed for
  that place.

## On screen

Follow [UI and UX](../conventions/ui-ux.md):

- **Level 0**: the temperature and the preset in words: "20 °C, Home".
- **Level 1**: the presets as buttons, the target per room, Automatic or Manual.
- **Level 2 and deeper**: the device details, the controller, the learned heat loss and the
  graphs.

A notification only for what someone has to do: a fault, a room that does not get warm,
heating that switched off for safety. Never for a preset that changed.

## Example: presence picks the preset

```yaml
automation:
  - id: heating_preset_from_presence
    alias: Heating - preset from presence
    mode: restart
    triggers:
      - trigger: state
        entity_id: sensor.presence
        not_to: [unknown, unavailable]
    conditions:
      - condition: state
        entity_id: input_select.heating_control_mode
        state: Automatic
      - condition: not
        conditions:
          - condition: state
            entity_id: input_select.heating_preset
            state: Manual
    actions:
      - action: input_select.select_option
        target:
          entity_id: input_select.heating_preset
        data:
          option: >
            {{ {'away': 'Away', 'asleep': 'Eco', 'home': 'Home', 'empty': 'Eco'}
               .get(trigger.to_state.state, 'Eco') }}
```

A second automation applies the preset: it triggers on the preset and on the five
temperature helpers, and sets the target of each zone with `climate.set_temperature`.

## Further reading

In Dutch, from a camper where Home Assistant switches the heater itself:

- [Warm blijven in je camper of caravan](https://offgrid.czyk.nl/leefklimaat/warm-blijven-camper-caravan/):
  from wool socks and a warm bed to heating the space, and staying warm with fresh air.
- [Slim verwarmen off-grid](https://offgrid.czyk.nl/automatisering/slim-verwarmen-dieselkachel-off-grid/):
  a heater that thinks along: the temperature follows what you do, frost protection when
  nobody is there, and a van that learns how well it is insulated.

## Checklist

1. Presets with names, each temperature in a helper; the minimum is the default.
2. Presence picks the preset; a change by hand wins until the situation changes.
3. Zones: living room, bedrooms, hall, with the hall the coolest.
4. One owner of the schedule, written down in the package.
5. A window open pauses that room.
6. Automatic or Manual; on manual Home Assistant changes nothing.
7. Safety: no temperature reading, a fault, a room that does not get warm.
8. Leave to the device what it does well: a boiler or heat pump gets a setpoint, a valve a
   target per room.
9. When Home Assistant switches the heaters: a thermostat plus a controller in steps, the
   learned heat loss, and a longer safety list with overheating, a power limit and frost.
10. Calm screens: the temperature and preset in words first, the technique deeper.
