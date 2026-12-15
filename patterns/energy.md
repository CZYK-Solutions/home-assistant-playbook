# Energy and prices

![One all-in price per hour becomes a level in words. What can wait moves to the cheapest window that is still on time, own solar comes first, and using smart beats storing in a battery. Every plan can be overruled by hand.](../images/energy.png)

With a dynamic contract, power costs something different every hour, and with solar panels
some hours are free. That makes timing worth money: the same dishwasher run can cost twice as
much at six in the evening as at two at night. Even without a dynamic contract, timing
matters: a cheap hour is an hour with plenty of wind and sun or little demand, so using power
then helps relieve the grid and uses cleaner power. This pattern turns prices into a few plain
decisions, and keeps the people in charge of when things run.

It builds on [Source sensors](../conventions/source-sensors.md),
[Manual first](../conventions/manual-first.md), [Colours](../conventions/colours.md),
[Notifications](../conventions/notifications.md) and the [Heating](heating.md) pattern.

## In short

- **One all-in price**: the market price plus taxes, supplier markup and VAT, per hour or
  quarter. Every decision uses this number.
- **A level in words**: cheap, normal or expensive, compared with the same calendar day, with
  a fixed price as a floor.
- **Shift what can wait**: a device with a known run time starts in the cheapest window that
  still finishes on time.
- **Own solar first**: surplus power is free; use it before buying.
- **Use smart before you store**: shifting a wash to a cheap hour always pays and loses
  nothing. Charging a home battery from the grid loses power in every conversion, and often
  does not pay yet.
- **Plan again every hour**: with the prices and the state of that moment.
- **By hand always wins**: start now is one press; the plan is an offer.
- **Show what it saved**: honestly, compared with starting right away.

## The full rules: the `ha-energy` skill

The complete rules, with the examples and the checklist, are the `ha-energy` skill on
mcp.czyk.nl. That is the one source; this page gives the short version.

- Read them: [mcp.czyk.nl/solutions/ha-playbook](https://mcp.czyk.nl/solutions/ha-playbook/ha-energy/).
- Or let your AI agent apply them while it works, by adding the MCP server:

  ```bash
  claude mcp add --transport http ha-playbook https://mcp.czyk.nl/solutions/ha-playbook/mcp
  ```
