# Settings reference

[← Back to the guide](../README.md)

Every setting of Doba, in the order the Connect IQ app and the on-watch menu show them. The default value is in **bold**. This page is generated from `tools/options.json`, the same table the watch face is built from.

## Look

| Setting | Values |
|---|---|
| Theme | **White** · Cyan · Amber · Green · Red · Orange · Pink · Purple · Blue · Mint · Yellow · Silver · Custom colour |
| Custom colour (hex, e.g. FF8800) | text typed on the phone (not in the on-watch menu); default **FF8800** |
| Icons | **Coloured** · Theme colour |
| Layout | **Full** · Large fields · Minimal · Two charts · Big chart · Three rows |
| Top row | **Sunrise and sunset** · Next sun event and day length · Second time zone · Moon phase · Nothing |
| Next to the temperature | **Chance of rain** · Feels like · High and low · Wind · Nothing |

## Time and date

| Setting | Values |
|---|---|
| Seconds | **on** · off |
| Time font | **Bionic Bold** · Roboto Condensed Bold · Swiss 721 Bold · Roboto Condensed |
| Time size | Smaller · **Normal** · Larger |
| Minutes colour | **Theme colour** · White · Grey · Theme colour, dimmed |
| Leading zero in hours | **on** · off |
| Date | **Weekday, day, month** · Day.month · Weekday, day.month · Weekday, day, month, week |

## Data fields

| Setting | Values |
|---|---|
| Slot 1 | any [data field](#data-fields); default **Heart rate** |
| Slot 2 | any [data field](#data-fields); default **Body Battery** |
| Slot 3 | any [data field](#data-fields); default **Stress** |
| Slot 4 | any [data field](#data-fields); default **Distance** |
| Slot 5 | any [data field](#data-fields); default **Steps** |
| Slot 6 | any [data field](#data-fields); default **Calories** |
| Slot 7 | any [data field](#data-fields); default **Floors** |
| Slot 8 | any [data field](#data-fields); default **Intensity minutes** |
| Slot 9 | any [data field](#data-fields); default **Altitude** |
| Units | **on** · off |
| Colour values by state | **off** · on |
| Second time zone | UTC−12 … UTC+14, whole hours; default **UTC** |

## Arcs

| Setting | Values |
|---|---|
| Top arc | **Daylight** · Battery · Body Battery · Stress · Steps · Intensity minutes · None |
| Bottom arc | **Steps** · Floors · Intensity minutes · Battery · Body Battery · Stress · Time to move · None |
| Arc style | **Solid** · Segments |
| Arc width | Thin · **Normal** · Thick |

## Charts

| Setting | Values |
|---|---|
| Chart 1 | any [chart metric](#chart-metrics); default **Heart rate** |
| Chart 2 | any [chart metric](#chart-metrics); default **Body Battery** |
| Chart 3 | any [chart metric](#chart-metrics); default **Steps per day** |
| Period | 2 hours · **4 hours** · 8 hours · 24 hours |
| Style | **Bars** · Line · Filled line |
| Colour | **Metric colour** · By zone · Theme colour |
| Labels | **Min and max** · Current value · None |
| Auto-rotate | **Off** · Every 10 s · Every 30 s · Every minute |

## Always-on

| Setting | Values |
|---|---|
| Shows | Nothing (black screen) · Time only · **Time and date** · Time, date and fields · Whole face, dimmed |
| Brightness | Low · **Medium** |

## Status icons

| Setting | Values |
|---|---|
| Phone disconnected | **on** · off |
| Low battery | **on** · off |
| Do Not Disturb | **on** · off |
| Sleep mode | **on** · off |
| Alarm set | **on** · off |
| Time to move | **off** · on |
| Charging | **on** · off |

## Behaviour

| Setting | Values |
|---|---|
| Hold a field: open widget | **on** · off |
| Hold a chart: next chart | **on** · off |
| Battery saver | **Off** · Below 15% · Below 30% |
| Night mode (red screen) | **Off** · Sunset to sunrise · During sleep time · With Do Not Disturb |

## Presets

| Setting | Values |
|---|---|
| Apply preset | **—** · All data · Health · Active day · Minimal · Reset all settings |

<a name="data-fields"></a>
## Data fields

What a slot can show, in menu order.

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

## Presets

Picking a preset sets the options below and leaves everything else (theme, always-on, behaviour) as it is.

- **All data**: Layout: Full; Seconds: on; Top arc: Daylight; Bottom arc: Steps; Chart 1: Heart rate; Chart 2: Body Battery; Chart 3: Steps per day; Slot 1: Heart rate; Slot 2: Body Battery; Slot 3: Stress; Slot 4: Distance; Slot 5: Steps; Slot 6: Calories.
- **Health**: Layout: Full; Seconds: on; Top arc: Body Battery; Bottom arc: Intensity minutes; Chart 1: Body Battery; Chart 2: Stress; Chart 3: Heart rate; Slot 1: Heart rate; Slot 2: Body Battery; Slot 3: Stress; Slot 4: Recovery; Slot 5: Intensity minutes; Slot 6: Calories.
- **Active day**: Layout: Two charts; Seconds: on; Top arc: Daylight; Bottom arc: Steps; Chart 1: Steps per day; Chart 2: Heart rate; Chart 3: Altitude; Slot 1: Steps; Slot 2: Distance; Slot 3: Calories; Slot 4: Floors; Slot 5: Intensity minutes; Slot 6: Altitude.
- **Minimal**: Layout: Minimal; Seconds: off; Top arc: Battery; Bottom arc: None; Slot 1: Heart rate; Slot 2: Steps; Slot 3: Battery.
- **Reset all settings**: every setting back to its default.
