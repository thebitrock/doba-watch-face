# Settings guide

[← Back to the main page](../README.md)

Every setting of Doba, in the order the Connect IQ app and the on-watch menu show them: what it does, its values and the default (in **bold**). The explanations are the same ones the Connect IQ app shows when you pick a value from a list. This page is generated from `tools/options.json`, the table the watch face is built from.

The pictures of the watch face come from the Connect IQ simulator (Epix Pro 47 mm) with sample data.

## Where the settings are

### On the phone

1. Open the **Connect IQ** app (the watch must be connected).
2. Tap your watch at the top, then **My Watch Faces**.
3. Tap **Doba**, then **Settings**.
4. The settings come as one list, in the order of the groups below. Tap a setting to see its explanation and choose a value.
5. Tap **Save** (or go back): the watch face changes at once.

The phone settings work for a copy installed from the Connect IQ Store. A copy installed by cable is set up from the watch.

### On the watch

1. Hold **MENU** (the middle button on the left) and choose **Watch Face**.
2. Scroll to **Doba** and choose **Customize**.
3. Pick a group, then a setting, then a value. Every choice is saved at once.
4. Press **BACK** until you are on the watch face again.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/menu-eng-1.png" width="200" alt=""><br>Groups</td>
<td align="center" valign="top" width="220"><img src="img/menu-eng-2.png" width="200" alt=""><br>A group</td>
<td align="center" valign="top" width="220"><img src="img/menu-eng-3.png" width="200" alt=""><br>Values of a setting</td>
</tr>
</table>

The watch menu has everything except the custom theme colour, which has to be typed on the phone.

**New here?** Start with **Quick start → Apply a preset**, look at the result, then change single settings.

### Groups

1. [Quick start](#presets): One tap sets up a whole arrangement. Fine-tune it in the groups below.
2. [Look](#look): Colours and the overall arrangement of the face.
3. [Time and date](#time): How the time and the date are written.
4. [Data fields](#slots): What each field shows. Fields are numbered left to right, row by row; a layout uses the first 3, 6 or 9 of them.
5. [Arcs](#arcs): The two arcs at the edge of the screen and the rows next to them.
6. [Charts](#charts): Up to three favourite charts. Press and hold a chart on the watch to switch to the next one.
7. [Always-on](#aod): What stays on the screen while the watch sleeps. Always On Display itself is switched on in the watch's display settings.
8. [Status icons](#status): Small icons to the left of the time. Each appears only while its condition holds; switch off the ones you do not need.
9. [Behaviour](#behave): Press-and-hold, battery saving and the night mode.

<a name="presets"></a>
## 1. Quick start

One tap sets up a whole arrangement. Fine-tune it in the groups below.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/full.png" width="200" alt=""><br>All data</td>
<td align="center" valign="top" width="220"><img src="img/preset-health.png" width="200" alt=""><br>Health</td>
<td align="center" valign="top" width="220"><img src="img/preset-active.png" width="200" alt=""><br>Active day</td>
<td align="center" valign="top" width="220"><img src="img/preset-minimal.png" width="200" alt=""><br>Minimal</td>
</tr>
</table>

#### Apply a preset

Sets layout, fields, arcs and charts at once and keeps your theme. The list then returns to «—».

Values: **—** · All data · Health · Active day · Minimal · Reset all settings

<a name="look"></a>
## 2. Look

Colours and the overall arrangement of the face.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/full.png" width="200" alt=""><br>Full</td>
<td align="center" valign="top" width="220"><img src="img/large.png" width="200" alt=""><br>Large fields</td>
<td align="center" valign="top" width="220"><img src="img/minimal.png" width="200" alt=""><br>Minimal</td>
<td align="center" valign="top" width="220"><img src="img/two-charts.png" width="200" alt=""><br>Two charts</td>
</tr>
<tr>
<td align="center" valign="top" width="220"><img src="img/big-chart.png" width="200" alt=""><br>Big chart</td>
<td align="center" valign="top" width="220"><img src="img/three-rows.png" width="200" alt=""><br>Three rows</td>
<td align="center" valign="top" width="220"><img src="img/rows-chart.png" width="200" alt=""><br>Three rows and a chart</td>
<td align="center" valign="top" width="220"><img src="img/pair-rows.png" width="200" alt=""><br>Two rows and two charts</td>
</tr>
<tr>
<td align="center" valign="top" width="220"><img src="img/default.png" width="200" alt=""><br>Three rows and two charts</td>
</tr>
</table>

#### Theme colour

The colour of the time. With «Icon colours» set to the theme colour it also paints icons, arcs and charts.

Values: White · Cyan · **Amber** · Green · Red · Orange · Pink · Purple · Blue · Mint · Yellow · Silver · Custom colour

#### Custom colour (6 hex digits)

Used when «Theme colour» is «Custom colour». Example: FF8800 is orange.

Values: text typed on the phone; default **FF8800**

#### Icon colours

Each icon in its own colour, or everything in the theme colour.

Values: **Coloured** · Theme colour

#### Layout

How many fields and charts are on the face. Full: 6 fields and a chart. Large fields: 6 big fields. Minimal: a big time and 3 fields. Two charts, Big chart: 3 fields and charts. Three rows: 9 fields. Three rows and a chart, Two rows and two charts: dense, with a smaller time. Three rows and two charts: the fullest, 9 fields and 2 charts.

Values: Full · Large fields · Minimal · Two charts · Big chart · Three rows · Three rows and a chart · Two rows and two charts · **Three rows and two charts**

#### Top row (under the top arc)

What the small row at the very top shows. The Minimal layout has no such row.

Values: **Sunrise and sunset** · Next sun event and day length · Second time zone · Moon phase · Nothing

#### Next to the temperature

One more weather value after the temperature. It is the first thing to go when the row runs out of room.

Values: **Chance of rain** · Feels like · High and low · Wind · Nothing

<a name="time"></a>
## 3. Time and date

How the time and the date are written.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/look-custom.png" width="200" alt=""><br>Roboto Condensed Bold, white minutes, date «SUN 06.12»</td>
<td align="center" valign="top" width="220"><img src="img/look-purple.png" width="200" alt=""><br>Swiss 721 Bold, dimmed minutes, no leading zero, date «06.12»</td>
<td align="center" valign="top" width="220"><img src="img/look-mint.png" width="200" alt=""><br>Roboto Condensed, larger time, grey minutes, date with the week number</td>
<td align="center" valign="top" width="220"><img src="img/look-classic.png" width="200" alt=""><br>Swiss 721</td>
</tr>
<tr>
<td align="center" valign="top" width="220"><img src="img/look-round.png" width="200" alt=""><br>Noto Sans</td>
<td align="center" valign="top" width="220"><img src="img/look-slab.png" width="200" alt=""><br>Pridi</td>
<td align="center" valign="top" width="220"><img src="img/look-serif.png" width="200" alt=""><br>Sakkal Majalla Bold</td>
</tr>
</table>

#### Show seconds

Seconds beside the time while the watch is awake.

Values: **on** · off

#### Time typeface

The typeface of the big time digits: bold and squared (Bionic), narrow (Roboto Condensed), classic (Swiss 721), round (Noto Sans), slab (Pridi) or with serifs (Sakkal Majalla). Not every watch has every typeface: where one is missing, the time is drawn in Bionic, or in Roboto Condensed on watches without Bionic.

Values: **Bionic Bold** · Roboto Condensed Bold · Swiss 721 Bold · Roboto Condensed · Swiss 721 · Noto Sans · Pridi · Sakkal Majalla Bold

#### Time size

A larger time shrinks by itself when it would not fit.

Values: Smaller · **Normal** · Larger

#### Colour of the minutes

Lets the hours stand out: the minutes can be white, grey or a dimmed theme colour.

Values: Theme colour · **White** · Grey · Theme colour, dimmed

#### Leading zero (09:05)

On: 09:05. Off: 9:05. Applies to the 24-hour clock.

Values: **on** · off

#### Date format

Examples: SUN 6 DEC, 06.12, SUN 06.12, SUN 6 DEC W49 (with the week number).

Values: **Weekday, day, month** · Day.month · Weekday, day.month · Weekday, day, month, week

<a name="slots"></a>
## 4. Data fields

What each field shows. Fields are numbered left to right, row by row; a layout uses the first 3, 6 or 9 of them.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/three-rows.png" width="200" alt=""><br>Nine fields: fields 1–3 in row 1, 4–6 in row 2, 7–9 in row 3</td>
<td align="center" valign="top" width="220"><img src="img/fields.png" width="200" alt=""><br>Weather, sun, moon, second time zone, climb, week number</td>
<td align="center" valign="top" width="220"><img src="img/state.png" width="200" alt=""><br>Values coloured by state</td>
</tr>
</table>

#### Field 1: row 1, left

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Heart rate**

#### Field 2: row 1, centre

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Body Battery**

#### Field 3: row 1, right

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Stress**

#### Field 4: row 2, left

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Distance**

#### Field 5: row 2, centre

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Steps**

#### Field 6: row 2, right

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Calories**

#### Field 7: row 3, left

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Floors**

#### Field 8: row 3, centre

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Intensity minutes**

#### Field 9: row 3, right

The metric this field shows. Fields 4–6 need a layout with two or three rows, fields 7–9 one with three: «Three rows», «Three rows and a chart» or «Three rows and two charts».

Values: any of the [data fields](#data-fields); default **Altitude**

#### Field size

The size of the numbers in all fields. «Larger» changes nothing in «Large fields» and «Minimal», which have the largest size already, and in «Three rows and two charts», which has no room for it. On watches with 96 or 112 KB of memory for a face (Forerunner 945, fēnix 5, Enduro and others) it works in «Three rows» only. A value too long for its row brings all rows back to a smaller size: with the default fields in «Full», 8421 steps are drawn large, 12480 are not.

Values: Smaller · **Normal** · Larger

#### Show units (km, min, %)

Small unit labels after the values.

Values: **on** · off

#### Colour values by state

Paints heart rate by zone, stress and Body Battery by level, SpO2 and battery by range.

Values: **off** · on

#### Second time zone: offset from UTC

For the «Second time zone» field and top row. Kyiv is UTC+2 in winter and UTC+3 in summer, London UTC and UTC+1.

Values: UTC−12 … UTC+14, whole hours; default **UTC**

<a name="arcs"></a>
## 5. Arcs

The two arcs at the edge of the screen and the rows next to them.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/straight.png" width="200" alt=""><br>Rows by the arcs: straight</td>
<td align="center" valign="top" width="220"><img src="img/look-custom.png" width="200" alt=""><br>Segmented arcs; top arc: stress, bottom arc: Body Battery</td>
<td align="center" valign="top" width="220"><img src="img/look-purple.png" width="200" alt=""><br>Thick arcs</td>
<td align="center" valign="top" width="220"><img src="img/look-mint.png" width="200" alt=""><br>Thin segmented arcs</td>
</tr>
</table>

#### Top arc shows

«Daylight» draws the 24-hour day: the bright part is from sunrise to sunset, the dot is now. The other choices fill up as a level. A full arc means: the daily goal of floors, a full move bar, the top of heart rate zone 5, 96 hours of recovery, a 100 % chance of rain, 100 % humidity, UV index 11.

Values: **Daylight** · Battery · Body Battery · Stress · Heart rate · Recovery · Steps · Floors · Intensity minutes · Time to move · Chance of rain · Humidity · UV index · None

#### Bottom arc shows

Progress to a daily or weekly goal, or a level. A full arc means: the daily goal of floors, a full move bar, the top of heart rate zone 5, 96 hours of recovery, a 100 % chance of rain, 100 % humidity, UV index 11.

Values: **Steps** · Floors · Intensity minutes · Time to move · Battery · Body Battery · Stress · Heart rate · Recovery · Chance of rain · Humidity · UV index · None

#### Arc style

Solid lines or twelve segments.

Values: **Solid** · Segments

#### Arc width

Thick arcs move the rows next to them slightly inwards.

Values: Thin · **Normal** · Thick

#### Rows by the arcs

«Along the arc» bends the top row and the battery row along their arcs, «Straight» keeps them level.

Values: Straight · **Along the arc**

<a name="charts"></a>
## 6. Charts

Up to three favourite charts. Press and hold a chart on the watch to switch to the next one.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/zones.png" width="200" alt=""><br>Stress as a line, coloured by zone, current value</td>
<td align="center" valign="top" width="220"><img src="img/daily.png" width="200" alt=""><br>Steps and distance per day; grey days missed the goal</td>
<td align="center" valign="top" width="220"><img src="img/forecast.png" width="200" alt=""><br>Weather forecast: temperature line, chance of rain bars</td>
<td align="center" valign="top" width="220"><img src="img/big-chart.png" width="200" alt=""><br>Heart rate as a filled line, coloured by zone</td>
</tr>
</table>

#### Chart 1 (shown first)

The first favourite. Sensor charts cover the last hours, «per day» charts the last seven days.

Values: any of the [chart metrics](#chart-metrics); default **Heart rate**

#### Chart 2

The second favourite. «None» leaves it out.

Values: any of the [chart metrics](#chart-metrics); default **Body Battery**

#### Chart 3

The third favourite. «None» leaves it out.

Values: any of the [chart metrics](#chart-metrics); default **Steps per day**

#### Chart period

How many hours a sensor chart covers. It does not affect the «per day» charts and the forecast.

Values: 2 hours · **4 hours** · 8 hours · 24 hours

#### Chart style

Bars, a line, or a line with the area under it filled.

Values: **Bars** · Line · Filled line

#### Chart colour

«By zone» colours heart rate by your zones, and stress, Body Battery and SpO2 by level; days that reached the goal stay coloured.

Values: **Metric colour** · By zone · Theme colour

#### Chart labels

Numbers beside the chart: the smallest and largest value, the current value, or none.

Values: **Min and max** · Current value · None

#### Auto-rotate charts

Steps through the favourites by itself while the watch is awake.

Values: **Off** · Every 10 s · Every 30 s · Every minute

<a name="aod"></a>
## 7. Always-on

What stays on the screen while the watch sleeps. Always On Display itself is switched on in the watch's display settings.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/aod-time.png" width="200" alt=""><br>Time and date</td>
<td align="center" valign="top" width="220"><img src="img/aod-fields.png" width="200" alt=""><br>Time, date and fields</td>
<td align="center" valign="top" width="220"><img src="img/aod-full.png" width="200" alt=""><br>Whole face, dimmed</td>
<td align="center" valign="top" width="220"><img src="img/aod-full-two-charts.png" width="200" alt=""><br>The whole face in the «Two charts» layout</td>
</tr>
</table>

#### Always-on shows

AMOLED watches only. More content costs a little more battery. Everything is dimmed and shifts every minute to protect the screen.

Values: Nothing (black screen) · Time only · Time and date · Time, date and fields · **Whole face, dimmed**

#### Always-on brightness

AMOLED watches only. «Low» is easier on the battery and on the eyes at night.

Values: Low · **Medium**

<a name="status"></a>
## 8. Status icons

Small icons to the left of the time. Each appears only while its condition holds; switch off the ones you do not need.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/status.png" width="200" alt=""><br>Phone disconnected, Do Not Disturb, alarm</td>
</tr>
</table>

#### Phone disconnected

A crossed-out phone while there is no connection to the phone.

Values: **on** · off

#### Low battery (below 20%)

A red battery when less than 20 % is left.

Values: **on** · off

#### Do Not Disturb

A round «no entry» sign while Do Not Disturb is on.

Values: **on** · off

#### Sleep mode

A moon during the watch's sleep mode or your usual sleep time.

Values: **on** · off

#### Alarm set

An alarm clock while at least one alarm is set.

Values: **on** · off

#### Time to move

Footprints when you have been sitting for too long.

Values: **off** · on

#### Charging

A lightning bolt while the watch is on the charger.

Values: **on** · off

<a name="behave"></a>
## 9. Behaviour

Press-and-hold, battery saving and the night mode.

<table>
<tr>
<td align="center" valign="top" width="220"><img src="img/night.png" width="200" alt=""><br>Night mode (red screen)</td>
<td align="center" valign="top" width="220"><img src="img/saver.png" width="200" alt=""><br>Battery saver: no seconds, a low battery icon</td>
</tr>
</table>

#### Hold a field: open its widget

Press and hold a field, the date, the weather or the battery to open the matching widget.

Values: **on** · off

#### Hold a chart: next chart

Press and hold a chart to switch to the next favourite.

Values: **on** · off

#### Battery saver

Below the chosen charge the seconds disappear and the charts stop rotating.

Values: Off · **Below 15%** · Below 30%

#### Night mode (red screen)

Turns the whole face red and overrides the theme while it is on. Choose when: after sunset, during your sleep time, or with Do Not Disturb.

Values: **Off** · Sunset to sunrise · During sleep time · With Do Not Disturb

<a name="data-fields"></a>
## Data fields

What a field can show, in menu order.

1. Heart rate
2. Body Battery
3. Stress
4. Respiration
5. SpO2
6. Recovery
7. VO2 max, running
8. VO2 max, cycling
9. Steps
10. Distance
11. Calories
12. Floors
13. Intensity minutes
14. Climbed today
15. Running this week
16. Cycling this week
17. Wind
18. Chance of rain
19. Feels like
20. Humidity
21. UV index
22. High and low today
23. Pressure
24. Sensor temperature
25. Altitude
26. Next sunrise or sunset
27. Moon phase
28. Second time zone
29. Week number
30. Alarms
31. Notifications
32. Battery
33. Empty

<a name="chart-metrics"></a>
## Chart metrics

What a favourite chart can show.

1. Heart rate
2. Body Battery
3. Stress
4. Steps per day
5. Altitude
6. Pressure
7. Sensor temperature
8. SpO2
9. Floors per day
10. Calories per day
11. Distance per day
12. Intensity minutes per day
13. Weather forecast
14. None

## What each preset sets

A preset sets the options below and leaves everything else (theme, always-on, behaviour) as it is.

- **All data**: Layout: Full; Show seconds: on; Top arc shows: Daylight; Bottom arc shows: Steps; Chart 1 (shown first): Heart rate; Chart 2: Body Battery; Chart 3: Steps per day; Field 1: row 1, left: Heart rate; Field 2: row 1, centre: Body Battery; Field 3: row 1, right: Stress; Field 4: row 2, left: Distance; Field 5: row 2, centre: Steps; Field 6: row 2, right: Calories.
- **Health**: Layout: Full; Show seconds: on; Top arc shows: Body Battery; Bottom arc shows: Intensity minutes; Chart 1 (shown first): Body Battery; Chart 2: Stress; Chart 3: Heart rate; Field 1: row 1, left: Heart rate; Field 2: row 1, centre: Body Battery; Field 3: row 1, right: Stress; Field 4: row 2, left: Recovery; Field 5: row 2, centre: Intensity minutes; Field 6: row 2, right: Calories.
- **Active day**: Layout: Two charts; Show seconds: on; Top arc shows: Daylight; Bottom arc shows: Steps; Chart 1 (shown first): Steps per day; Chart 2: Heart rate; Chart 3: Altitude; Field 1: row 1, left: Steps; Field 2: row 1, centre: Distance; Field 3: row 1, right: Calories; Field 4: row 2, left: Floors; Field 5: row 2, centre: Intensity minutes; Field 6: row 2, right: Altitude.
- **Minimal**: Layout: Minimal; Show seconds: off; Top arc shows: Battery; Bottom arc shows: None; Field 1: row 1, left: Heart rate; Field 2: row 1, centre: Steps; Field 3: row 1, right: Battery.
- **Reset all settings**: every setting back to its default.
