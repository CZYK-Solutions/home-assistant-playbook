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
- **A level in words**: cheap, normal or expensive, compared with the rest of the day, not a
  fixed number of cents.
- **Shift what can wait**: a device with a known run time starts in the cheapest window that
  still finishes on time.
- **Own solar first**: surplus power is free; use it before buying.
- **Use smart before you store**: shifting a wash to a cheap hour always pays and loses
  nothing. Charging a home battery from the grid loses power in every conversion, and often
  does not pay yet.
- **Plan again every hour**: with the prices and the state of that moment.
- **By hand always wins**: start now is one press; the plan is an offer.
- **Show what it saved**: honestly, compared with starting right away.

## One all-in price

The market price alone says little: taxes and the supplier's markup often double it. Build one
source sensor with the price you actually pay per kWh, for the current hour or quarter, with
the coming prices as an attribute:

```text
all-in = (market price + supplier markup + energy tax) × (1 + VAT)
```

For the Dutch day-ahead prices, the [Energy Prices](https://solutions.czyk.nl/apps/energy-prices/)
app gives both the price per quarter or hour and the cheapest window to run something in.

Keep the markup and the tax as helpers, because they change once or twice a year. Every
calculation below uses this one sensor, so a change in the contract changes everything at
once.

## A level in words

"23 cents" means nothing to most people; "cheap" does. Compare the current price with the
known prices of the day:

| Level | When |
| --- | --- |
| Cheap | in the cheapest third of the known hours |
| Normal | in between |
| Expensive | in the most expensive third |

A relative level works in every season: in winter all hours are dearer, but the cheap ones are
still the moment to run things. Show it with the colours of [Colours](../conventions/colours.md),
green for cheap and orange for expensive, and never as an alarm.

## Shift what can wait

Some devices do not care when they run, as long as they are done in time: a dishwasher, a
washing machine, a hot water tank, a car or a battery to charge. For each, three things are
known:

- **Run time**: how long it runs.
- **Ready by**: when it must be done, set by the person ("by 7 tomorrow").
- **Contiguous or not**: a washing machine cannot pause; charging a car can.

The plan picks the cheapest window that fits (the cheapest-window endpoint of
[Energy Prices](https://solutions.czyk.nl/apps/energy-prices/) does this for you): for a contiguous run the cheapest block of the
run time, otherwise the cheapest separate hours. With the energy per run, it also shows what
the plan costs against starting now: "Start at 02:00, saves €0.40".

The device itself needs a way to be started: a smart plug for a device that resumes after
power returns, a remote start in its own app or integration, or a person who presses start at
the planned time after a notification. Pick the one that works without surprises.

## Own solar first

Power from your own panels costs nothing extra, apart from the feed-in price you give up. When
the panels deliver more than the house uses, that surplus is the cheapest power of the day:

- Run what can wait while there is surplus, before buying in a cheap hour.
- Use a solar forecast for planning the next hours, and the measured surplus for starting.
- Without net metering, feeding back earns much less than buying costs; a surplus is then
  worth using, or storing, even more.

## Use smart before you store

Two ways to profit from cheap hours, and they are not equal:

- **Smart use**: run the washing machine, the dishwasher or the car charger when power is
  cheap. Nothing is lost: the power goes straight into the job. This always pays.
- **Smart charging**: fill a battery when power is cheap and use it later. Every step loses
  power. A home battery on the grid converts twice, AC to DC to charge and DC to AC to use,
  and with the battery's own losses a fifth or more can be gone. The price difference must
  pay for that first.

So shift use first. A hot water tank charged in the cheap hours is smart use too: the heat is
the job. It loses a little heat while it waits, far less than a battery loses in conversion.
[A hot water tank is a thermal battery](https://solutions.czyk.nl/articles/heat-pump-thermal-battery/#idea)
works this out: how much heat by when, the cheapest slots before the showers, nothing to charge
on holiday, and legionella runs in a cheap hour. A home battery charged from the grid only pays when the spread between cheap and
expensive is large; often it is not, yet.

Storing your own solar surplus is different. Without net metering, power you feed back earns
far less than power you buy, so keeping the surplus in a battery for the evening usually does
pay, losses included. With net metering, the grid is your battery for free, and a home battery
mostly does not.

The rule for when grid charging pays:

```text
expensive hour  >  cheap hour / efficiency  +  wear per kWh
```

Efficiency is the round trip from the grid and back, often only 75 to 85 % for a battery
behind an inverter; wear is the price of the battery divided by
the kWh it will deliver in its life. What is already in the battery counts as paid: using it
costs only the wear. Pair each expensive hour with the cheapest hour before it, and stop when
the battery is full or the difference no longer pays.

## Plan again every hour

Prices for tomorrow arrive in the afternoon, the sun hides behind a cloud, someone starts the
oven. A plan made once in the morning is wrong by evening. Recalculate every hour, and on every
change of the inputs, with the state of that moment. Buy only what is needed until the next
known cheap moment.

## By hand always wins

A plan is an offer, not a lock. Every planned device keeps a [control mode](../conventions/manual-first.md):

- **Automatic**: the plan starts and stops it.
- **Manual**: Home Assistant does nothing; the buttons on the device work.
- **Start now**: one press, whatever the price. The plan steps aside for this run.

When the connection has a power limit, the same rules as in [Heating](heating.md) apply: drop
the largest flexible load first, never everything, and step back up with a margin.

## On screen

Follow [UI and UX](../conventions/ui-ux.md):

- **Level 0**: the level in words and what is planned: "Cheap now · dishwasher at 02:00".
- **Level 1**: the planner per device: run time, ready by, start now, and the saving.
- **Level 2 and deeper**: the price graph, the battery plan, the all-in calculation and the
  history of savings.

No notification for a price. Only when a plan needs a person (press start) or failed (the
device did not start).

## Example: the price level

```yaml
template:
  - sensor:
      - name: energy_price_level
        unique_id: energy_price_level
        availability: "{{ states('sensor.energy_price') | is_number }}"
        state: >
          {% set now_price = states('sensor.energy_price') | float %}
          {% set prices = state_attr('sensor.energy_price', 'today') | default([], true) | map('float') | list %}
          {% if prices | count < 3 %}normal
          {% else %}
            {% set sorted = prices | sort %}
            {% set low = sorted[(sorted | count / 3) | int] %}
            {% set high = sorted[(sorted | count * 2 / 3) | int] %}
            {{ 'cheap' if now_price <= low else 'expensive' if now_price >= high else 'normal' }}
          {% endif %}
```

`sensor.energy_price` is the all-in [source sensor](../conventions/source-sensors.md), with the
day's prices in the attribute `today`.

## Further reading

- [A hot water tank is a thermal battery](https://solutions.czyk.nl/articles/heat-pump-thermal-battery/):
  a heat pump's tank charged in the cheapest hours before the showers.
- [Energy Prices](https://solutions.czyk.nl/apps/energy-prices/): what power costs per quarter
  or hour, when to use it, and how Home Assistant turns that into planning and charging.

## Checklist

1. One all-in price as a source sensor; markup and tax as helpers.
2. A level in words, relative to the day, in the colours of the playbook.
3. Devices that can wait have a run time, a ready-by and contiguous or not.
4. The plan picks the cheapest window that is still on time, and shows the saving.
5. Own solar surplus first, with a forecast for planning.
6. Smart use first; a battery charges from the grid only when the difference beats the
   conversion losses and wear, and stores solar surplus when there is no net metering.
7. Plan again every hour and on every change.
8. Automatic, Manual and start now per device; by hand always wins.
9. Under a power limit, the largest flexible load steps back first.
10. Calm screens and no notification for a price.
