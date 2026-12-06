# Heating

![Presence picks a preset, the preset sets the target per zone, and a controller decides how to reach it in steps. A safety list sits on top and wins, also on manual.](../images/heating.png)

Heating is where a smart home can save the most and annoy the most. Too clever, and the
heater fights the person who just turned it up; too simple, and it heats an empty house all
day. This pattern keeps the decisions small and in plain words: how warm, where, and why,
and leaves the heater usable by hand at all times.

It builds on [Manual first](../conventions/manual-first.md),
[Source sensors](../conventions/source-sensors.md), [Notifications](../conventions/notifications.md)
and the [Presence](presence.md) and [Ventilation](ventilation.md) patterns.

## In short

- **Presets with names**: Away, Eco, Home and Comfort, each a temperature in a helper.
- **Presence picks the preset**: away means Away, asleep means Eco, home means Home. A
  choice by hand wins until the situation changes.
- **Zones**: a warm living room, cooler bedrooms and the coolest hall. The difference also
  drives the air through the house.
- **How warm and how are two things**: the thermostat holds the target, a controller picks
  the power in steps.
- **Learn the heat loss**: it tells the controller which step can hold the target.
- **Manual first**: on manual, nothing switches the heater by itself; the panel on the heater
  works.
- **A safety list that always wins**: overheating, a silent sensor, a power limit and frost.

## Presets with names

People think in situations, not in degrees. Give each situation a name and a helper with its
temperature:

| Preset | Default | When |
| --- | --- | --- |
| Away | 10 °C | nobody home: only frost protection |
| Eco | 17 °C | asleep, or a short absence |
| Home | 20 °C | someone home and awake |
| Comfort | 21 °C | by choice, for a cold evening |

Keep the preset in an `input_select` and the temperatures in `input_number` helpers. One
automation applies the preset: when the preset or the temperature of the active preset
changes, it sets the thermostat target. Changing "Home" from 20 to 19 °C then changes the
house, without touching an automation.

A new `input_number` starts at its minimum. Make the minimum the default, and nothing needs
to be set after the first release.

## Presence picks the preset

The [Presence](presence.md) model already knows the situation. Let it choose:

| Presence | Preset |
| --- | --- |
| away | Away |
| asleep | Eco |
| home | Home |
| empty | Eco |

A preset chosen by hand wins: someone who picks Comfort on a cold evening keeps Comfort until
the presence state changes, for example to asleep. Then the model takes over again. Add a
preset "Manual" for a target that nothing changes until the person picks a preset again.

## Zones

A house is not one temperature. A good start:

| Zone | Temperature |
| --- | --- |
| Living room | 20 °C |
| Bedrooms | 17 °C |
| Hall | 16 °C |

Give each zone its own target, and let the presets move them together: asleep lowers the
living room, not the bedroom. With the hall as the coolest zone, an open door makes the air
of a room mix with the hall, which is how indoor ventilation works (see
[Ventilation](ventilation.md#temperature-zones)).

## How warm and how

Split the decision in two:

- **The thermostat** (`generic_thermostat` or the device's own `climate` entity) holds the
  target, the presets and the on/off. It is what people see and use.
- **A controller** decides how to get there: which heater, which power step. In a
  `generic_thermostat`, point its heater at a helper switch that is on as soon as any step
  runs, and let an automation pick the step.

Rules that keep it calm:

- **Steps, not on and off**: with two heaters or a heater with levels, move between
  neighbouring steps instead of between everything and nothing.
- **Look ahead**: if the temperature in five minutes (now plus the recent slope) is close
  enough, keep the step; the room is already warming up.
- **A minimum time per step**: five minutes saves relays and burners, except when heating
  up from cold, switching off or shedding power.
- **Far below the target**: all steps, to warm up fast. **Far above**: off.

## Learn the heat loss

Over an hour, the energy balance of a room is simple:

```text
heater + internal heat - storage = UA × (T_inside - T_outside)
```

`UA` is the heat loss in watts per degree: ventilation plus the walls. Learn it from the
measured heater power, people and other appliances (everything electric ends up as heat),
and the temperatures inside and out. Make it a sensor of its own.

With `UA`, the controller knows the step that holds the target: `UA × (target - outside)`.
Heating up from far below, it drops back to that step before the target, so it does not
overshoot. It also says, in plain words, how well a place keeps its heat.

## Manual first

Every heater gets a [control mode](../conventions/manual-first.md): Automatic or Manual.

- **Automatic**: the thermostat, the controller and the presets do their work.
- **Manual**: nothing turns the heater on, off or to another step by itself. The panel on the
  heater works, and a switch and a level in Home Assistant follow it. There is no thermostat
  on manual: the heater runs until someone turns it off.
- **Back to Automatic**: the thermostat takes over at once. If it is off, a heater that was
  turned on by hand goes off.

There is no automatic way back from manual. The person who chose it decides when it ends.

## A safety list that always wins

Some rules are above the control mode. Keep them in one list, in the package that owns the
heater, so it is clear what still happens on manual:

- **Too hot inside**: above a safe maximum, the thermostat goes off and a notification says
  why.
- **A silent sensor**: when the temperature sensor reports nothing for fifteen minutes while
  heating, the thermostat goes off. A heater should never run blind.
- **A device fault**: a smart plug or a heater that reports overheating or overload sends a
  notification.
- **A power limit**: when the total load goes over the limit, drop straight to the highest
  step that fits, the largest heater first, not everything. Step back up only when the next
  step fits for two minutes with a margin. Set the same limit in the plug or the breaker
  itself, so it also works without Home Assistant.
- **Frost**: see below.

## Frost

Frost protection is the one reason to heat an empty place. Below the Away temperature with
the heater off, ask once per cold period: "It is 6 °C inside, turn on frost protection?" A
yes sets the Away preset; a no is not asked again until it has been warmer for a while. Let
it switch by itself only where that is agreed for that place, and say so in the package.

## Heaters on a timer

A heater that is only used now and then, in a bathroom for example, needs no thermostat.
It starts by hand, the power use shows that it runs, and a timer with a duration in a helper
switches it off again. A button stops it early.

## On screen

Follow [UI and UX](../conventions/ui-ux.md):

- **Level 0**: the temperature and the preset in words: "20 °C, Home".
- **Level 1**: the presets as buttons, the target, Automatic or Manual.
- **Level 2 and deeper**: the controller, the steps, the learned heat loss and the graphs.

A notification only for what someone has to do: frost, a fault, a heater that switched off
for safety. Never for a step that changed.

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

A second automation applies the preset: it triggers on the preset and on the four
temperature helpers, and sets the target of the thermostat with `climate.set_temperature`.

## Further reading

In Dutch, from a camper that uses this pattern every day:

- [Warm blijven in je camper of caravan](https://offgrid.czyk.nl/leefklimaat/warm-blijven-camper-caravan/):
  from wool socks and a warm bed to heating the space, and staying warm with fresh air.
- [Slim verwarmen off-grid](https://offgrid.czyk.nl/automatisering/slim-verwarmen-dieselkachel-off-grid/):
  a heater that thinks along: the temperature follows what you do, frost protection when
  nobody is there, and a van that learns how well it is insulated.

## Checklist

1. Presets with names, each temperature in a helper; the minimum is the default.
2. Presence picks the preset; a choice by hand wins until the situation changes.
3. Zones: living room, bedrooms, hall, with the hall the coolest.
4. The thermostat holds the target; a controller picks the step.
5. Neighbouring steps, a look ahead and a minimum time per step.
6. The heat loss learned as a sensor, and used to pick the step that holds the target.
7. Automatic or Manual per heater; on manual nothing switches by itself.
8. One safety list that wins on manual too: too hot, a silent sensor, a fault, a power limit.
9. Frost: ask once per cold period; automatic only where agreed.
10. Calm screens: the temperature and preset in words first, the technique deeper.
