# UI and UX

![The overview stays quiet and only speaks up when something needs attention. Every tap goes one level deeper, and the technical part waits at the bottom.](../images/ui-ux.png)

A Home Assistant dashboard is not a control room. The people who live in the house want to
know whether everything is fine, and to change something now and then. The person who
built it also wants to debug it. One screen cannot serve both, and a dashboard that shows
everything helps nobody.

The guiding idea: **inform as little and as gently as possible, and only when it is
relevant.** The house should give rest, not attention. Whoever wants more, taps through and
gets more depth at every step.

This page collects what makes that work: a clear purpose, a few fixed meanings, and **screens that go from overview to detail, one level at a time, with the
technical part at the bottom.**

It builds on [Naming](naming.md) and [Manual first](manual-first.md).

## In short

- **Calm by default.** Inform only when it is relevant, in the least intrusive way that
  works. Depth is there on demand, one tap at a time.
- The overview answers one question: **do I need to do something?** If not, it looks almost
  empty, and that is the point.
- **No news, no badge.** Badges only for something that needs attention.
- **Colours mean one thing everywhere**: green is fine, amber needs attention soon, red needs
  action now.
- **Status in words**, from a sensor that does the thinking; the dashboard computes nothing.
- **Screens in levels**: overview, friendly detail with the controls, settings, and the
  technical part at the bottom. Every link goes one level deeper.
- **Controls through the control mode**, plain words until the technical level, nothing
  twice, and only what does something in the current state.
- The best interface is often **no screen**: a wall switch, a button, an NFC tag.

## Calm by default

Every signal costs attention, so choose the quietest one that still works:

| How urgent | How to tell | Example |
| --- | --- | --- |
| Nothing to do | Nothing. A green card if someone looks | Heating on Auto, temperature fine |
| Good to know, no hurry | A colour or badge on the dashboard, visible only while it lasts | Filter due next month, a device not on Auto |
| Act today | A notification, once, to the person who can act | Water tank low |
| Act now | A notification that breaks through, plus a sound or light in the house | Smoke, water leak |

Repeating, nagging or decorative signals wear out attention, and then the one that matters
gets missed. If a signal turns out to be noise, move it a row up rather than living with it.

Depth works the other way round: nothing is hidden, it is just one tap further. The overview
says "fine", the next screen says why, and the screen after that shows the numbers and the
graphs.

## One question per card

Each card on the overview answers a single question: do I need to act? So it shows the mode
(heating on Auto, alarm armed), the direction (charging, stable) and a colour, and links to
the details with one tap. Exact percentages, voltages and graphs are on the detail screens.

The overview for a house might answer three questions:

- Is everything safe?
- Is the energy in balance?
- Is the comfort in order?

If all three are fine, there is little to see.

## Status in words

A card that says "CO2 high, open a window" is more useful than a gauge at 1,240 ppm. Put that
reasoning in a template sensor in the domain (for example `sensor.living_room_climate_status`
with the states `ok`, `warning` and `critical` and a `reason` attribute), and let the
dashboard show it. A dashboard that computes nothing is easier to change and to reuse on a
phone, a wall panel or in a notification.

## Colours and badges

- **Green** is fine, **amber** needs attention soon, **red** needs action now. Use them for
  that and nothing else, so a colour never needs a legend.
- Fixed scales for measured values (temperature, humidity, power, charge) and a Jinja file
  that implements them: [Colours](colours.md).
- **Badges only when something needs attention**: a deviation, an action to take, a device
  that is not on Auto. No news, no badge; the top bar stays calm and means something.
- A badge does not repeat the card right below it.

## Let the overview grow calm

While a system is new, you will keep opening the details to check whether it can be trusted:
is the forecast right, why is it heating now? That is fine. Allow a bit more context on the
overview while trust is low, and move it down a level once the system has proven itself.
Write down per extra item when it may go ("when the forecast was right three weeks in a
row"), so simplifying is a decision and not a feeling.

## Screens in levels


| Level | What | What belongs there |
| --- | --- | --- |
| 0 | Overview (home) | One status card per theme. Badges only when something needs attention. |
| 1 | Detail, friendly | Status in words, the controls (control mode, on/off, level, target), the few values you read daily. |
| 2 | More detail and settings | The "why", trends, settings in plain words. |
| 3 and deeper | Technical | Algorithms, raw and debug sensors, automations, error codes, graphs of the control loop. |

A theme is what the person in the house thinks in: climate, energy, security, the car. It
does not have to match your [domains](packages.md); a dashboard may combine domains freely.

### Rules

1. **Every link goes one level deeper.** A heading or a "More" row links to the next level,
   never from level 0 or 1 straight to level 3.
2. **Controls on level 1, through the control mode.** Show the choice (Auto, On, Off), not
   the raw switch an automation will overrule a minute later. See
   [Manual first](manual-first.md).
3. **Show what is not on Auto.** A badge on level 0 and 1 that is visible only while a device
   is in a manual mode.
4. **Nothing twice.** A setting lives on one settings screen per theme; other screens link
   there.
5. **Plain words on levels 0 to 2**, in the language of the people who live there. Names like
   "Brains enabled", "Temp away" or "UA in W/K" belong on level 3.
6. **Order within a section:** controls first, then status, then targets and limits.
7. **One line of explanation** where a value or button does not speak for itself ("Why is it
   running this fast?").
8. **Show only what does something.** A button that does nothing in the current mode is
   hidden, with `visibility` conditions.
9. **The technical level has a fixed shape**, for example sections or subviews Sensors,
   Settings, Sources and Graphs, so you always know where to look.

### What it looks like

A level 1 view for climate, with a control mode, a badge while it is not on Auto, and one
link to the next level:

```yaml
# dashboards/home.yaml (excerpt): the view "Climate", level 1.
- title: Climate
  path: climate
  type: sections
  subview: true
  back_path: /dashboard-home/overview
  badges:
    - type: entity
      entity: input_select.living_room_heating_control_mode
      visibility:
        - condition: state
          entity: input_select.living_room_heating_control_mode
          state_not: Auto
  sections:
    - type: grid
      cards:
        - type: heading
          heading: Living room
        - type: tile
          entity: input_select.living_room_heating_control_mode
          name: Heating
        - type: tile
          entity: sensor.living_room_temperature_c
          name: Temperature
        - type: tile
          entity: sensor.living_room_co2
          name: Air quality
        - type: tile
          entity: sensor.living_room_heating_status
          name: Why
          tap_action:
            action: navigate
            navigation_path: /dashboard-home/climate-details
```

The overview (level 0) links to this view; `climate-details` (level 2) links on to the
technical views. Each screen has one way down and a back button one way up.

## No screen at all

Often the best interface is not a dashboard. A wall switch, a button next to the door, an NFC
tag at the entrance or a rotary dial does one thing without unlocking a phone. Give the
things you do every day a physical control, and keep the screen for what is rare or
complex. Combined with [Manual first](manual-first.md), the house keeps working when the
screen, the server or the network does not.

## Small screens

A wall panel, a watch or a rotary display gets the same levels, with fewer things per
screen:

- Level 0 is the overview, level 1 the view of one theme, with one press to a menu.
- The menu holds the controls at the top, then a submenu Settings, then a submenu for the
  technical details.
- Show only the lines that do something; what the system controls itself in Auto is not in
  the menu.

## Reviewing existing dashboards

1. List the views of one theme with their level.
2. Per view, look for: jumps to a level that is too deep, technical items too high, double
   badges or settings, jargon on levels 0 to 2, controls that are missing or bypass the
   control mode.
3. Fix one theme at a time.

## Checklist

1. Is this the quietest signal that still works, and only shown while it is relevant?
2. Does the overview answer "do I need to do something?", and look calm when the answer is no?
3. Badges and colours only for attention, with one fixed meaning.
4. Status comes from a sensor; the dashboard computes nothing.
5. Which level is this screen, and which screen is one level up?
6. Every link goes exactly one level deeper.
7. Controls through the control mode, on level 1; a badge while something is not on Auto.
8. Each setting has one place.
9. Plain words until level 3.
10. Nothing visible that does nothing in the current state.
11. Could a physical control do this better?
