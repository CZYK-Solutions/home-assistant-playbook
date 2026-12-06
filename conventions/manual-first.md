# Manual first

![Automation is a layer on top of things that already work by hand. Your choice per device wins over automation, and only a short safety list wins over your choice.](../images/manual-first.png)

Everything in the house must work by hand. Automation is a layer on top, and for every
device there is a way back to a state where the smart part stays out of the way.

That sounds obvious, until an automation switches the bathroom fan off a minute after you
turned it on, a thermostat overrules the panel on the heater, or the only way to stop a
controller is to pull its plug.

It also matters when the smart part is gone. The server crashes, the internet goes down,
an update breaks an integration, the Wi-Fi drops: the lights, the heating and the fan still
have to work, with their own switches, panels and remotes. Never build something that can
only be operated through Home Assistant.

This page describes a small pattern for both: a **control mode per device**.

It builds on [Naming](naming.md) and [Packages per domain](packages.md).

## In short

- Every device that automations control gets a **control mode**: Auto, plus one or more
  manual states.
- Every automation that drives the device **checks the mode first**.
- A short **safety list** is the only thing that wins over a manual choice.
- The mode **never returns to Auto by itself**. Instead, make visible what is not on Auto.
- Logic that runs on the device itself (an ESP, a thermostat) gets its own switch that
  follows the mode and remembers it.
- A choice made **on the device** is not overwritten: send commands only when something
  changes in Home Assistant.
- Every device keeps working **without Home Assistant**: its own switch, panel or remote,
  and device-side logic that does not depend on the server.

## A control mode per device

Pick the options by what the device can do:

| Device | Options | Example |
| --- | --- | --- |
| Switches on and off | Auto, On, Off | Bathroom fan, dehumidifier, charger |
| Has more states (speed, level, temperature) | Auto, Manual | Roof fan, heater, heat pump |

With On and Off, the mode itself is the manual control: choosing On turns the device on and
keeps it on. With Manual, the automations step back and you control the device in Home
Assistant or on the device itself.

```yaml
# packages/bathroom_fan.yaml

input_select:
  bathroom_fan_control_mode:
    name: Bathroom fan
    options:
      - Auto
      - "On"
      - "Off"

template:
  - binary_sensor:
      # One bridge for the rest of the configuration (see Packages per domain).
      - name: bathroom_fan_auto
        unique_id: bathroom_fan_auto
        state: "{{ is_state('input_select.bathroom_fan_control_mode', 'Auto') }}"

automation:
  - id: bathroom_fan_control_mode_apply
    alias: "Bathroom fan: apply the control mode"
    triggers:
      - trigger: state
        entity_id: input_select.bathroom_fan_control_mode
      - trigger: homeassistant
        event: start
    conditions:
      - condition: template
        value_template: "{{ not is_state('input_select.bathroom_fan_control_mode', 'Auto') }}"
    actions:
      - action: >-
          {{ 'switch.turn_on'
             if is_state('input_select.bathroom_fan_control_mode', 'On')
             else 'switch.turn_off' }}
        target:
          entity_id: switch.system_source_bathroom_fan

  - id: bathroom_fan_humidity
    alias: "Bathroom fan: on while the humidity is high"
    triggers:
      - trigger: numeric_state
        entity_id: sensor.bathroom_humidity_percentage
        above: 75
        id: "on"
      - trigger: numeric_state
        entity_id: sensor.bathroom_humidity_percentage
        below: 65
        id: "off"
    conditions:
      - condition: state
        entity_id: binary_sensor.bathroom_fan_auto
        state: "on"
    actions:
      - action: "switch.turn_{{ trigger.id }}"
        target:
          entity_id: switch.system_source_bathroom_fan
```

The name follows [Naming](naming.md): `<concept>_control_mode`, in the package of the
device. The options can be in your own language in the UI; keep them short, because they
end up on buttons and small screens.

## Every automation checks the mode

The pattern only works if it holds everywhere. Any automation or script that switches,
sets or limits the device gets a condition on the bridge sensor, also the ones in other
packages: a night mode that lowers the fan, an away mode that turns the heater down.

A quick check: search the configuration for the device's entity ID. Every place that
writes to it is either the mode automation, an automation with the condition, or on the
safety list.

## The safety list

Some things must happen whatever the mode: close the main water valve when a leak sensor
gets wet, stop the ventilation when a smoke detector goes off so it does not feed a fire,
switch off an electric heater that runs too hot. Keep that list short and write it down at
the top of the package, so anyone can see what still acts on the device in Manual:

```yaml
# Safety list (also wins in Manual):
#   - Smoke detected: ventilation off.
#   - Space heater above 80 °C or tipped over: plug off.
```

If an item on that list feels like a convenience rather than safety, it does not belong
there. Convenience follows the mode.

## Never back to Auto by itself

It is tempting to return to Auto after an hour, or at midnight. Do not. A manual choice
that silently disappears is exactly the surprise this pattern is meant to prevent, and you
cannot predict why someone chose Manual.

Make it visible instead: a dashboard badge or a sensor that lists the devices not on Auto,
so a forgotten manual mode is noticed rather than undone.

```yaml
template:
  - sensor:
      - name: house_not_on_auto_count
        unique_id: house_not_on_auto_count
        state: >
          {{ states.input_select
             | selectattr('entity_id', 'search', '_control_mode$')
             | rejectattr('state', 'eq', 'Auto')
             | list | count }}
```

## Logic on the device itself

Some devices run their own control loop: a fan on an ESP that picks its speed from CO2, a
heater controller that follows a thermostat. Home Assistant can stop sending commands, but
the device keeps regulating. So:

- Give that control loop its **own switch on the device** ("controller enabled"), stored
  on the device so it survives a reboot or a lost connection.
- The control mode in Home Assistant turns that switch off in Manual and on in Auto, also
  after a restart of Home Assistant and when the device comes back online.
- If someone flips the switch elsewhere (a device page, the device's own screen), the mode
  follows, so there is one truth.

That way Manual keeps working when Home Assistant or the network is down, and nobody ever
has to disconnect a controller to use the device by hand.

## Do not overwrite the device

Many devices have their own buttons, panel or remote. A choice made there is also manual
control, and should stand.

- Send commands **only when something changes** in Home Assistant, not on a timer that
  repeats the last known state.
- With one-way control (infrared, some radio), Home Assistant does not know what was chosen
  on the device. Accept that it shows the old state, rather than "correcting" the device.
- When switching to Manual, release limits that automations set (a maximum speed at night,
  say) once, so they do not quietly cap the manual choice. Then leave them alone.

## Moving an existing configuration

1. List the devices that automations control, and for each one the places that write to it.
2. Start with the device that annoys you most: add the mode, the bridge and the conditions.
3. Write its safety list.
4. Move on to the next device when you touch it anyway.

## Checklist

1. Does an automation control this device? Then it gets a control mode.
2. Auto/On/Off for switching devices, Auto/Manual for devices with more states.
3. Every automation and script that writes to the device checks the mode, or is on the
   safety list.
4. The safety list is short and written at the top of the package.
5. Nothing returns the mode to Auto by itself; the devices not on Auto are visible.
6. Logic on the device has its own stored switch that follows the mode.
7. Commands only on change, so a choice made on the device stands.
8. With Home Assistant or the network down, the device can still be operated by hand.
