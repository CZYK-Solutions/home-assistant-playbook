# Security

![The alarm mode follows presence: off at home, night when asleep, away when away. Each mode has its own triggers, and a trigger gets a silent or a loud response. Cameras record only when armed and the clips leave the house right away. Devices live on their own network and are off when not needed. There is always a code, the siren always stops, and a new alarm starts with a trial period.](../images/security.png)

An alarm that goes off by mistake is worse than no alarm: after the second false alarm people
stop arming it. This pattern keeps security calm and predictable: the alarm follows the
situation people are already in, only the right sensors count in each mode, and nothing is
loud until it has proven itself.

It builds on [Manual first](../conventions/manual-first.md),
[Notifications](../conventions/notifications.md), [Lighting](lighting.md) and the
[Presence](presence.md) pattern.

## In short

- **The alarm panel is the source of truth** for away and asleep; presence follows it.
- **Modes in plain words**: Off, Night, Away, and Away without alarm.
- **Triggers per mode**: at night only the outside and the doors; when away also the windows and
  motion inside.
- **Silent or loud**: record and notify first; the siren only where it helps.
- **Record only when armed**, and move the clips off the machine right away.
- **Devices on their own network**, and without power when they are not needed.
- **Always a code**: on the panel, a keypad or a key tag. A logged-in dashboard may fill it in.
- **Delays**: time to leave and time to come in.
- **A siren that stops**: a time limit, and a stop button.
- **A trial period first**: no siren and no notifications until the false alarms are gone.

## The panel is the source of truth

The alarm says what people intend, which is exactly what the [Presence](presence.md) model
needs: someone who arms Away has left, someone who arms Night is going to sleep. Let presence
follow the panel, not the other way around. Signals like motion and carbon dioxide only decide
between home and empty while the alarm is off.

Use the `manual` alarm control panel of Home Assistant, or the panel of an alarm system you
already have, and keep one panel per home.

## Modes in plain words

| Mode | Panel state | Presence | What it means |
| --- | --- | --- | --- |
| Off | `disarmed` | home or empty | nothing goes off |
| Night | `armed_night` | asleep | the outside and the doors are watched |
| Away | `armed_away` | away | everything is watched |
| Away without alarm | `disarmed` + a switch | away | nobody home, but nothing goes off |

"Away without alarm" is for a short trip, a neighbour who feeds the cat, or a place where an
alarm makes no sense. The away behaviour (lights out, heating lower) still runs; only the
alarm does not. Arming the alarm turns the switch off.

Each mode change can carry the rest of the home: Night fades the lights to Night, Away fades
everything out and lowers the heating, Off in the dark turns on a soft light in the entrance.
Those rules belong to [Lighting](lighting.md) and [Heating](heating.md); they read the mode.

## Triggers per mode

The same sensor means something else in another mode:

| Sensor | Night | Away |
| --- | --- | --- |
| Outside camera: a person | trigger | trigger |
| Outside door opens | trigger | trigger |
| Window opens | ignored | trigger |
| Motion inside | ignored | trigger |
| Smoke | always | always |

Motion inside at night is someone going to the bathroom, and a window opening at night is
someone who wants fresh air: [Ventilation](ventilation.md) may even ask for it. A contact
cannot tell a hand from inside from a hand from outside, so at night the windows do not count;
the outside cameras still see who stands in front of one. A window that is open when Away is
armed does not block arming: the panel leaves that window out, and the notification says
which one.

Keep the list per mode in one place,
the package that owns the alarm, and let every trigger carry its reason: "Person at the
back door", not "Alarm".

## Silent or loud

Not every trigger needs a siren:

- **Silent**: record the cameras, notify, and turn on lights. Right for the first seconds,
  for a camera that sees a person, and for a place where a siren would disturb others.
- **Loud**: the siren, after the entry delay, for a door or motion inside while away.

A silent mode of its own ("Alarm, silent") is useful where neighbours are close or the alarm
is new. The notification goes over the alarm channel of [Notifications](../conventions/notifications.md):
critical, with the reason, and a button to disarm or to stop the siren.

## Recording

Cameras are part of security, and also the easiest way to spy on the people who live there.

- **Only when armed**: nothing is recorded while people are just at home. In Night only the
  cameras that look outside record; cameras inside record only in Away. Better still, turn
  the inside cameras off or point them away while the alarm is off, so nobody has to trust a
  setting.
- **Start with the alarm**: pending and triggered start a recording themselves, also when the
  trigger was a door contact and not the camera. Keep recording in short clips while the alarm
  is pending or triggered, with a maximum.
- **Off the machine, right away**: a clip on the disk of the server means nothing when the
  house burns down or the server is stolen along with the rest. Upload every clip to another
  location as soon as it is written, just like [Backups](../conventions/backups.md): two
  places, access limited to what the upload needs, and a check that it still works.
- **On a metered or slow connection**: send a small version straight away and the full
  quality when the connection allows it.
- **Keep it short**: clear old clips after a couple of weeks, and keep them out of the Home
  Assistant backups.

## The devices themselves

Cameras, plugs and other connected devices are the weakest part of a home network: cheap,
rarely updated and often talking to a cloud. A hacked device should not lead to the laptops
and phones in the same house.

- **A network of their own**: put the devices on a separate network, apart from the personal
  devices. Many modern routers offer this as an IoT or guest network, or as a VLAN. Home
  Assistant may reach into that network; the devices may not reach out of it.
- **No doors from the internet**: no port forwarding to a camera or a hub. Reach the home
  through Home Assistant or a VPN, not through the device.
- **Power off when not needed**: a camera that has no power records nothing and cannot be
  hacked. Put cameras inside, and hubs that only serve the alarm, on a smart plug that
  follows the mode: on when armed, off when people are at home.
- **The basics**: change default passwords, keep the firmware up to date, and remove what
  is no longer used.

## Always a code

Disarming needs a code, also when nobody types it:

- **The panel keeps its code**, in `secrets.yaml`, never in git.
- **A logged-in dashboard** may fill it in: a script disarms with the code, and the button
  calls the script. Whoever is logged in has already proven who they are.
- **A keypad or a screen in the home** asks for the code and passes what was typed. Never
  accept any code because the panel has none.
- **A key tag** (NFC) can disarm: the tag IDs are in `secrets.yaml`, and an automation
  disarms with the code when a known tag is scanned.

Arming may go without a code: nobody breaks in to switch an alarm on.

## Delays

- **Leaving**: thirty seconds or so between arming Away and the alarm being active.
- **Coming in**: thirty seconds between a door opening and the siren, to disarm.
- **Night**: no leaving delay, and a short or no entry delay for outside triggers.

Keep the delays as part of the panel, not in automations, so every way of arming uses them.

## A siren that stops

A siren that keeps going annoys the neighbours and helps nobody. Give it a time limit, a few
minutes, after which the panel falls back to the mode it was in. A stop button silences the
siren without disarming, for a false alarm while the reason is checked.

## A trial period first

A new alarm runs for a while without consequences: no siren and no notifications, only the
panel, the reason and a log on the dashboard. Look every few days at what triggered and why,
tune the triggers per mode, and only then switch on notifications, and later the siren. An
alarm that has never cried wolf gets armed.

## On screen

Follow [UI and UX](../conventions/ui-ux.md):

- **Level 0**: the mode in words, and only something more when it is triggered or a door is
  open while armed.
- **Level 1**: the modes as buttons, disarm, stop the siren, and what triggered last.
- **Level 2 and deeper**: the triggers per mode, the cameras, the delays and the log.

## Example: disarm from the dashboard

```yaml
script:
  security_disarm:
    alias: Security - disarm
    mode: single
    sequence:
      - action: alarm_control_panel.alarm_disarm
        target:
          entity_id: alarm_control_panel.home
        data:
          code: !secret security_alarm_code
```

The dashboard button calls `script.security_disarm`; the panel itself keeps
`code: !secret security_alarm_code`, so a keypad still has to send the right code.

## Checklist

1. One alarm panel per home; presence follows its mode.
2. Off, Night, Away and Away without alarm, in plain words.
3. Triggers per mode in one place, each with its reason.
4. Silent first, loud only where it helps; notifications on the alarm channel.
5. Recording only when armed, clips uploaded off the machine right away.
6. Connected devices on their own network, and without power when not needed.
7. The panel always has a code; a logged-in dashboard fills it in through a script.
8. Delays for leaving and coming in, set on the panel.
9. A siren with a time limit and a stop button.
10. A trial period without siren or notifications before it is real.
11. Calm screens: the mode in words first, the triggers and log deeper.
