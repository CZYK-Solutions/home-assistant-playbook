# Ventilation

![The room with the most carbon dioxide decides how much to open. Indoor spreads the air to a fresher room, outdoor brings in new air, and either only works when a temperature difference, wind or a fan moves it.](../images/ventilation.png)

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
- **Indoor or outdoor**: an inner door spreads the air that is there, a window or outside
  door brings in new air; both need a temperature difference, wind or a fan to move it.
- **Silent when it is already done**: an open window or fast-falling CO2 means the advice
  was followed.
- **Cooking and showering get their own mode**: a quick rise switches a fan to extract for a
  while, and back when the air is clean.
- **Humidity relative to the rooms around it**: not a fixed percentage, which in a damp
  climate makes a bathroom fan run all day.

## Thresholds as helpers

Two numbers decide everything: up to where the air is good, and from where it is time to
act. Make both helpers, so they can be tuned in the UI without a release.

The defaults are **800 ppm** for good up to and **1200 ppm** for ventilate from, for every
living space: a house, a camper or a tiny house. A small space fills up faster, but that
only means the advice comes sooner, not that the limits change. They are the same limits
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
  ventilation is open, say so: one window can close. The reason: you do not want to throw
  heated air away when the air is already fresh enough.
- **Bad air outside**: when the outdoor air quality warning is high, airing is not the
  answer; say that instead.

## Indoor or outdoor

There are two ways to ventilate a room, and the advice chooses between them:

- **Indoor**: open an inner door and share air with a fresher room. It brings in no new air;
  it only spreads what is there. Enough when one room is a little stuffy and the room next
  to it is still good, useless when the whole home is.
- **Outdoor**: open a window or an outside door and bring in fresh air. The only way to
  lower CO2 everywhere, and the one that costs heat when it is cold.

Either way, **air only moves when something drives it**:

- **A temperature difference**: warm air rises and leaves at the top, cooler air comes in
  at the bottom. Between a warm room and a cold hall, or between inside and a cold night.
- **Wind** on the outside of the building, for the outdoor route.
- **A fan**: an extractor, a roof fan or mechanical ventilation.

When inside and outside are close in temperature and there is no wind, an open window does
little, and an open inner door between two rooms of the same temperature does almost
nothing. Then the advice says so: open two windows on opposite sides so air can cross, or
switch on the fan. A small difference with no wind is the moment a fan earns its place.

### Temperature zones

You can make the indoor route work on purpose: heat the house in zones, so there is always a
difference to drive the air. A good start:

| Zone | Temperature |
| --- | --- |
| Living room | 20 °C |
| Bedrooms | 17 °C |
| Hall | 16 °C |

Common guidance puts living spaces at 19 to 21 °C and bedrooms at 16 to 18 °C; a cooler hall
is the step in between. With the hall as the coolest zone, an open door from the living room
or a bedroom makes the air of that room mix with the hall: warm air flows out at the top of
the door, cooler hall air comes in at the bottom. The hall works as a shared buffer, so every
room on it can air through its own inner door, and the stale air does not stay where it was
made.

Keep per room which doors it has, so the advice never asks for an outside door in a bedroom
that has none. Rooms on the same hall count as neighbours, also a living room that opens onto
the hall without a door.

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
- **While it runs**: extra extraction. The extractor, cooker hood or bathroom fan runs
  higher than normal, so the moist air leaves the house instead of spreading through it.
- **Stop**: after a fixed time (half an hour for cooking, twenty minutes for a shower), or
  earlier when CO2 has been back under "good" for a few minutes, or by hand.
- **Blocked**: when the [presence](presence.md) model says away, or when a safety rule needs
  the fan for something else.

The fan itself keeps a [control mode](../conventions/manual-first.md): on manual, nothing
starts by itself, but the cooking button still works.

### Humidity: compared with the rooms around it

A bathroom fan that switches on a fixed humidity, say 70 %, runs far too often in a damp
climate: on a wet autumn day the whole house sits near that number, and the fan extracts air
that is no wetter than anywhere else. What matters is whether this room is **wetter than the
rooms around it**.

Relative humidity depends on temperature, so compare with a room of about the same
temperature:

- Take the humidity and temperature of the bathroom and of every room that has both.
- Pick the room whose temperature is closest to the bathroom's, and only readings that are
  recent.
- The difference in percentage points is the signal. Above about **6 points**, the room is
  humid: extract. Switch off a few points lower, so it does not flutter.

A shower makes the difference jump within minutes; damp weather moves all rooms together and
leaves it near zero. Keep the threshold as a helper. Comparing dew points or absolute humidity
removes the temperature effect entirely, if all rooms measure temperature well.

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
6. Indoor (inner door) only when a neighbour is fresh, outdoor for new air; only the doors a
   room has, and a fan or cross-ventilation when nothing drives the air.
7. Silent once the advice is followed.
8. A notification only at ventilate, only to whoever is home, never at night.
9. Cooking and showering detected by speed, time-limited, and ended by clean air.
10. Humidity compared with a room of similar temperature, not a fixed percentage.
