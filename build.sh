#!/bin/bash
# Builds into bin/:
#   Doba-<device>.prg   one per Epix Pro (Gen 2) size, to copy to a watch by cable
#   Doba.iq             the package for the public Connect IQ Store listing, every watch in manifest.xml
#   Doba-beta.iq        the same for the beta listing (a separate app id, see BETA_ID)
# needs: Connect IQ SDK (monkeyc), a developer key, python3
set -e
cd "$(dirname "$0")"
SDK=$(cat ~/.Garmin/ConnectIQ/current-sdk.cfg)
KEY=${CIQ_KEY:-~/.Garmin/ConnectIQ/developer_key.der}
PUBLIC_ID=28dcf59f389245b387d08c3b51651c93
BETA_ID=492b9862f53741c0832d88004f809cea

python3 tools/gen.py          # settings, strings and source/Opt.mc from tools/options.json
# -O 3z: the smallest code, for the watches with 112 KB.
# One monkeyc at a time: several in parallel failed now and then with a false "critical error".
mkdir -p bin
for dev in epix2pro42mm epix2pro47mm epix2pro51mm; do
    "$SDK/bin/monkeyc" -f monkey.jungle -d $dev -o bin/Doba-$dev.prg -y "$KEY" -r -w -O 3z
done
"$SDK/bin/monkeyc" -e -f monkey.jungle -o bin/Doba.iq -y "$KEY" -r -w -O 3z
grep -q "$PUBLIC_ID" manifest.xml
sed "s/$PUBLIC_ID/$BETA_ID/" manifest.xml > manifest.beta.xml
"$SDK/bin/monkeyc" -e -f monkey.beta.jungle -o bin/Doba-beta.iq -y "$KEY" -r -w -O 3z
rm -rf bin/gen bin/mir bin/external-mir bin/internal-mir
ls -la bin/*.prg bin/*.iq
