#!/bin/sh
# Maakt een wereld met een extra product en laadt haar zonder die mod. Gebruik: draai-weg.sh [proef]
set -eu
proef=${1:-weg}
hoofd=$(cd "$(dirname "$0")/../.." && pwd)
: "${FACTORIO:?zet FACTORIO op de map van de headless server}"
werk=$(mktemp -d); trap 'rm -rf "$werk"' EXIT
mkdir "$werk/mods"
cp -r "$hoofd/mod/rungworks-sortline" "$hoofd/mod/rungworks-depot" "$hoofd/tests/spel/rws-test" "$hoofd/tests/spel/rws-weg" "$werk/mods/"
echo "return \"$proef\"" > "$werk/mods/rws-test/keuze.lua"
rm -f "$FACTORIO/script-output/rws-test.txt"
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --create "$werk/w.zip" > "$werk/log" 2>&1 || { grep -iA8 error "$werk/log"; exit 1; }
rm -r "$werk/mods/rws-weg"
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --benchmark "$werk/w.zip" --benchmark-ticks 3100 > "$werk/log" 2>&1 || { grep -iA8 error "$werk/log"; exit 1; }
uit="$FACTORIO/script-output/rws-test.txt"
if [ ! -s "$uit" ]; then echo "FOUT weg: geen uitslag"; grep -iA8 error "$werk/log" || true; exit 1; fi
cat "$uit"
! grep -q '^FOUT' "$uit"
