#!/bin/bash
# Pictures of the on-watch settings menu for the settings guide, in the three languages:
#   docs/img/menu-<eng|rus|ukr>-1.png   the list of groups
#   docs/img/menu-<eng|rus|ukr>-2.png   the group "Look"
#   docs/img/menu-<eng|rus|ukr>-3.png   the values of "Theme colour"
# It runs the watch build (bin/Doba-epix2pro47mm.prg, see build.sh) in the simulator on the
# hidden display that tools/check.py sets up, and presses the simulator's buttons. The click
# positions are those of the 47 mm watch with the simulator window parked at (2,40).
set -e
cd "$(dirname "$0")/.."
SDK=$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)
TMP=$(mktemp -d)
DOWN="62 662"; START="608 372"; BACK="598 690"

x() {   # runs xdotool commands on the hidden display, then grabs the watch screen into $1
    local out=$1; shift
    toolbox run -c garmin bash -c "export DISPLAY=:99; xdotool windowmove \$(xdotool search --name 'CIQ Simulator' | tail -1) 2 40; sleep 0.5; $*; sleep 1.5; xwd -root -silent -out '$TMP/shot.xwd'"
    # the screen starts at (126,324); everything outside the round screen becomes transparent
    magick "xwd:$TMP/shot.xwd" -crop 416x416+126+324 +repage -alpha set \
        \( -size 416x416 xc:none -fill white -draw 'circle 207.5,207.5 207.5,1' \) \
        -compose DstIn -composite -strip "$out"
}

for lang in eng rus ukr; do
    python3 -c "import sys; sys.path.insert(0, 'tools'); import check; check.ensure_simulator('$lang')"
    pkill -f "monkeydodeux.MonkeyDoDeu[x]" || true
    (timeout 300 "$SDK/bin/monkeydo" bin/Doba-epix2pro47mm.prg epix2pro47mm >"$TMP/run.log" 2>&1 &)
    sleep 22
    # Settings > Trigger App Settings opens the menu; DOWN moves to "Look"; START opens it and then "Theme colour"
    x docs/img/menu-$lang-1.png "xdotool mousemove 74 72 click 1; sleep 1; xdotool mousemove 135 1148 click 1; sleep 1.5; xdotool mousemove $DOWN click 1"
    x docs/img/menu-$lang-2.png "xdotool mousemove $START click 1"
    x docs/img/menu-$lang-3.png "xdotool mousemove $START click 1"
    x "$TMP/back.png" "xdotool mousemove $BACK click 1; sleep 0.7; xdotool click 1; sleep 0.7; xdotool click 1"
done
python3 -c "import sys; sys.path.insert(0, 'tools'); import check; check.ensure_simulator('eng')"
echo "saved docs/img/menu-{eng,rus,ukr}-{1,2,3}.png"
