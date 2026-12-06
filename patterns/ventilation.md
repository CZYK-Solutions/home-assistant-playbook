# Ventilation

![The room with the most carbon dioxide decides. The further it is above "good", the more to open, adjusted for the weather and for what is already happening, and silent once someone has acted on it.](../images/ventilation.png)

Fresh air is the part of the indoor climate people notice last: carbon dioxide rises slowly,
and by the time the room feels stuffy, concentration and sleep have already suffered. A
CO2 meter makes it visible. This pattern turns that number into advice someone can act on,
and leaves the windows to the people who live there.

It builds on [Colours](../conventions/colours.md), [Manual first](../conventions/manual-first.md),
[Notifications](../conventions/notifications.md) and the [Presence](presence.md) pattern.

## In short

- **Advice, not automation**: windows and doors are for people. Only a fan or mechanical
  ventilation is switched, and it has a control mode like any other device.
- **Two thresholds as helpers**: "good up to" and "ventilate from", with sensible defaults.
- **The highest room, not the average**: one full bedroom disappears in an average.
- **Steps instead of one alarm**: the further above "good", the more to open.
- **Context in the advice**: cold outside means a short airing; air that is already
  improving needs nothing; a fresher room next door may be enough.
- **Inner door or outside door**: an inner door shares air with the rest of the home, an
  outside door brings in fresh air. Advise the one that helps, and only doors the room has.
- **Silent when it is already done**: an open window or fast-falling CO2 means the advice
  was followed.
- **Cooking and showering get their own mode**: a quick rise switches a fan to extract for a
  while, and back when the air is clean.

## Thresholds as helpers

Two numbers decide everything: up to where the air is good, and from where it is time to
act. Make both helpers, so they can be tuned in the UI without a release.

| Space | Good up to | Ventilate from |
| --- | --- | --- |
| House | 800 ppm | 1200 ppm |
| Small space (camper, tiny house) | 600 ppm | 1200 ppm |

A small space fills up much faster, so it starts advising earlier. These are the same limits
as `colour_air` in [Colours](../conventions/colours.md), so the colour on the card and the
advice always agree.

A new `input_number` starts at its minimum. Make the minimum the default, and nothing needs
setting after the first restart.

## The highest room

With a meter in several rooms, look at the highest one and name it in the advice: "Bedroom
1,150 ppm: open a window". An average of four rooms hides the one with three people in it.
Rooms without a working meter do not count, instead of counting as zero. Per floor, the
same rule.

## Steps

Between "good" and "ventilate" the advice grows with the number:

| Step | CO2 | Advice |
| --- | --- | --- |
| 0 | below good | Air is good |
| 1 | just above good | Open a window |
| 2 | a third of the way | Open a second window |
| 3 | two thirds of the way | Open the outside door for a moment |
| 4 | above ventilate | Too high: open windows and the outside door |

Keep the step and a percentage of the scale as attributes. The step drives the badge and
the notification; the percentage can later drive mechanical ventilation directly.

## Context

The same number does not always need the same advice:

- **Cold outside**: below about 8 °C, advise a short airing, ten minutes with the window wide
  open, instead of a window left ajar for hours.
- **Already improving**: when CO2 falls fast, by 150 ppm per hour or more, someone has
  already opened something. Say "falling, leave it".
- **Too much open**: when the air is good, the heating is on and more than the usual
  ventilation is open, say so: one window can close.
- **Bad air outside**: when the outdoor air quality warning is high, airing is not the
  answer; say that instead.

## Inner door or outside door

The two doors do different things. An **outside door** brings in fresh air, fast: the
quickest way to clear a room, and the most expensive when it is cold. An **inner door**
only shares air with the rest of the home: enough when one room is a little stuffy and
the room next to it is still good, useless when the whole home is.

- **A little stuffy, fresher room next door**: open the inner door, and name that room
  ("Bedroom 950 ppm: open the door to the hall, office 640 ppm").
- **Stuffy everywhere, or above ventilate**: a window, or the outside door for a moment.
- **No outside door in the room**: a bedroom gets window advice only. Keep per room which
  doors it has, so the advice never asks for a door that is not there.
- **Rooms on the same hall count as neighbours**, also a living room that opens onto the
  hall without a door.

## Silent when it is already done

With window and door sensors, the advice knows when it was followed: step 1 with a window
open, step 2 with two windows or the outside door. An open inner door only counts for the
advice to open it. Then the badge disappears and no notification
goes out. Without sensors, fast-falling CO2 is the same signal.

## Badge and notification

- **Badge**: amber for stuffy, red for ventilate, and only visible when it applies (see
  [UI and UX](../conventions/ui-ux.md)).
- **Notification**: only at "ventilate", only after it has lasted a few minutes, only to
  whoever is [home](presence.md), not at night, and not when the advice is already followed.
  A fixed tag clears it once the air is good again ([Notifications](../conventions/notifications.md)).

## Cooking and showering

Cooking and a hot shower add CO2 and moisture far faster than breathing: several hundred
ppm in a few minutes, where people in a room add tens. That speed is the trigger.

- **Start**: a rise of about 80 ppm per minute over five minutes, only when someone is home
  and awake, not shortly after the last run. A button for "cooking" and "shower" starts it
  by hand.
- **While it runs**: the fan extracts instead of blowing in, still controlled by CO2, within
  the limits that were already set.
- **Stop**: after a fixed time (half an hour for cooking, twenty minutes for a shower), or
  earlier when CO2 has been back under "good" for a few minutes, or by hand.
- **Blocked**: when the [presence](presence.md) model says away, or when a safety rule needs
  the fan for something else.

The fan itself keeps a [control mode](../conventions/manual-first.md): on manual, nothing
starts by itself, but the cooking button still works.

## The advice sensor

```yaml
template:
  - sensor:
      - name: living_room_co2_advice
        unique_id: living_room_co2_advice
        availability: "{{ states('sensor.living_room_co2') | is_number }}"
        state: >
          {% set co2 = states('sensor.living_room_co2') | float(0) %}
          {% set good = states('input_number.co2_good_up_to') | float(800) %}
          {% set high = [states('input_number.co2_ventilate_from') | float(1200), good + 150] | max %}
          {% set f = (co2 - good) / (high - good) %}
          {% set cold = states('sensor.outdoor_temperature') | float(99) < 8 %}
          {% set falling = states('sensor.living_room_co2_rate') | float(0) <= -150 %}
          {% if co2 < good %}Air is good
          {% elif falling %}Falling, leave it
          {% elif co2 >= high %}Too high: {{ 'air briefly, windows and outside door wide open' if cold else 'open windows and the outside door' }}
          {% elif f >= 2/3 %}Stuffy: open the outside door for a moment
          {% elif f >= 1/3 %}Open a second window
          {% else %}{{ 'Air briefly' if cold else 'Open a window' }}
          {% endif %}
        attributes:
          step: >
            {% set co2 = states('sensor.living_room_co2') | float(0) %}
            {% set good = states('input_number.co2_good_up_to') | float(800) %}
            {% set high = [states('input_number.co2_ventilate_from') | float(1200), good + 150] | max %}
            {% set f = (co2 - good) / (high - good) %}
            {{ 4 if co2 >= high else 3 if f >= 2/3 else 2 if f >= 1/3 else 1 if co2 >= good else 0 }}
```

`sensor.living_room_co2_rate` is a `derivative` sensor over ten minutes, in ppm per hour;
`sensor.living_room_co2` goes through a [source sensor](../conventions/source-sensors.md).

## Further reading

In Dutch, from a camper that uses this pattern every day:

- [Ventileren in je camper of caravan](https://offgrid.czyk.nl/leefklimaat/slim-ventileren-luchtkwaliteit/):
  what the CO2 values mean, how air really moves, why blowing in sometimes beats extracting,
  and sleeping in fresh air without getting cold.
- [Slim ventileren: de dakventilator volgt de CO₂](https://offgrid.czyk.nl/automatisering/slim-ventileren-camper-co2-dakventilator/):
  a roof fan that follows the CO2 by itself: just enough, quietly, without blowing all the heat
  outside.

## Checklist

1. Advice in plain words; only a fan is switched, and it has a control mode.
2. Two thresholds as helpers, the same ones the colours use.
3. The highest room, named in the advice; rooms without a meter do not count.
4. Steps between good and ventilate, with the step as an attribute.
5. Cold outside, falling CO2 and a fresher room next door change the advice.
6. An inner door when a neighbouring room is fresh, an outside door for fresh air, and only
   the doors a room has.
7. Silent once the advice is followed.
8. A notification only at ventilate, only to whoever is home, never at night.
9. Cooking and showering detected by speed, time-limited, and ended by clean air.
