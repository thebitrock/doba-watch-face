# Milestones in Doba

What the `milestone` plugin has to know about this repository. How to build, check and change the face stands in [docs/building.md](../docs/building.md); this file says what a run needs beside it.

## Before a run

- The computer has what «What you need» in `docs/building.md` lists: `cat ~/.Garmin/ConnectIQ/current-sdk.cfg` names an SDK, `ls ~/.Garmin/ConnectIQ/developer_key.der` finds the key (or `CIQ_KEY` points to it), and `toolbox run -c garmin true` works. A cloud session has none of these.
- `python3 tools/gen.py && git status --short` prints no changed file: the generated files on `main` are up to date.
- `pgrep -x simulator` finds nothing: `tools/check.py` stops and starts the simulator, and would take it from whoever uses it.
- A full run of the checks on `main` is kept outside the repository, for `--compare`.

### Not proven yet

- No run has been carried out here. How much memory and disk three workers need is not measured.
- Whether two worktrees can build at the same time. Several `monkeyc` in parallel have failed with a false "critical error".

## Set up

Nothing to install in a worktree: the generated files are committed, and the SDK, the key and the simulator belong to the computer. `python3 tools/gen.py` after every change of `tools/options.json`.

## Check

There are no checks on GitHub, and `main` is not protected: GitHub refuses no merge. What passes is decided on this computer.

- **One at a time on the whole computer:** `tools/check.py` and `build.sh`. The checks share one simulator and one display (`:99`), and a second run ends the first. Before you start, `pgrep -f tools/check.py; pgrep -f monkeyc` must find nothing; else wait.
- While you work: `tools/check.py <out> --devices 47 --only <cases>`, with `--where` to find the point that is too close.
- Once, when you are done: `tools/check.py <out> --compare <run of main>` (three Epix sizes, about 110 frames, five minutes), then the class run with the command in «The layout rule and its checks» of `docs/building.md` (about 1,000 frames, an hour). Both end with exit code 0.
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
