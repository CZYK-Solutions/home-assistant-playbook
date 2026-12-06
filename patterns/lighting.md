# Lighting

![Scenes with names, made in the light system's app, set the light for a moment. Presence and darkness switch between them, motion only lights the passages, and the app and the wall switch always work. A change by hand wins until the room is empty.](../images/lighting.png)

Light is the part of a smart home people touch most often, so it is where clever automation
annoys the quickest: a lamp that goes off while someone reads, a bright light at three in the
morning, a wall switch that no longer does what it says. This pattern keeps light simple:
named moments instead of percentages, automation only where nobody has to think about it, and
a switch that always works.

It builds on [Manual first](../conventions/manual-first.md),
[UI and UX](../conventions/ui-ux.md) and the [Presence](presence.md) pattern.

## In short

- **The switch on the wall always works**: with or without Home Assistant.
- **Scenes named after moments, made in the light system's app**: Day, Evening, Night, Cleaning. Home
  Assistant activates them; the app and a wall button still work without it.
- **Presence switches the scene**: asleep fades to Night, away fades everything out, coming
  home in the dark turns on a soft light.
- **Dark is measured, not a time**: the sun's elevation or a light sensor.
- **Motion only for passages**: hall, bathroom, outside. Never in a room where people sit
  still.
- **At night, never bright**: motion at night gives a dim, warm light.
- **A change by hand wins** until the room is empty.
- **Fade, do not switch**: light that goes off slowly does not startle.

## The switch on the wall

A smart bulb behind a normal wall switch is the most common trouble with smart light. When the
switch cuts the power, the bulb disappears from Home Assistant, and automations cannot turn it
on any more. Two ways out:

- **A smart switch or a button**: the power stays on, the switch sends a command. Best, because
  it also works when the bulb is controlled by an app or Home Assistant.
- **Keep the old switch, and live with it**: then Home Assistant must expect bulbs to go
  `unavailable`. Some bridges remember a bulb as on after its power is gone, and a group with
  that bulb keeps showing on for days. When a group is on but none of its bulbs is on and at
  least one is unavailable, turn the group off: nothing changes in the room, and the state is
  right again.

Either way, the switch must keep working when Home Assistant is down. Pair a smart button
directly with its bulbs where the system allows it, so light never depends on a server.

## Scenes with names

People think in moments, not in brightness and colour temperature. Name the scenes after the
moment, not after the light:

| Moment | Light |
| --- | --- |
| Day | normal, neutral white |
| Evening | low and warm |
| Night | very dim and warm, enough to find the way |
| Cleaning | everything on full, also for searching |

Use the same moment names in every room, in the app as well. Then a scene is always "room +
moment", the integration brings it in as `scene.living_room_evening`, and an automation can
pick the scene for any room without a list per room. A room that has no Night scene simply
has none; the automation skips it.

**Make the scenes in the light system's own app**, such as Philips Hue, and only activate
them from Home Assistant. The integration brings them in as `scene` entities. Then the same
scene works from the app and from a wall button paired with the bridge, also when Home
Assistant is down for a while. Home Assistant decides when; the light system knows what.

Only lights without such a system (a strip on its own controller, a lamp on a smart plug) get
a scene or script in Home Assistant. Either way, a button, a screen, a voice assistant and an
automation all use the same scene. A colour or an effect of a light strip is a level deeper,
not a scene of its own.

## Presence switches the scene

The [Presence](presence.md) model already knows the situation:

| Presence | Light |
| --- | --- |
| away | everything fades out |
| asleep | fades to Night, then off |
| home, in the dark | coming home: Evening, or Night when asleep, in the entrance |
| empty | the room's lights go off |

Fade in small steps instead of one long transition: not every light supports transitions,
and steps of a few seconds work everywhere. A fade of thirty seconds to a minute tells people
what is happening, and they can stop it.

## Dark is measured

"After sunset" is wrong on a grey winter afternoon and on a bright summer evening. Use the
sun's elevation, or better a light sensor in the room, with a small margin so a passing cloud
does not switch the light on and off. Make the threshold a helper.

## Motion only for passages

Motion turns light on where people pass and do not stay: the hall, the stairs, the bathroom,
the front door. In a room where people sit still, reading or watching a film, motion sensors
see nobody and the light goes off. There, use the presence of the room or nothing at all.

For a passage:

- **On**: motion, only when it is dark.
- **Off**: a few minutes without motion, with a fade.
- **At night** (presence asleep): dim and warm, never bright.
- **By hand wins**: a light that someone switched on by hand is not switched off by motion.
  The motion rule takes over again once the room has been empty for a while.

## A change by hand wins

Whatever turned the light on, a person who changes it decides. Remember that the light was
changed by hand (the `context` of the state change has a user, or a helper per room), and let
automations leave the room alone until it is empty. No control mode is needed for every lamp;
the room is the unit.

## On screen

Follow [UI and UX](../conventions/ui-ux.md):

- **Level 0**: which rooms have light on, at most a count.
- **Level 1**: the scenes as buttons with their names, per room; on and off.
- **Level 2 and deeper**: brightness, colour, effects, the motion rules and their helpers.

A percentage slider is not level 1: people want "Evening", not "37 %".

## Example: a passage light

```yaml
automation:
  - id: hall_light_motion
    alias: Hall - light on motion
    mode: restart
    triggers:
      - trigger: state
        entity_id: binary_sensor.hall_motion
        to: "on"
    conditions:
      - condition: numeric_state
        entity_id: sensor.hall_illuminance
        below: input_number.hall_dark_below
      - condition: state
        entity_id: input_boolean.hall_light_by_hand
        state: "off"
    actions:
      - action: scene.turn_on
        target:
          entity_id: >
            {{ 'scene.hall_night' if is_state('sensor.presence', 'asleep') else 'scene.hall_light' }}
      - wait_for_trigger:
          - trigger: state
            entity_id: binary_sensor.hall_motion
            to: "off"
            for: "00:03:00"
      - action: light.turn_off
        target:
          entity_id: light.hall
        data:
          transition: 10
```

`scene.hall_night` and `scene.hall_light` are scenes from the light system's app. A second
automation sets `input_boolean.hall_light_by_hand` when the light changes with a
user in its context, and clears it after the hall has been empty for half an hour.

## Checklist

1. The wall switch always works, also without Home Assistant; a smart button where possible.
2. Bulbs that lose power are expected: a group that only remembers "on" is turned off.
3. Scenes with names, made in the light system's app and activated from Home Assistant, so
   the app and a wall button keep working without it.
4. Presence switches the scene: away out, asleep to Night, home in the dark a soft light.
5. Dark from the sun's elevation or a light sensor, with the threshold as a helper.
6. Motion only in passages, only in the dark, dim and warm at night.
7. A change by hand wins until the room is empty.
8. Fade in steps, not a hard switch.
9. Calm screens: scenes with names first, percentages and colours deeper.
10. The same moment names in every room, so a scene is always room + moment.
