<p align="center"><img src="docs/img/hero.png" alt="Doba on five watches: Forerunner 255S, Venu X1, Epix Pro with three rows and two charts, fēnix 8 and fēnix 7 in night mode" width="100%"></p>

# Doba

**English** · [Русский](README.ru.md) · [Українська](README.uk.md)

Doba is a data-dense, deeply configurable watch face for Garmin watches with an AMOLED or MIP screen: the Epix Pro, fēnix 7, 8 and 9, Forerunner, Venu, vívoactive, MARQ and more (see [Compatibility](#compatibility)). It shows the day at a glance: time, date, weather, daylight, up to nine data fields, history charts and the battery. Almost every part of it can be changed, on the phone or on the watch itself.

*Doba* (доба) is Ukrainian for a full day and night, which is what the top arc draws.

- **52 settings** in nine groups, in English, Russian and Ukrainian
- **9 layouts**, from a single row under a big time to nine fields with two charts
- **33 data fields** and **13 chart metrics**, with three favourite charts you switch by press-and-hold
- **5 always-on modes**, a red **night mode**, a battery saver and presets
- **Laid out to the pixel**: nothing touches the arcs, the edge or a neighbour, at any watch size, with any values
- **Private**: no internet access, nothing leaves the watch
- **Open source** under the MIT licence

**Get it:** [Doba in the Connect IQ Store](https://apps.garmin.com/apps/8fe3bf92-3c61-4ee1-b63c-e20315bc0c86) · [files for installing by cable](../../releases/latest)

## Contents

- [Screenshots](#screenshots)
- [Install](#install)
- [The face at a glance](#the-face-at-a-glance)
- [Changing the settings](#changing-the-settings) · [settings guide with pictures](docs/settings.md)
- [Layouts](#layouts)
- [Charts](#charts)
- [Data fields](#data-fields)
- [Look](#look)
- [Always-on](#always-on)
- [Night mode, status icons and battery saver](#night-mode-status-icons-and-battery-saver)
- [Press and hold](#press-and-hold)
- [Compatibility](#compatibility)
- [Privacy and permissions](#privacy-and-permissions)
- [Questions and answers](#questions-and-answers)
- [Building from source](#building-from-source)
- [Licence](#licence)

## Screenshots

All pictures on this page come from the Connect IQ simulator (Epix Pro 47 mm, unless the banner shows another watch) with sample data.

<table>
<tr>
<td align="center"><img src="docs/img/default.png" width="250" alt="Three rows and two charts"><br><b>Three rows and two charts</b><br>the default: nine fields, two charts</td>
<td align="center"><img src="docs/img/full.png" width="250" alt="Full layout"><br><b>Full</b><br>six fields and a chart</td>
<td align="center"><img src="docs/img/two-charts.png" width="250" alt="Two charts layout"><br><b>Two charts</b><br>two favourites side by side</td>
</tr>
<tr>
<td align="center"><img src="docs/img/three-rows.png" width="250" alt="Three rows layout"><br><b>Three rows</b><br>nine fields</td>
<td align="center"><img src="docs/img/large.png" width="250" alt="Large fields layout"><br><b>Large fields</b><br>bigger numbers, no chart</td>
<td align="center"><img src="docs/img/minimal.png" width="250" alt="Minimal layout"><br><b>Minimal</b><br>a bigger time, one row</td>
</tr>
<tr>
<td align="center"><img src="docs/img/rows-chart.png" width="250" alt="Three rows and a chart"><br><b>Three rows and a chart</b><br>nine fields and a chart</td>
<td align="center"><img src="docs/img/pair-rows.png" width="250" alt="Two rows and two charts"><br><b>Two rows and two charts</b><br>six fields, two charts</td>
<td align="center"><img src="docs/img/big-chart.png" width="250" alt="Big chart layout"><br><b>Big chart</b><br>heart rate by zone</td>
</tr>
<tr>
<td align="center"><img src="docs/img/look-serif.png" width="250" alt="Sakkal Majalla Bold for the time"><br><b>Eight time typefaces</b><br>here Sakkal Majalla Bold</td>
<td align="center"><img src="docs/img/night.png" width="250" alt="Night mode"><br><b>Night mode</b><br>everything in red</td>
<td align="center"><img src="docs/img/aod-full.png" width="250" alt="Always-on, whole face dimmed"><br><b>Always-on</b><br>the whole face, dimmed</td>
</tr>
</table>

## Install

### From the Connect IQ Store (recommended)

1. Open the [Doba page in the Connect IQ Store](https://apps.garmin.com/apps/8fe3bf92-3c61-4ee1-b63c-e20315bc0c86) on your phone, or search for "Doba" in the Connect IQ app.
2. Tap **Install** and wait for the watch to sync.
3. On the watch, hold **MENU** (the middle button on the left), choose **Watch Face**, scroll to **Doba** and choose **Apply**.

Only a store install can be configured from the phone.

### By cable (sideload)

1. Download the `.prg` file for your watch size from the [latest release](../../releases/latest): `Doba-epix2pro42mm.prg`, `Doba-epix2pro47mm.prg` or `Doba-epix2pro51mm.prg`. Release files exist for the Epix Pro (Gen 2) only; other watches install Doba from the store.
2. Connect the watch to a computer with its USB cable. It shows up as a media device (on macOS use a tool such as OpenMTP).
3. Copy the file into the `GARMIN/Apps` folder on the watch and unplug it.
4. Choose Doba in the watch face list, as in step 3 above.

A sideloaded copy is configured from the on-watch menu only: the phone settings need a store install.

## The face at a glance

<p align="center"><img src="docs/img/anatomy.png" alt="The parts of the watch face, numbered" width="820"></p>

| # | Part | What it shows |
|---|---|---|
| 1 | Top arc | The 24-hour day: daylight between sunrise and sunset, a dot for now. Or a level: battery, Body Battery, stress, heart rate, recovery, steps, floors, intensity minutes, time to move, chance of rain, humidity, UV index. |
| 2 | Top row | Sunrise and sunset. Or the next sun event with the day length, a second time zone, the moon phase, or nothing. |
| 3 | Date | Four formats, with or without the week number. |
| 4 | Weather | Conditions and temperature, plus one extra: chance of rain, feels like, high and low, or wind. |
| 5 | Status icons | Only what needs attention: phone disconnected, low battery, Do Not Disturb, sleep mode, alarm, time to move, charging. Each can be switched off. |
| 6 | Seconds | Shown while the watch is awake. AM or PM appears below on a 12-hour clock. |
| 7 | Time | Eight typefaces, three sizes, a separate colour for the minutes. |
| 8 | Data fields | Three to nine slots, each showing any of 33 metrics; three sizes. |
| 9 | Chart | One of your three favourite charts. Press and hold to move to the next. |
| 10 | Device row | Battery level, days of battery left, unread notifications. |
| 11 | Bottom arc | Progress to a goal (steps, floors, intensity minutes) or a level (time to move, battery, Body Battery, stress, heart rate, recovery, chance of rain, humidity, UV index). |

## Changing the settings

**On the phone:** Connect IQ app → your watch → **My Watch Faces** → **Doba** → **Settings**. Changes apply as soon as you save.

On a phone set to Ukrainian the Connect IQ app shows the settings in English: Garmin's store does not support Ukrainian yet ([their bug CIQQA-4192](https://forums.garmin.com/developer/connect-iq/i/bug-reports/ukrainian)). The on-watch menu is in Ukrainian, and the [Ukrainian settings guide](docs/settings.uk.md) gives both names.

**On the watch:** hold **MENU** → **Watch Face** → **Doba** → **Customize**. The same settings as on the phone, except the custom colour, which has to be typed. Watches with 96 KB of watch face memory have no such menu (see [Compatibility](#compatibility)): there the settings come from the phone only.

The settings are split into nine groups, in the order you would go through them: Quick start, Look, Time and date, Data fields, Arcs, Charts, Always-on, Status icons and Behaviour. The watch menu keeps the groups; the Connect IQ app shows the same settings as one list in that order (Garmin's app loses saves inside groups). A setting with a list of values shows an explanation when you open it; switches say what they do in their names.

Not sure where to start? **Quick start → Apply a preset** sets a whole arrangement at once (All data, Health, Active day, Minimal) and keeps your theme and always-on choices. **Reset all settings** in the same list takes everything back to the defaults.

A fresh install starts with the Three rows and two charts layout: amber hours and white minutes, rows that follow the arcs, heart rate, Body Battery and stress above distance, steps and calories, below them floors, intensity minutes and altitude, charts of heart rate and Body Battery, daylight on the top arc, steps on the bottom one, and the whole face dimmed in always-on.

**→ [Settings guide](docs/settings.md):** every setting explained, with pictures of what it changes and of the on-watch menu.

## Layouts

| Layout | Fields | Charts | Notes |
|---|---|---|---|
| Full | 6 | 1 | The default until version 1.6. |
| Large fields | 6 | – | Bigger numbers and icons. |
| Minimal | 3 | – | A bigger time and no top row. |
| Two charts | 3 | 2 | Two favourites side by side, each under its own heading. |
| Big chart | 3 | 1 | One tall chart. |
| Three rows | 9 | – | A slightly smaller time; the lower rows narrow to follow the round screen. |
| Three rows and a chart | 9 | 1 | The fullest: a smaller time, a lower chart, at most three status icons. |
| Two rows and two charts | 6 | 2 | A smaller time; two favourites side by side under six fields. |
| Three rows and two charts | 9 | 2 | The default and the fullest: the smallest time, two low charts side by side under nine fields, at most three status icons. |

Whatever the layout, a row that would not fit shrinks first, then gives up its least important part (units, days of battery, chance of rain), so long values never run into the arcs or each other.

## Charts

<table>
<tr>
<td align="center"><img src="docs/img/zones.png" width="250" alt="Stress as a line coloured by zone"><br>Stress as a line, coloured by level</td>
<td align="center"><img src="docs/img/daily.png" width="250" alt="Steps and distance per day"><br>Steps and distance per day</td>
<td align="center"><img src="docs/img/forecast.png" width="250" alt="Weather forecast chart"><br>Forecast: temperature and chance of rain</td>
</tr>
</table>

Pick up to three **favourite charts** (Chart 1, 2 and 3). **Press and hold** a chart to move to the next favourite; the watch remembers where you stopped. **Auto-rotate** can also step through them every 10 seconds, 30 seconds or minute.

| Setting | Choices |
|---|---|
| Metric | Heart rate, Body Battery, stress, altitude, pressure, sensor temperature, SpO2; steps, floors, calories, distance and intensity minutes per day (seven days); weather forecast (12 hours) |
| Period | 2, 4, 8 or 24 hours for the sensor charts. When the watch holds less history than asked, what there is fills the width. |
| Style | Bars, line, or filled line |
| Colour | The metric's own colour, by zone, or the theme colour |
| Labels | Smallest and largest value, the current value, or none |

**By zone** means: heart rate by your heart rate zones, stress and Body Battery by their four levels, SpO2 by its ranges; for steps and floors, the days that reached the goal keep their colour and the others go grey.

## Data fields

Each slot shows one of these, with its own icon:

| Group | Fields |
|---|---|
| Health | Heart rate, Body Battery, stress, respiration, SpO2, recovery time, VO2 max (running, cycling) |
| Activity | Steps, distance, calories, floors, intensity minutes, climbed today, running and cycling distance this week |
| Weather and surroundings | Wind, chance of rain, feels like, humidity, UV index, high and low today, pressure, sensor temperature, altitude, next sunrise or sunset |
| Time and device | Moon phase, second time zone, week number, alarms, notifications, battery, empty |

<table>
<tr>
<td align="center"><img src="docs/img/fields.png" width="250" alt="Weather and time fields"><br>Weather, sun, moon, second time zone</td>
<td align="center"><img src="docs/img/state.png" width="250" alt="Values coloured by state"><br>Values coloured by state</td>
</tr>
</table>

**Field size** draws the numbers in all slots smaller, or larger where the layout has room. Two switches apply to all slots too: **Show units** hides the small unit labels, and **Colour values by state** paints a value in the colour of its heart rate zone, stress level, Body Battery level, SpO2 range or battery level. Units follow the watch's own settings (metric or statute).

A field shows `--` while the watch has no value for it yet, for example weather before the first sync with the phone.

## Look

<table>
<tr>
<td align="center"><img src="docs/img/look-custom.png" width="250" alt="Custom colour"><br>Custom colour, white minutes, segmented arcs, next sun event and day length</td>
<td align="center"><img src="docs/img/look-purple.png" width="250" alt="Purple theme"><br>Swiss 721, dimmed minutes, thick arcs, second time zone</td>
<td align="center"><img src="docs/img/look-mint.png" width="250" alt="Mint theme"><br>Light typeface, larger time, thin segmented arcs, moon phase, week number</td>
</tr>
</table>

- **Theme:** twelve colours, or your own as six hex digits (typed on the phone, for example `FF8800`).
- **Icons:** each in its own colour, or all in the theme colour.
- **Time:** typeface (Bionic Bold, Roboto Condensed Bold, Swiss 721 Bold, Roboto Condensed, Swiss 721, Noto Sans, Pridi, Sakkal Majalla Bold), size, colour of the minutes, leading zero, seconds.
- **Date:** `SUN 6 DEC`, `06.12`, `SUN 06.12`, or `SUN 6 DEC W49`.
- **Arcs:** what each shows, solid or segmented, thin, normal or thick.
- **Rows by the arcs:** the top row and the device row follow the curve of their arcs: the text bends with the arc, the icons stay upright. They can also run straight.

<p align="center"><img src="docs/img/straight.png" width="250" alt="Straight rows by the arcs"><br>Rows by the arcs: straight</p>

## Always-on

<table>
<tr>
<td align="center"><img src="docs/img/aod-time.png" width="220" alt="Always-on: time and date"><br>Time and date</td>
<td align="center"><img src="docs/img/aod-fields.png" width="220" alt="Always-on: time, date and fields"><br>Time, date and fields</td>
<td align="center"><img src="docs/img/aod-full.png" width="220" alt="Always-on: whole face"><br>Whole face, dimmed</td>
<td align="center"><img src="docs/img/aod-full-two-charts.png" width="220" alt="Always-on: whole face, two charts"><br>The same with two charts</td>
</tr>
</table>

On an AMOLED watch the always-on screen has strict rules: the system blanks any frame brighter than about 10 % of full luminance, and still pixels burn in. Doba therefore dims its colours, leaves out the arcs (a line at the edge cannot be moved) and nudges everything by a few pixels every minute.

**Always-on → Always-on shows** chooses between nothing (a black screen), the time alone, time and date, time with the first row of fields, or the whole face. **Brightness** has two levels. Even the fullest frame with the longest values stays near 7 %.

Always-on itself is switched on in the watch's display settings; Doba only decides what it shows.

## Night mode, status icons and battery saver

<table>
<tr>
<td align="center"><img src="docs/img/night.png" width="250" alt="Night mode"><br>Night mode</td>
<td align="center"><img src="docs/img/status.png" width="250" alt="Status icons beside the time"><br>Status icons beside the time</td>
<td align="center"><img src="docs/img/saver.png" width="250" alt="Battery saver"><br>Battery saver: no seconds, a low battery icon</td>
</tr>
</table>

- **Night mode** turns every colour into a shade of red, which is easier on dark-adapted eyes. It can follow the sun (sunset to sunrise), your sleep time, or Do Not Disturb.
- **Status icons** appear to the left of the time only while their condition holds, most urgent first, at most four at once. Each of the seven has its own switch.
- **Battery saver** hides the seconds and stops the chart auto-rotation when the battery falls below 15 % or 30 %.

## Press and hold

Press and hold a part of the face (touch must be on):

| Where | What happens |
|---|---|
| A data field | Opens the watch's own widget for that metric |
| A chart | Moves to the next favourite chart |
| The date | Opens the calendar |
| The weather | Opens the weather |
| Sunrise or sunset | Opens the sun times |
| Battery, notifications | Open their widgets |

Both kinds of hold can be switched off under **Behaviour**.

## Compatibility

| Screen | Watches |
|---|---|
| AMOLED 360 × 360 | Forerunner 265S, Venu 2S |
| AMOLED 390 × 390 | Epix Pro (Gen 2) 42 mm, MARQ (Gen 2), Approach S70 42 mm, Approach S50, Descent Mk3 43 mm, Descent G2, Forerunner 70, 165, 170 and 570 42 mm, Venu, Venu Mercedes-Benz, D2 Air, Venu 3S, Venu 4 41 mm, vívoactive 5 and 6, Instinct 3 AMOLED 45 mm, Instinct Crossover AMOLED |
| AMOLED 416 × 416 | Epix Pro (Gen 2) 47 mm, epix (Gen 2), quatix 7 Pro and Sapphire, D2 Mach 1, fēnix 8 43 mm, fēnix 9 and 9 Pro 43 mm, fēnix E, Forerunner 265, Approach S72 43 mm, Venu 2 and 2 Plus, D2 Air X10, Instinct 3 AMOLED 50 mm |
| AMOLED 454 × 454 | Epix Pro (Gen 2) 51 mm, D2 Mach 1 Pro, tactix 7 AMOLED Edition, fēnix 8 47 and 51 mm, fēnix 8 Pro (MicroLED too), tactix 8, quatix 8, fēnix 9 47 and 51 mm, fēnix 9 Pro 47 mm, MARQ (Gen 3), D2 Mach 2 and 2 Pro, D2 Air X15, Forerunner 570 47 mm, 965 and 970, Venu 3, Venu 4 45 mm, Approach S70 and S72 47 mm, Descent Mk3i 51 mm |
| AMOLED 466 × 466 | fēnix 9 Pro 51 mm |
| LCD 240 × 240 | Venu Sq and Sq Music |
| AMOLED 320 × 360 | Venu Sq 2 and Sq 2 Music |
| AMOLED 448 × 486 | Venu X1 |
| MIP 218 × 218 | fēnix 5S, fēnix Chronos, Forerunner 255S and 255S Music, vívoactive 4S, Captain Marvel, Rey |
| MIP 240 × 240 | fēnix 5, 5X and 5 Plus series, fēnix 6S and 6S Pro, MARQ (Gen 1), Forerunner 245, 645, 745, 935, 945 and 945 LTE, vívoactive 3, D2 Charlie and Delta, Descent Mk1 and Mk2 S, fēnix 7S and 7S Pro |
| MIP 260 × 260 | fēnix 7 and 7 Pro, quatix 7, fēnix 8 Solar 47 mm, fēnix 9 Pro Solar 47 mm, Forerunner 255 and 255 Music, Forerunner 955, fēnix 6 and 6 Pro, vívoactive 4, Approach S62, First Avenger, Darth Vader |
| MIP 280 × 280 | fēnix 7X and 7X Pro, tactix 7, Enduro 2, 3 and 4, fēnix 8 Solar 51 mm, tactix 8 Solar, fēnix 9 Pro Solar 51 mm, fēnix 6X Pro, Enduro, Descent Mk2 |

Doba needs Connect IQ API level 3.0 or later, and 96 KB of watch face memory or more. Every layout is checked with the longest plausible values on the three Epix sizes and on one watch of each screen in the table (see [docs/building.md](docs/building.md)). Doba is tried on a real Epix Pro 47 mm; on the other watches it has run in the simulator only, so please report anything that looks wrong.

Limits worth knowing:

- Sleep score is not available to watch faces on these watches, so there is no such field.
- The second time zone is set in whole hours from UTC.
- The custom theme colour can only be typed on the phone.
- How far back a chart goes depends on how much history the watch keeps for that sensor.
- A watch without a sensor shows -- for its fields and an empty chart: the Forerunner 70 and vívoactive 6 count no floors, the vívoactive 6 has no barometer.
- Swiss 721 and Sakkal Majalla are not on every watch (not on the fēnix 8 and 9, for one). Where the typeface you picked is missing, the time is drawn in Bionic, or in Roboto Condensed on watches without Bionic.
- Venu 2 and 3, vívoactive 5, Forerunner 255, the Instinct AMOLED watches, Approach S50, Descent G2 and D2 Air X10 have no scalable Roboto Condensed: Doba draws with its own bitmap copy of it. There the rows along the arcs are straight (not on Venu 3), and the time is drawn in Roboto Condensed unless the watch has the typeface you picked (on Venu 3, Noto Sans and Pridi).
- A rectangular screen (Venu Sq 2, Venu X1) shows the round face in its middle.
- Watches with 96 KB of watch face memory (fēnix 5 and 6S, Forerunner 245, 645, 745, 935 and 945, MARQ (Gen 1), vívoactive 3, Venu Sq, D2 Charlie and Delta, Descent Mk1 and Mk2 S) have no settings menu on the watch: set Doba up in the Connect IQ app, so install it from the store there. A copy installed by cable keeps the default settings.
- On the watches with 96 KB, and on the Enduro, fēnix 6 and 6 Pro (112 KB), the larger field size works in the Three rows layout only: beside charts there is no memory for it, and the fields stay at the normal size.
- Where the watch keeps no Body Battery or stress history (fēnix 5, Forerunner 645 and 935, vívoactive 3, D2 and others of their time), those fields show pressure and temperature instead, their charts are skipped, and where no sun times can be had the top row shows the moon.
- Watches older than Connect IQ 4.2 (fēnix 6, vívoactive 4, Venu, Enduro, Descent Mk2 and others of that time) have no widgets to open from a watch face: press and hold does nothing, weekly running and cycling distance show --, and sunrise and sunset come from the place of the weather forecast (the D2 Air, Venu Mercedes-Benz and Approach S62 cannot work them out). The Approach S62 also has no weather, floors or most sensor histories. Venu, vívoactive 4, D2 Air, Venu Sq Music and the Marvel and Star Wars editions do not tell the days of battery left, so the face shows the percentage alone.
- Instinct 3 Solar and Instinct E are not supported: a watch face there gets 64 KB of memory, and Doba needs about 80 KB.
- A MIP screen keeps the whole face while the watch sleeps, without the seconds; the always-on settings are for AMOLED watches and do not show in the menu on a MIP watch.

## Privacy and permissions

Doba has no internet access and no companion app. It reads values from the watch and draws them; nothing is stored or sent anywhere.

| Permission | Why |
|---|---|
| Sensor history | Charts, and the latest Body Battery, stress, SpO2, pressure, temperature and altitude |
| User profile | Heart rate zones (zone colours), usual sleep time (night mode, sleep icon), VO2 max |
| Complications | Sunrise and sunset, weekly running and cycling distance, and opening widgets by press-and-hold |

The store page files the complications permission under "Communication & Data Transmission". For Doba that means talking to the watch's own widgets, not to the internet.

## Questions and answers

**The phone shows no settings for Doba.** The copy on the watch was installed by cable. Install it from the Connect IQ Store, or use the on-watch menu.

**A field or the weather shows `--`.** The watch has no value yet. Weather and the forecast come from the phone; SpO2 needs Pulse Ox to be on; VO2 max needs a recorded activity.

**A chart is empty.** There is no history for that metric yet, or its sensor is switched off.

**The screen is black when the watch sleeps.** Switch on Always On Display in the watch's display settings, and check that **Always-on → Always-on shows** is not set to "Nothing".

**Press and hold does nothing.** Touch may be disabled on the watch, the hold may be switched off under **Behaviour**, or the watch has no widget for that field.

**The night mode does not come on.** "Sunset to sunrise" needs the sun times (a GPS fix or a phone sync); "During sleep time" uses the sleep schedule from your Garmin profile.

**Does it drain the battery?** It draws once a second while the watch is awake and once a minute in always-on. Sensor history is read once a minute at most, and less often for long chart periods. Seconds, auto-rotation and long periods cost the most; the battery saver switches the first two off when the charge is low.

## Building from source

You need the Connect IQ SDK 9.x with the devices listed in `manifest.xml`, a developer key and Python 3.

```bash
./build.sh
```

This regenerates the settings from `tools/options.json` and builds a `.prg` for each watch size plus the store package into `bin/`. How the project is organised, how to add an option, a field or a chart, and how the automatic layout checks work is described in **[docs/building.md](docs/building.md)**.

Bug reports and pull requests are welcome. Please run the checks before sending a change to the layout.

## Licence

[MIT](LICENSE). The watch face draws its own icons and uses the fonts built into the watch; on watches without them it carries bitmap copies of Roboto Condensed ([Apache 2.0](fonts/LICENSE.txt)).

Doba is an independent project and is not affiliated with or endorsed by Garmin. Garmin, Epix, Connect IQ and Body Battery are trademarks of Garmin Ltd. or its subsidiaries. The idea of a data-dense face owes a nod to the long-standing "Data Lover" watch face.
