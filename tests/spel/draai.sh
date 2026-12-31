#!/bin/sh
# Draait een proef op de Factorio headless server.
# Gebruik: FACTORIO=/pad/naar/factorio tests/spel/draai.sh <proef> [ticks]
set -eu
proef=$1; ticks=${2:-3600}
hoofd=$(cd "$(dirname "$0")/../.." && pwd)
: "${FACTORIO:?zet FACTORIO op de map van de headless server}"
werk=$(mktemp -d); trap 'rm -rf "$werk"' EXIT
mkdir "$werk/mods"
# MODS kiest welke mods meedraaien, standaard alle drie.
for m in ${MODS:-rungworks-sortline rungworks-depot rungworks-logistiek}; do cp -r "$hoofd/mod/$m" "$werk/mods/"; done
cp -r "$hoofd/tests/spel/rws-test" "$werk/mods/"
echo "return \"$proef\"" > "$werk/mods/rws-test/keuze.lua"
rm -f "$FACTORIO/script-output/rws-test.txt"
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --create "$werk/w.zip" > "$werk/log" 2>&1 || { grep -iA8 error "$werk/log"; exit 1; }
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --benchmark "$werk/w.zip" --benchmark-ticks "$ticks" > "$werk/log" 2>&1 || { grep -iA8 error "$werk/log"; exit 1; }
uit="$FACTORIO/script-output/rws-test.txt"
if [ ! -s "$uit" ]; then echo "FOUT $proef: geen uitslag"; grep -iA8 error "$werk/log" || true; exit 1; fi
cat "$uit"
! grep -q '^FOUT' "$uit"
