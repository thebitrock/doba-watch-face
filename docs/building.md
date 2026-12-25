# Building and changing Doba

[← Back to the guide](../README.md)

Doba is a Connect IQ watch face written in Monkey C, with a few Python scripts around it. This page explains how to build it, how the code is organised and how to change it without breaking the layout.

## What you need

- **Connect IQ SDK 9.x**, installed with the SDK Manager, including the devices of `manifest.xml` (for the checks at least the *epix Pro (Gen 2)* 42, 47 and 51 mm and the watches in `CLASSES` of `tools/check.py`). The scripts read the SDK location from `~/.Garmin/ConnectIQ/current-sdk.cfg`, which the SDK Manager writes.
- **A developer key** at `~/.Garmin/ConnectIQ/developer_key.der` (or set `CIQ_KEY` to its path). The SDK documentation explains how to generate one.
- **Java**, which `monkeyc` runs on.
- **Python 3** for the scripts in `tools/`. No packages beyond the standard library, except Pillow for `tools/fonts.py` (only needed to redraw the bitmap fonts).
- For the layout checks only: **ImageMagick 7** (`magick`), `Xvfb`, `openbox`, `xdotool` and `xwd`.

## Build

```bash
./build.sh
```

| Output | What it is |
|---|---|
| `bin/Doba-epix2pro42mm.prg`, `…47mm.prg`, `…51mm.prg` | One program per watch size, to copy into `GARMIN/Apps` on a watch |
| `bin/Doba.iq` | The package for the public Connect IQ Store listing, for every watch in `manifest.xml` |
| `bin/Doba-beta.iq` | The same code under the beta listing's app id |

To try a build in the simulator:

```bash
"$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)/bin/simulator" &
"$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)/bin/monkeydo" bin/Doba-epix2pro47mm.prg epix2pro47mm
```

In the simulator, **Settings → Trigger App Settings** opens the on-watch settings menu.

The project also opens in Visual Studio Code with the Monkey C extension: the generated files are committed, so it builds there without running Python first.

## How the project is organised

```
manifest.xml            app id, devices, permissions, languages
monkey.jungle           the watch build (leaves the test hooks out)
monkey.demo.jungle      the test build (fixed data, see below)
monkey.beta.jungle      the beta listing's build
build.sh                generates and builds everything

tools/options.json      THE description of every setting, in three languages
tools/gen.py            options.json -> settings, strings, source/Opt.mc
tools/check.py          renders a matrix of cases in the simulator and measures them
tools/docs.py           options.json -> docs/settings*.md; screenshots -> docs/img, store/
tools/sim-shot.sh       one screenshot of the watch build with the simulator's live data

source/DobaApp.mc       the app: creates the view, the settings menu, reacts to phone settings
source/DobaView.mc      layout and drawing of the face
source/Data.mc          everything the face shows, read from the watch in one place
source/Fields.mc        the data fields: value, unit, icon, colour, widget
source/Charts.mc        the charts: reading history, scaling, zone colours, plotting
source/Icons.mc         all icons, drawn from primitives
source/Config.mc        reads and writes the settings; presets; the custom colour
source/Settings.mc      the on-watch settings menu, built from Opt
source/Opt.mc           GENERATED: option keys, defaults, value lists, menu tree
source/Demo.mc          test hooks: no-ops in the watch build, fixed data in the test build

resources*/             GENERATED strings and settings, plus the launcher icon
docs/                   the settings guide (generated), this page, pictures
store/                  images for the store listing (generated)
```

Files marked GENERATED are written by `tools/gen.py`. Edit `tools/options.json` and run `./build.sh` (or `python3 tools/gen.py`) instead of changing them by hand.

## Settings: one table

Every setting is described once, in `tools/options.json`:

```json
{"key": "chartStyle", "title": ["Style", "Стиль", "Стиль"], "default": 0, "values": [
  ["Bars", "Столбцы", "Стовпці"],
  ["Line", "Линия", "Лінія"],
  ["Filled line", "Линия с заливкой", "Лінія із заливкою"]
]}
```

Texts are `[English, Russian, Ukrainian]`. Every option also has a `hint` and every group an `about`: the phone app shows a hint as the prompt of a setting (its settings are one list without groups, see `SETTINGS_GROUPS` in `tools/gen.py`), and the settings guide prints both. From this table `tools/gen.py` writes the app properties, the phone settings (`settings.xml`), the strings of the three languages and `source/Opt.mc`, which the on-watch menu and `Config` are built on. The phone and the watch therefore always show the same options.

Rules that keep installed copies working:

- **Never rename a `key`.** Stored settings are matched by key.
- **Only append to a list of values.** A stored value is the index of the chosen entry. To show values in another order, give the option an `"order"`.
- A boolean is `"type": "bool"`; a text typed on the phone is `"type": "text"` (it gets no entry in the on-watch menu).
- `"hidden"` entries are values the face stores for itself. They get no property and no setting: `Config` keeps them in `Application.Storage`, so that the phone settings never carry them (a unit test in `source/Config.mc` checks it: build with `monkeyc -t`, run with `monkeydo <prg> <device> -t`).

In code, read a setting with `Config.get(Opt.CHART_STYLE)`: the constant is the key in upper snake case.

### Adding an option

1. Add it to a group in `tools/options.json`.
2. Run `python3 tools/gen.py`.
3. Read it in `DobaView.loadConfig()` and use it.
4. Add a case to `tools/check.py` that turns it on, and run the checks.
5. Give it a `hint` (shown in the phone app and in the settings guide) and run `python3 tools/docs.py` to update the guide.

### Adding a data field

1. Append its name to `lists.fields` in `tools/options.json`, and its position to `orders.fields`.
2. Append it to the `enum` in `source/Fields.mc`, and add its entry to `value()`, `icon()`, `color()` and `complication()`.
3. If it needs a new source, read it in `source/Data.mc` (`readFast()` runs every frame, `readSlow()` once a minute) and give it fixed values in `Demo.apply()`. Not every watch has every sensor: if the source is missing from the `<device>.api.debug.xml` of any watch in the manifest, ask first (`act has :floorsClimbed`), or the face stops on that watch. The compiler does not warn about it.
4. A new icon goes into `source/Icons.mc`; icons are drawn from primitives inside a box of half-size `r`.

### Adding a chart metric

Append it to `lists.charts` and to the `enum` in `source/Charts.mc`, then extend `icon()`, `color()`, the loader (`loadSensor`, `loadDaily` or a new one) and `Demo.chart()`.

## The layout rule and its checks

The rule of the face is that nothing touches the arcs, the edge of the screen or a neighbour, at any size, with any values. In the code this rests on three things:

- `safeHalf(y, halfHeight)` in `DobaView.mc` gives the half-width a row may use at a given height on the round screen.
- A row that does not fit goes down a size tier (`rowFit`, `rowTier`), moves its side columns inwards, and at last drops its units.
- Rows give up their least important part first: the chance of rain, the days of battery, the week number.

`tools/check.py` verifies the result instead of trusting the arithmetic. It builds the test variant of the face (`monkey.demo.jungle`), in which `source/Demo.mc` replaces the watch's data with fixed values. One test app per watch size (several on those with 96 or 112 KB) holds the cases and walks through them by itself in the simulator, on a hidden display; the script grabs each frame and measures the pictures in parallel. The whole matrix on the three Epix sizes, about 290 frames, takes three to five minutes:

```bash
tools/check.py /tmp/doba-check --jobs 3             # everything, three sizes
tools/check.py /tmp/doba-classes --jobs 5 --devices amoled360,amoled390,amoled416,amoled454,amoled454nobionic,amoled466,mip240,mip260,mip260nobionic,mip280,mip280nobionic,bitmap218,bitmap260,bitmap360,bitmap390,bitmap416,bitmap454,rect320,rect448,old218,old240,old260,old390,oldnobb,lite260,lite280,lite280tight,litenoweather,mid240,mid240nw,mid218,midlcd,midnoburn --only 'worst*,aod*,sleep,charts-*,default,straight-day'
tools/check.py /tmp/doba-check --devices 47 --only worst,worst-large --where
tools/check.py /tmp/doba-new --jobs 3 --compare /tmp/doba-check   # count differing pixels against an earlier run
```

`--jobs N` checks up to N watches at a time. Each has a simulator, a display and settings of its own, in Linux namespaces that nobody else sees, so such a run neither disturbs another one nor a simulator that is open. One `monkeyc` runs at a time on the whole computer, and one more watch starts only while the processors have room: a picture that comes late is taken again and costs more than the job saves. The pictures are the same as those of a run without `--jobs`, which takes the watches one after another in the one simulator that everybody shares, and may stop it under somebody else. The lines of a watch are printed when it is done, and the last line names the watches that failed. `--jobs` needs namespaces that a normal user may create (`unshare -rn true`).

For each case it prints the memory in use, the smallest distance from any content to an arc and to the screen edge, and, for always-on frames, the mean luminance:

```
worst-47           mem  75.5k  arc 19px edge 23px
worst-aod-full-47  mem  75.5k  luma 6.8%
```

The memory is that of the test app, about 3 kB above the watch build. A run fails when content comes closer than 18 px to an arc or 12 px to the edge (on the 416 px screen; the same share on the others), when an always-on frame is brighter than 8 %, or, with `--compare`, when any pixel differs; the line of such a frame says `FAILED` with the exact numbers. The `worst-*` cases use the longest plausible value everywhere: a new layout or field is not done until those pass on all three sizes.

Watches without Roboto Condensed as a scalable font (`bitmap218` to `bitmap454`) draw with the fonts in `fonts/<screen width>/`, which `tools/fonts.py` renders in the sizes `DobaView` asks for; the jungle files add them to those watches' resources and leave out the stubs (`source/Fonts.mc`). Rectangular screens (`rect320`, `rect448`) show the round face in the middle.

Watches from before Connect IQ 4.2 (`old*`, `lite*`) have their own limits, and breaking one stops the build or the face there: at most 254 strings in `Rez.Strings` (`gen.py` checks it and marks phone-only strings `scope="settings"`), at most 9 parameters in a method, and no graphics pool, so fonts take the face's memory. The 112 to 132 KB ones use the one-bit fonts in `fonts/<width>-lite/`; test memory with release builds (`check.py` uses them), and open the on-watch settings menu on a 112 KB watch after adding code. No `Complications` there, and the Approach S62 has no `Weather` module either: ask `has` before using a module or a method. The 96 KB watches (`mid*`) are built without the on-watch settings menu: everything it needs is marked `(:menu)`, and their jungle lines leave that out. The press-and-hold handler and the rows bent along the arcs are marked so too: they have nothing to open and no scalable font to bend, and no memory to spare. `check.py` gives them, and the 112 KB watches, their cases in several small test apps, because the table of the cases takes memory as well. The watch hands over a period of history in one piece: a day of Body Battery or stress needs 9 KB for a moment and keeps 4, so `onUpdate()` lets go of the fonts while it reads a day where memory is short. The `charts-day-*` cases cover that; after adding code or fonts, also run the start test below. There `layout()` keeps the fields at their normal size beside charts, to save the memory of a third font.

The other watches are checked one per class: a watch for each screen size and display type, and for each set of typefaces (`CLASSES` in `tools/check.py`: `mip260nobionic` is a 260 px MIP watch without the Bionic typeface). The other watches of a class draw the same pictures. On those watches the cases marked `ALL` run; always-on cases are left out on MIP, which has no always-on frame, and `sleep` (low power: the whole face without seconds) runs on MIP only. The Venu Sq runs it too, but asks for burn-in protection: what it shows there is the always-on frame, dimmed, nudged and without arcs. The `charts-*` cases let the charts read the simulator's own history, so that their loaders run on watches that lack a sensor. The class run above, about 1,690 frames, takes about ten minutes with `--jobs 5` on a computer with 16 threads and 30 GB, and more than three times as long without `--jobs`. With `--compare`, leave out `charts-*`: the history of the simulator is another one in every run. `--devices` also takes any device id of the manifest. When the app crashes, the batch is tried once more on a fresh simulator; a crash that comes back is reported with the line it happened at, and its log is saved beside the pictures.

The test app has other memory to spare than the watch build, so it can hide a face that stops, or stop where the face runs. The start test runs the watch build itself, twice on each watch, with the settings you name (keys and values of `tools/options.json`) and the simulator's own history, and says `runs`, `STOPPED` with the error, or `NOT STARTED` when the simulator did not answer. Two charts of 24 hours on a 96 KB watch and on the Enduro (112 KB) are the hardest case, and 1.7.0 stopped on the Forerunner 945 with them. This takes two to three minutes:

```bash
tools/check.py /tmp/doba-start --jobs 5 --devices mid240,mid240nw,mid218,midlcd,midnoburn,lite280tight --start layout=3,chart=0,chart2=1,chartSpan=3
```

Because the test data are fixed, two runs of the same code give identical pictures. That makes refactoring safe: compare against a run from before the change and expect `0 px differ`.

The simulator needs a display. On a Linux desktop without one, or when the SDK's libraries do not match the system (it wants `libwebkit2gtk-4.0`), run it in a container; the scripts expect a toolbox named `garmin` and start `Xvfb` and `openbox` there themselves. Without the `toolbox` command, `tools/check.py` starts them directly.

## Always-on

MIP watches have no always-on frame: their screen keeps the whole face while the watch sleeps and is redrawn once a minute, so the face leaves the seconds out then (`mLowPower`) and the on-watch menu leaves out the always-on settings (`requiresBurnInProtection`). AMOLED watches blank an always-on frame whose luminance is above about 10 %, and still pixels burn in. `drawAlwaysOn()` therefore draws with a dimmed palette (`palette()`, `shade()`), leaves the arcs out and shifts everything by a few pixels each minute. The brightness factors in `loadConfig()` (`mAodGain`) are chosen so that the fullest frame stays under 8 % in the checks; if you add content to the always-on frame, run the `worst-aod-*` cases.

## Documentation and store images

```bash
tools/check.py /tmp/doba-doc --devices 47 --only 'doc-*'   # screenshots with sample data
tools/check.py /tmp/doba-doc --devices fr255s --only doc-big-chart     # the other watches of the banner
tools/check.py /tmp/doba-doc --devices venux1 --only doc-pair-rows     # (HERO in tools/docs.py)
tools/check.py /tmp/doba-doc --devices fenix847mm --only doc-rows-chart
tools/check.py /tmp/doba-doc --devices fenix7 --only doc-night
tools/docs.py /tmp/doba-doc                                # docs/settings*.md, docs/img, store/
```

`tools/docs.py` without an argument only rewrites the settings guide. `tools/menu-shots.sh` retakes the pictures of the on-watch menu in the three languages.

## Releasing

1. Update `CHANGELOG.md`.
2. Run the full check matrix, the class run and the start test (see above); all must end without failures.
3. `./build.sh`.
4. Upload `bin/Doba-beta.iq` to the beta listing to try it on a watch, then `bin/Doba.iq` to the public listing.
5. Tag the commit and attach the three `.prg` files to the GitHub release (only the Epix Pro ones: other watches install from the store).

The texts of the store listing are in `store/`: `description.en.txt` for the default (English) tab and `description.ru.txt` for the Russian one. The store offers no Ukrainian tab, so `description.uk.txt` goes into the default tab right after the English text; together they stay within the limit of 4000 characters.

### Changing a default

A default in `tools/options.json` is what a first install shows. Installed copies keep the values they have stored, so a new default reaches only watches on which nothing was changed. The check cases in `tools/check.py` are written as differences from the defaults: after changing one, make sure the former value is still covered by a case (the `straight*` cases do that for the rows by the arcs), and take the documentation pictures again.
