#!/bin/bash
# Renders the watch face in the Connect IQ simulator on a hidden display and saves a PNG of its window.
# usage: tools/sim-shot.sh <device> <out.png>     e.g. tools/sim-shot.sh epix2pro47mm /tmp/face.png
# The simulator needs Ubuntu 22.04 libraries, so it runs inside the "garmin" toolbox; stop it with: pkill -x simulator
set -e
DEV=$1; OUT=$2
cd "$(dirname "$0")/.."
SDK=$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)
TMP=$(mktemp -d)
"$SDK/bin/monkeyc" -f monkey.jungle -d "$DEV" -o "$TMP/face.prg" -y ~/.Garmin/ConnectIQ/developer_key.der -w
if ! pgrep -x simulator >/dev/null; then
    # openbox: without a window manager the simulator's menus and dialogs do not paint
    (toolbox run -c garmin bash -c "Xvfb :99 -screen 0 1500x1400x24 -nolisten tcp & sleep 1; DISPLAY=:99 openbox & env -u WAYLAND_DISPLAY DISPLAY=:99 GDK_BACKEND=x11 '$SDK/bin/simulator'" >/dev/null 2>&1 &)
    sleep 6
fi
pkill -f "monkeydodeux.MonkeyDoDeu[x]" || true
(timeout 900 "$SDK/bin/monkeydo" "$TMP/face.prg" "$DEV" >"$TMP/run.log" 2>&1 &)
sleep 22  # the simulator is slow to load a build and to switch devices
# openbox places the window wherever it likes: park it at the corner before grabbing
toolbox run -c garmin bash -c "export DISPLAY=:99; xdotool windowmove \$(xdotool search --name 'CIQ Simulator' | tail -1) 2 40; sleep 1; xwd -root -silent -out '$TMP/shot.xwd'"
magick "xwd:$TMP/shot.xwd" -crop 660x960+0+0 +repage "$OUT"
echo "saved $OUT"
