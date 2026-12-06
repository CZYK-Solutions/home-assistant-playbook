# Notifications

![A value only becomes a message once it has settled and someone has to act. Then it goes to an audience, not a phone, with a severity the recipient controls, and it disappears again by itself once the problem is gone.](../images/notifications.png)

A notification interrupts someone. That is its job, and also its cost: every message that
did not need to be sent makes the next one easier to ignore. This page describes how to
send fewer notifications that matter more.

It builds on [UI and UX](ui-ux.md) (calm by default, the quietest signal that still works)
and [Source sensors](source-sensors.md).

## In short

- **Only when someone has to act**, and only to the people who can.
- **One script per audience** ("whoever is home", "the owner"); automations never name a
  phone.
- **Severity decides how loud**: info, warning and critical each get their own channel, so
  every person chooses on the phone itself how each level sounds.
- **A fixed tag per subject**: a new message replaces the old one, and the message
  disappears by itself once the problem is gone.
- **Trigger on a condition that has settled**, not on a raw value: a binary sensor with a
  delay and hysteresis.
- **Once**, not every five minutes. Only critical may repeat or escalate.
- **A button where the next step is obvious**: silence, navigate, turn off.

## Only when someone has to act

Before adding a notification, answer three questions:

1. **What should the person do?** If the answer is "nothing, just so you know", it belongs
   on the dashboard as a colour or badge, not on a phone.
2. **Who can do it?** The person at home for an open window; the owner for a backup that
   failed; everyone for smoke.
3. **When does it matter?** Ventilation advice at three in the morning, or while nobody is
   home, helps nobody. Hold it, or skip it.

## One script per audience

Put the mapping from person to phone in one place, a script that sends to an audience.
Automations call the script; when a phone is replaced, only the script changes, just like a
[source sensor](source-sensors.md).

```yaml
script:
  notify_home:
    alias: Notify whoever is home
    mode: parallel
    fields:
      title: {description: Title}
      message: {description: Text}
      tag: {description: Fixed tag; a new message with the same tag replaces the old one}
      severity: {description: "info, warning or critical (default warning)"}
    sequence:
      - variables:
          src_phones:
            person.alex: notify.mobile_app_alex_phone
            person.sam: notify.mobile_app_sam_phone
          targets: >
            {{ src_phones.items()
               | selectattr(0, 'is_state', 'home')
               | map(attribute=1) | list }}
          channels:
            info: {channel: House info, importance: min, ios: passive}
            warning: {channel: House warning, importance: default, ios: active}
            critical: {channel: House critical, importance: high, ios: critical}
          level: "{{ channels[severity | default('warning')] }}"
      - repeat:
          for_each: "{{ targets }}"
          sequence:
            - action: "{{ repeat.item }}"
              continue_on_error: true
              data:
                title: "{{ title }}"
                message: "{{ message }}"
                data:
                  tag: "{{ tag }}"
                  channel: "{{ level.channel }}"
                  importance: "{{ level.importance }}"
                  push:
                    interruption-level: "{{ level.ios }}"
```

If nobody is home, nothing goes out. For subjects that matter while away (a water leak, the
alarm), make a second audience, such as `notify_owner`, instead of a condition in every
automation.

## Severity and channels

Do not decide for the people in the house how loud a message is. Give each severity its own
notification channel (Android) or interruption level (iOS), and let them choose sound and
vibration per channel on their own phone.

| Severity | For | Example |
| --- | --- | --- |
| info | Good to know, no action needed soon | The washing machine is done |
| warning | Act today | Water tank low, a window open while it rains |
| critical | Act now, breaks through do-not-disturb | Smoke, water leak |

On Android a channel is created with the settings of its first message. Choose the channel
names and importance carefully the first time; changing them later means a new channel name.

## A fixed tag, and clear it again

Send every message about one subject with the same `tag`. A new message replaces the old one
instead of stacking up, and when the problem is solved, the automation removes it:

```yaml
automation:
  - id: living_room_co2_notify
    alias: "Living room: ventilate"
    triggers:
      - trigger: state
        entity_id: binary_sensor.living_room_ventilation_advice
    actions:
      - if:
          - condition: state
            entity_id: binary_sensor.living_room_ventilation_advice
            state: "on"
        then:
          - action: script.notify_home
            data:
              title: Living room
              message: The air is stale. Open a window for ten minutes.
              tag: living_room_co2
              severity: warning
        else:
          - action: script.notify_home_clear
            data:
              tag: living_room_co2
```

`notify_home_clear` sends `message: clear_notification` with the same tag to the same
phones. A persistent notification in Home Assistant can follow the same pattern with
`notification_id`.

## Trigger on a settled condition

A raw value crosses a threshold many times a minute. Put the decision in a binary sensor in
the domain, with:

- a **delay** before it turns on (`delay_on: "00:05:00"`), so a short peak is ignored;
- **hysteresis**: on above 1,200 ppm, off only below 1,000, so it does not flap;
- **context**: no advice when a window is already open, or when the value is already
  falling fast.

The notification automation then only reacts to that sensor turning on and off. The same
sensor drives the badge on the dashboard, so screen and phone always agree.

## Once, and only critical repeats

A warning is sent once. If it is still relevant the next morning, a summary is better than
a reminder every hour. Only critical messages may repeat or escalate: to a second person,
to a sound in the house, to a light that turns red.

## Buttons for the obvious next step

When the next step is clear, put it on the message: **Silence** on a smoke alarm,
**Navigate** to the cheapest fuel station, **Turn off** for an appliance left on. The
button calls the same script or control mode as the dashboard does (see
[Manual first](manual-first.md)), so there is one way to do it.

## Checklist

1. What should the person do, and is a phone the quietest way to tell them?
2. Sent through an audience script, never to a named phone.
3. Severity chosen on purpose: info, warning or critical.
4. A fixed tag, and the message is cleared when the problem is gone.
5. Triggered by a settled binary sensor, with delay and hysteresis.
6. Not at night or while nobody is home, unless it is critical.
7. Sent once; only critical repeats.
8. A button where the next step is obvious.
