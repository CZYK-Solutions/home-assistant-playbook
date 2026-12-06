# Presence

![Away and asleep come from something you do on purpose, and no sensor overrules them. Only then do the signals decide between home and empty. Everything else reads this one model instead of making its own guess.](../images/presence.png)

"Is someone home?" sounds like one question, but a configuration that grows ends up with
several answers to it. The climate card counts carbon dioxide, the energy forecast looks at
the last hour of consumption, the alarm knows you left. Sooner or later they disagree: the
climate card says someone is home while the alarm is set to away, because the CO2 from this
morning has not dropped yet.

This pattern describes one presence model that everything else reads.

It builds on [Source sensors](../conventions/source-sensors.md) and [Packages per domain](../conventions/packages.md), and
[Notifications](../conventions/notifications.md) and [Manual first](../conventions/manual-first.md) lean on it.

## In short

- **One model, four states**: away, asleep, home and empty. Every automation, card and
  forecast reads this sensor instead of its own guess.
- **Intent wins over signals.** Away and asleep come from something a person does on purpose:
  setting the alarm, an away switch, a sleep mode. No sensor can overrule them.
- **Signals only decide between home and empty**: recent activity, motion and
  carbon dioxide.
- **Carbon dioxide as a source, not a level**: count how fast people add it, not how high it is.
- **Leave out what runs without people**, such as a schedule or a timer.
- **A reason next to the state**, so you can see why the model thinks what it thinks.
- **A manual choice** next to Auto, for the days the model gets it wrong.

## One model, four states

| State | Meaning | Comes from |
| --- | --- | --- |
| `away` | Nobody is there, on purpose | Alarm armed away, or an away switch |
| `asleep` | Someone is there and sleeping | Alarm armed night, or a sleep mode |
| `home` | Someone is there and awake | No intent set, and at least one signal |
| `empty` | Probably nobody | No intent set, and no signal |

`away` and `empty` are different on purpose. Away is a decision: lock up, lower the heating,
send nothing to the people who left. Empty is a guess: the heating keeps its setting, and a
signal turns it back to home without anyone doing anything.

The order matters. Check away first, then asleep, then the signals. Once someone has said
they are away, a CO2 level that is still high or a light on a timer does not bring them back.

Anything that used to have its own presence sensor now derives from the model, under its old
name if other things depend on it, such as `binary_sensor.living_room_presence` being on for
home or asleep.

## Intent wins over signals

People are good at telling a house they are leaving, if it is one action they already do:
arming the alarm, a tag by the door, a button on the panel. Use that action as the source of
away, and do not ask for a second one.

The same goes for sleep. A night mode on the alarm, or a sleep switch that also dims the
lights, is a clear signal; motion at night is not.

## Signals decide between home and empty

Every signal is evidence that someone was there recently, and each one fades:

- **Activity**: a light switched by hand, an appliance turned on, consumption above a
  threshold (a kettle, a blanket). Hold it for a while, two hours for example, then let it go.
- **Motion**: holds for half an hour. Ignore the motion of someone walking out of the door
  right after they set away.
- **Carbon dioxide**, see below.

Leave out everything that runs without people: lights on a schedule, a fridge, a robot
vacuum, a display that lights up because the model says someone is home. A signal that follows the
model would keep it on forever.

## Carbon dioxide as a source

A CO2 level is a slow signal. After everyone leaves, it takes hours to drop, so "above
650 ppm means someone is home" stays on long after the door closed, and a
busy evening can keep it on all night.

Count how fast CO2 is being added instead. In a closed space without people, CO2 drops
towards the outdoor level (about 420 ppm) at a steady pace, set by the ventilation. Add that
back to the change you measure, and what remains is what people put in:

```text
source [ppm/h] = change in CO2 [ppm/h] + (CO2 − 420) / time constant [h]
```

The time constant is how long the space takes to lose most of the difference with outside
when nobody is there; measure it once, on an evening you leave, and make it a helper. One
person in a small space adds hundreds to more than a thousand ppm per hour; a closed, empty
space adds close to zero, even while the level is still high.

Use hysteresis: on above a clear source (300 ppm/h, for example), stay on while the source
is still above a lower one (100 ppm/h), and off only after a quiet quarter of an hour. Opening
a window lowers CO2 faster than the time constant expects, so the source looks lower than it
is: a high source always means someone is there.

```yaml
sensor:
  - platform: derivative
    name: living_room_co2_rate
    unique_id: living_room_co2_rate
    source: sensor.living_room_co2
    unit_time: h
    time_window: "00:10:00"

template:
  - sensor:
      - name: living_room_co2_source
        unique_id: living_room_co2_source
        unit_of_measurement: "ppm/h"
        state: >
          {% set co2 = states('sensor.living_room_co2') | float(0) %}
          {% set rate = states('sensor.living_room_co2_rate') | float(0) %}
          {% set tau_h = states('input_number.living_room_co2_time_constant') | float(120) / 60 %}
          {{ (rate + (co2 - 420) / tau_h) | round(0) }}
```

## The model itself

One template sensor, with the intent checks first and a reason as an attribute:

```yaml
template:
  - sensor:
      - name: home_occupancy
        unique_id: home_occupancy
        state: >
          {% set src_alarm = 'alarm_control_panel.home' %}
          {% set alarm = states(src_alarm) %}
          {% if alarm in ['arming', 'armed_away', 'armed_vacation', 'pending', 'triggered']
                or is_state('input_boolean.away_without_alarm', 'on') %}
            away
          {% elif alarm == 'armed_night' or is_state('input_boolean.sleep_mode', 'on') %}
            asleep
          {% elif is_state('binary_sensor.home_activity', 'on')
                  or is_state('binary_sensor.home_motion', 'on')
                  or is_state('binary_sensor.living_room_co2_presence', 'on') %}
            home
          {% else %}
            empty
          {% endif %}
        attributes:
          reason: >
            {% set alarm = states('alarm_control_panel.home') %}
            {% if alarm in ['arming', 'armed_away', 'armed_vacation', 'pending', 'triggered'] %}alarm
            {% elif is_state('input_boolean.away_without_alarm', 'on') %}away switch
            {% elif alarm == 'armed_night' or is_state('input_boolean.sleep_mode', 'on') %}night
            {% elif is_state('binary_sensor.home_activity', 'on') %}activity
            {% elif is_state('binary_sensor.home_motion', 'on') %}motion
            {% elif is_state('binary_sensor.living_room_co2_presence', 'on') %}carbon dioxide
            {% else %}no signals{% endif %}
```

The entities in the example go through [source sensors](../conventions/source-sensors.md) in a real
configuration, so a new alarm panel or CO2 meter changes one line.

## A manual choice

Some days the model is wrong: a guest who does not use the alarm, a weekend of working on the
house with nothing switched on. Give it a [control mode](../conventions/manual-first.md) with Auto and one or
two fixed choices, such as "lived in" and "standby", and let the derived sensors follow that
choice while it is not on Auto.

## Checklist

1. One sensor with away, asleep, home and empty; nothing else guesses on its own.
2. Away and asleep come from an action people already do, and no signal overrules them.
3. Every signal fades by itself.
4. Nothing counts that runs without people, or that follows the model.
5. Carbon dioxide as a source with a measured time constant, not as a level.
6. A reason attribute that says which input decided.
7. A manual choice next to Auto.
