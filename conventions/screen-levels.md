# Screens in levels

A dashboard that shows everything helps nobody. The person who wants to turn the heating up
gets a wall of sensors, and the person who wants to debug the heating has to scroll past
buttons. This page describes a simple rule: **screens go from high level to detail, one level
at a time, and the technical part is always at the bottom.**

It builds on [Naming](naming.md) and [Manual first](manual-first.md).

## In short

- Level 0 is the overview, level 1 is a friendly detail screen with the controls, level 2
  explains and holds the settings, level 3 and deeper is for the technician.
- **Every link goes one level deeper.** No jump from the overview straight into graphs and
  debug sensors.
- **Controls live on level 1, through the control mode**, not on the raw device switch.
- **Nothing twice.** A setting has one place; elsewhere, link to it.
- **Plain words on levels 0 to 2.** Entity IDs, English jargon and units that need
  explanation wait until level 3.
- **Show only what does something** in the current state.

## The levels

| Level | What | What belongs there |
| --- | --- | --- |
| 0 | Overview (home) | One status card per theme. Badges only when something needs attention. |
| 1 | Detail, friendly | Status in words, the controls (control mode, on/off, level, target), the few values you read daily. |
| 2 | More detail and settings | The "why", trends, settings in plain words. |
| 3 and deeper | Technical | Algorithms, raw and debug sensors, automations, error codes, graphs of the control loop. |

A theme is what the person in the house thinks in: climate, energy, security, the car. It
does not have to match your [domains](packages.md); a dashboard may combine domains freely.

## Rules

1. **Every link goes one level deeper.** A heading or a "More" row links to the next level,
   never from level 0 or 1 straight to level 3.
2. **Controls on level 1, through the control mode.** Show the choice (Auto, On, Off), not
   the raw switch an automation will overrule a minute later. See
   [Manual first](manual-first.md).
3. **Show what is not on Auto.** A badge on level 0 and 1 that is visible only while a device
   is in a manual mode.
4. **Nothing twice.** A badge does not repeat the card right below it. A setting lives on one
   settings screen per theme; other screens link there.
5. **Plain words on levels 0 to 2**, in the language of the people who live there. Names like
   "Brains enabled", "Temp away" or "UA in W/K" belong on level 3.
6. **Order within a section:** controls first, then status, then targets and limits.
7. **One line of explanation** where a value or button does not speak for itself ("Why is it
   running this fast?").
8. **Show only what does something.** A button that does nothing in the current mode is
   hidden, with `visibility` conditions.
9. **The technical level has a fixed shape**, for example sections or subviews Sensors,
   Settings, Sources and Graphs, so you always know where to look.

## What it looks like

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

1. Which level is this screen, and which screen is one level up?
2. Every link goes exactly one level deeper.
3. Controls through the control mode, on level 1.
4. A badge while something is not on Auto.
5. Each setting has one place.
6. Plain words until level 3.
7. Nothing visible that does nothing in the current state.
