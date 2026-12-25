# Milestones in Doba

What the `milestone` plugin has to know about this repository. How to build, check and change the face stands in [docs/building.md](../docs/building.md); this file says what a run needs beside it.

## Before a run

- The computer has what «What you need» in `docs/building.md` lists: `cat ~/.Garmin/ConnectIQ/current-sdk.cfg` names an SDK, `ls ~/.Garmin/ConnectIQ/developer_key.der` finds the key (or `CIQ_KEY` points to it), and `toolbox run -c garmin true` works. A cloud session has none of these.
- `python3 tools/gen.py && git status --short` prints no changed file: the generated files on `main` are up to date.
- `pgrep -x simulator` finds nothing: `tools/check.py` without `--jobs` stops and starts the simulator, and would take it from whoever uses it.
- **A reference run of `main` exists before the first task starts**, made from the very commit the milestone's branch starts from, and kept outside the repository and outside `/tmp`: the three Epix sizes, and the class run with every case but `charts-*` (together about a quarter of an hour). Every task compares with it, and the run of 1.8.0 lost time because it was made only when the first task was done. The lines with `FAILED` in it are the frames that `main` itself fails: keep the output beside the pictures.

```bash
mkdir -p ~/doba-reference
tools/check.py ~/doba-reference/epix --jobs 3 | tee ~/doba-reference/epix.txt
tools/check.py ~/doba-reference/classes --jobs 5 --devices <the classes of docs/building.md> --only 'worst*,aod*,sleep,default,straight-day' | tee ~/doba-reference/classes.txt
```

### Not proven yet

- How much memory and disk three workers need is not measured. (A check with `--jobs` takes about 0.6 GB for each watch at a time, and by itself runs fewer when memory is short.)

Proven on 2026-12-25: a run has been carried out (1.8.0, [thebitrock/doba-watch-face#8](https://github.com/thebitrock/doba-watch-face/pull/8)). Several watches can be built and checked at once, from several worktrees too, with one `monkeyc` at a time: `tools/check.py` sees to that with a lock. Several `monkeyc` in parallel have failed with a false "critical error".

## Set up

Nothing to install in a worktree: the generated files are committed, and the SDK, the key and the simulator belong to the computer. `python3 tools/gen.py` after every change of `tools/options.json`.

## Check

There are no checks on GitHub, and `main` is not protected: GitHub refuses no merge. What passes is decided on this computer.

- **Always with `--jobs`**, for one watch too (`--jobs 1`): the simulators are the run's own then, and two sessions can check at the same time. They share the processors, so two long runs at once take longer.
- **One at a time on the whole computer:** `tools/check.py` without `--jobs`, `tools/sim-shot.sh`, `tools/menu-shots.sh` and `build.sh`. The first three share one simulator and one display (`:99`), and end every other run, those with `--jobs` too; `build.sh` does not know the lock of `monkeyc`. Before you start one, `pgrep -f tools/check.py; pgrep -f monkeyc` must find nothing; else wait.
- While you work: `tools/check.py <out> --jobs 1 --devices 47 --only <cases>`, with `--where` to find the point that is too close.
- Once, when you are done: `tools/check.py <out> --jobs 3 --compare <reference of main>` (three Epix sizes, about 290 frames, three to five minutes), then the class run with the command in «The layout rule and its checks» of `docs/building.md` (about 1,690 frames, ten minutes). For the comparison with `main`, run the classes with the cases of the reference and `--compare` instead, and `charts-*` by themselves: the history of the simulator is another one in every run.
- Both end with exit code 0, but for the frames that fail in the reference too: such a frame has to say `0 px differ` beside its `FAILED`. A picture that the task changes on purpose is looked at.
- Memory, fonts, charts or new code: also the start test in the same section, on the 96 and 112 KB watches. The test app can hide a watch build that stops.
- A change in `source/Config.mc`, `source/Data.mc` or `source/DobaView.mc`: also the unit tests, `monkeyc -t` and `monkeydo <prg> <device> -t`.
- More code or fonts: look at the memory that `check.py` prints for the 96 KB classes (`mid*`), and open the settings menu on a 112 KB watch (`enduro`).

## Files

- **Shared by everything, so `run:solo`:** `manifest.xml` and the `monkey*.jungle` files.
- **Where merges break:** `tools/options.json`, `source/DobaView.mc` and the list of cases in `tools/check.py`, which almost every task changes. Two tasks that add a setting run one after the other.
- **Generated, never merged by hand:** `source/Opt.mc`, `resources*/strings/`, `resources/settings/` (`python3 tools/gen.py`), `docs/settings*.md` (`python3 tools/docs.py`), `fonts/` (`python3 tools/fonts.py`). Merge the source, then make them again.

### Merges easily

- `*.md`

## Texts

- Every text of a setting is a triple in `tools/options.json`: English, Russian, Ukrainian. The three READMEs, the three settings guides and `store/description.*.txt` say the same thing.
- Short and plain, for a person who wears the watch; the names Garmin uses stay as they are (Body Battery, SpO2).
- `store/description.en.txt` and `store/description.uk.txt` together stay within 4,000 characters, the limit of the store (3,985 on 2026-12-24, so a new line there replaces an old one); the Russian one has a tab of its own.
- Pictures are looked at on the three Epix sizes and on one MIP watch.

## Worst mistakes

1. The face stops on some watch: a sensor, a module or a method read without asking `has` first, or a watch out of memory. The compiler does not warn, and that person has no watch face.
2. A person's settings change with an update: a renamed `key`, a value put into the middle of a list, a new default that changes the look of an installed copy.
3. The phone can no longer save the settings: groups, or a property without a setting (see 1.5.1 and 1.5.2 in `CHANGELOG.md`).
4. An always-on frame above 8 %, or one that stands still: the screen goes black or burns in.

## Run it here

- The face with fixed data: `tools/check.py <out> --devices <class> --only <case>` writes a picture for each case. Look at the picture, not only at the numbers.
- The face with the simulator's own data: `tools/sim-shot.sh`. The on-watch menu: `tools/menu-shots.sh`.
- Not possible here: saving settings from the phone app and wearing the watch. That is tried by the owner on the beta listing.
- A push of a branch starts nothing and costs nothing.

## Release

- One at the end of a run: the milestone's branch goes to `main` in a pull request, with the version and its date in `CHANGELOG.md`.
- **Live** means: it is merged, both check runs ended without failures on that commit, and `./build.sh` made `bin/Doba.iq` and `bin/Doba-beta.iq` from it. The issues are closed then. The store follows by the owner's hands, and its page shows the version only after that.
- **Handed to the owner:** the two `.iq` files, the text for «What's new» in English and Russian, and the changed `store/` texts.
- **Take it back:** a revert as a pull request. A version that is in the store cannot be taken back, only followed by a newer one.
- **After it is live:** the branches of the run are deleted. The tag `vX.Y.Z` and the GitHub release with the three `.prg` files come after the owner's upload.

## Only with the owner

- Uploading to the Connect IQ Store, the beta listing included, and answering reviews there.
- The tag and the GitHub release.
- A new permission, a watch added or taken away, another app id.
- A new default, or anything else that changes how an installed copy looks.

### Owner's paths

- `LICENSE`
- `fonts/LICENSE.txt`
- `manifest.xml`

## Never

- Put the developer key, or a path to a copy of it, into the repository, an issue or a log.
- Edit a generated file by hand.
- Loosen a limit in `tools/check.py` to make a case pass.
- Stop a simulator that another session or the owner uses.
