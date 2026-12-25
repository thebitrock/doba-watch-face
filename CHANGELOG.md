# Changelog

## 1.8.1

- The battery row keeps its full distance from the bottom arc on ordinary days too ("78% 9d" and 3 notifications). Where it runs straight it goes up by one pixel at its widest, on screens from 320 px; it stood up to 0.6 px too near.
- On watches without antialiasing (Approach S62, fēnix 5, Forerunner 645 and 935, vívoactive 3 and others) the staircase icon is no longer a pixel taller than elsewhere: in Three rows with thick arcs it came too near the end of the bottom arc on the Approach S62 and the fēnix 5S.
- Venu Sq and Venu Sq Music: the always-on face moves by up to 5 px against burn-in instead of 6, which was much for their 240 px.

## 1.8.0 (2026-12-25)

- More to show on the arcs: heart rate, recovery, chance of rain, humidity and UV index on both, and floors and time to move on the top one too. A full arc is the top of heart rate zone 5, 96 hours of recovery, 100 % for rain and humidity, UV index 11. Your arcs stay as they are until you choose another measure.
- New setting "Field size" in the group "Data fields": the numbers of the fields a step smaller in every layout, or larger in Full, Two charts, Big chart, Three rows, Three rows and a chart, and Two rows and two charts. Large fields and Minimal have the largest size already, and Three rows and two charts has no room for it. On the watches with 96 KB of memory, and on the Enduro, fēnix 6 and 6 Pro, Larger works in Three rows only. Long values still bring the rows back to a smaller size: with the default fields in Full, 8421 steps are drawn large, 12480 are not. Your face stays as it is until you change the setting.
- The hint of the data fields names every layout that shows fields 7 to 9.
- On the watches with a 240 px screen the digits of long rows no longer touch, and the last digit of a value is no longer cut at its right edge. They take a little more room for it: in Three rows, long values in the bottom row can now leave all three rows without their units. The default fields keep theirs.
- Fixed: two charts with a period of 24 hours could stop the face on a watch with 96 KB of memory (seen for the Forerunner 945 in the simulator): the "IQ!" sign stood there instead of the time.

## 1.7.0 (2026-12-13)

- Sixteen more watches, from before Connect IQ 4.2: fēnix 6, 6 Pro and 6X Pro, Enduro, Descent Mk2, vívoactive 4 and 4S, Venu, Venu Mercedes-Benz, Venu Sq Music, D2 Air, Approach S62 and the Captain Marvel, First Avenger, Darth Vader and Rey editions. They have no widgets to open from a face, so press and hold does nothing there; sunrise and sunset come from the place of the weather forecast.
- To fit them in memory, the watches with 112 to 132 KB draw with one-bit fonts, and all builds are optimised for size.
- Phone settings look and work as before; equal texts are now one string.
- 36 more watches with 96 KB of memory: fēnix 5 (all), 6S and 6S Pro, fēnix Chronos, Forerunner 245, 645, 745, 935 and 945, MARQ (Gen 1), vívoactive 3, Venu Sq, D2 Charlie and Delta, Descent Mk1 and Mk2 S. They have no settings menu on the watch: settings come from the Connect IQ app. The Forerunner 55 is left out: its screen has no greys for the arcs' tracks, and some layouts came too near them.
- Where the watch keeps no Body Battery or stress history, those fields show pressure and temperature, their charts are skipped, and where no sun times can be had the top row shows the moon.

## 1.6.0 (2026-12-13)

- New layout "Three rows and two charts": nine fields over two favourite charts side by side, under the smallest time. It is the new default: a first install starts with it. Your own settings are kept, so if your watch keeps its old layout after the update, choose this one in the settings; the former default is "Layout: Full".
- Doba runs on many more Garmin watches: AMOLED and MIP watches with Connect IQ 4.2.1, 73 device types in Connect IQ instead of three. Besides the Epix Pro (Gen 2), that is the epix (Gen 2), fēnix 7, 8 and 9 (with the fēnix 8 Pro MicroLED), fēnix E, Enduro 2, 3 and 4, MARQ (Gen 2 and 3), D2 Mach 1 and 2, Forerunner 70, 165, 170, 265, 570, 955, 965 and 970, Venu 4, vívoactive 6, Approach S70 and S72, and Descent Mk3; with bitmap fonts of its own (Roboto Condensed), Venu 2 and 3, vívoactive 5, Forerunner 255, the Instinct AMOLED watches, Approach S50, Descent G2 and D2 Air X10; and the rectangular Venu Sq 2 and Venu X1, with the round face in the middle. Instinct 3 Solar and Instinct E are left out: a watch face there gets too little memory. The list with screen sizes is in the README.
- On a watch without a sensor, its fields show -- and its chart stays empty. Before, reading floors, recovery time or the barometer on a watch that lacks them would have stopped the face.
- Not every watch has every typeface. Where the one you picked is missing, the time is drawn in Bionic, or in Roboto Condensed where Bionic is missing too, at the right size.
- Pridi and Bionic are found under the other names the newer watches use (Bionic SemiBold on the Enduro and the solar fēnix).
- MIP screens (fēnix 7, fēnix 8 Solar, fēnix 9 Pro Solar, Enduro, Forerunner 955) keep the whole face while the watch sleeps; the seconds hide then, as they would stand still for a minute. The always-on settings are for AMOLED watches and are left out of the on-watch menu on MIP.
- For developers: `tools/check.py --devices` takes classes of screens (`amoled360`, `mip260`, `bitmap416`, `rect320`…) or any device id; a crash is reported and the run goes on.

## 1.5.2 (2026-12-12)

- Fixed: "Unable to update your settings" on a second save from the Connect IQ app. The phone settings are now one list without groups: Garmin's phone apps keep only the first save of a setting inside a group after an install (their forum bug "Bug in editing settings groups"). Your settings are kept. `DOBA_SETTINGS_GROUPS=1 ./build.sh` builds with the groups, for when Garmin fixes it.

## 1.5.1 (2026-12-08)

- Which favourite chart is on screen is now kept in the app's storage instead of an app property. It was the one property without a phone setting, and the face rewrote it every time the phone saved the settings. Garmin's forum has reports of such properties being lost on a phone save, and a read or write of a lost property stops the face. It did not cure the "Unable to update your settings" error on a second save; 1.5.2 does.

## 1.5.0 (2026-12-07)

- Two new layouts. "Three rows and a chart" puts nine fields above a low chart; "Two rows and two charts" puts two favourite charts side by side under six fields. Both have a smaller time, and at most three status icons beside it.
- Four more typefaces for the time: Swiss 721, Noto Sans, Pridi and Sakkal Majalla Bold. Each is sized and placed so that its digits match the others. The data text stays in Roboto Condensed: it is the only typeface on the watch with a complete Cyrillic set (Swiss 721 and Pridi have none, Noto Sans lacks the Ukrainian і, ї, є, ґ).
- A larger time, or a tall typeface, now also shrinks when its digits would come too close to the first row of fields. How many status icons stand beside the time follows from the room between the date and that row.
- On a phone set to Ukrainian the Connect IQ app shows the settings in English, a limit of Garmin's store (their bug CIQQA-4192). The guides say so, and the Ukrainian settings guide gives both names.

## 1.4.0 (2026-12-07)

- A richer face out of the box. A first install now starts with amber hours and white minutes (the amber of the daylight arc), the rows by the arcs following their curve, the whole face dimmed in always-on, and the battery saver set to "Below 15%". Layout, fields, charts and arcs stay as they were: heart rate, Body Battery and stress above distance, steps and calories, a heart rate chart, daylight on the top arc and steps on the bottom one.
- Your own settings are kept. A watch on which nothing was ever changed switches to the new defaults; the former look is three settings away: "Theme colour: White", "Rows by the arcs: Straight", "Always-on shows: Time and date".
- The store listing has a Ukrainian description, and new pictures that show the curved rows.
- Fixed: with the watch in Russian or Ukrainian, the «д» of the battery days in the curved bottom row came 1 px closer to the arc than the layout rule allows. That row now sits slightly nearer the centre in every language.
- For developers: the layout checks build one test app per watch size that walks through all the cases, so the whole matrix takes five minutes instead of forty.

## 1.3.0 (2026-12-07)

- Friendlier settings. In the Connect IQ app every group now has a description, and a setting with a list of values shows an explanation when you open it. Settings have self-explanatory names ("Field 4: row 2, left", "Top arc shows", "Show seconds"), and the groups come in the order you would go through them, starting with "Quick start".
- An illustrated settings guide in English, Ukrainian and Russian (`docs/settings*.md`), with pictures of what each group changes and of the on-watch menu.
- New setting "Rows by the arcs": the top row and the device row can be bent along their arcs. The text follows the curve, the icons stay upright. In this style both rows use the small typeface, and the device row gives up the days of battery first when it runs out of room.

## 1.2.1 (2026-12-07)

- The night mode setting is now called "Night mode (red screen)", so that it is clear from the settings why the whole face turns red and ignores the theme while it is on.

## 1.2.0 (2026-12-07)

The first public release.

- Data fields: 33 metrics instead of 14. New: respiration, SpO2, VO2 max (running, cycling), running and cycling distance this week, pressure, sensor temperature, feels like, humidity, UV index, high and low today, next sunrise or sunset, moon phase, second time zone, alarms, climbed today, week number, empty.
- Layout "Three rows" with nine slots. Rows now move their side columns inwards before they shrink, so long values stay larger.
- Options to hide units and to colour values by their state.
- Look: twelve themes and a custom colour, four time typefaces, three time sizes, a separate colour for the minutes, leading zero, four date formats.
- Arcs: segmented style, three widths, new metrics (stress, steps, intensity minutes, Body Battery, time to move).
- Top row: sunrise and sunset, next sun event and day length, second time zone, moon phase, or nothing.
- Weather: chance of rain, feels like, high and low, or wind beside the temperature.

## 1.1.0 (2026-12-06, beta)

- Charts: 13 metrics, three favourites switched by press-and-hold, period, style (bars, line, filled line), colour by zone, labels, auto-rotate.
- Layouts "Two charts" and "Big chart".
- Always-on: five modes and two brightness levels.
- Night mode, switches for the seven status icons, battery saver, switches for press-and-hold.
- Presets and "Reset all settings".
- Settings in English, Russian and Ukrainian; units follow the watch language.

## 1.0.0 (2026-12-06, beta)

- The first version: time, date, weather, daylight arc, six data fields from 14 metrics, a history chart, battery, goal arc, five themes, three layouts, always-on, press-and-hold to open widgets.
