#!/bin/sh
# Opslaan midden in een levering en het opgeslagen spel verder laten lopen.
# Gebruik: FACTORIO=/pad/naar/factorio tests/spel/draai-laden.sh
set -eu
hoofd=$(cd "$(dirname "$0")/../.." && pwd)
: "${FACTORIO:?zet FACTORIO op de map van de headless server}"
werk=$(mktemp -d); trap 'kill $pid 2>/dev/null || true; rm -rf "$werk"' EXIT; pid=
mkdir "$werk/mods"; cp -r "$hoofd/mod/rungworks-sortline" "$hoofd/tests/spel/rws-test" "$werk/mods/"
echo 'return "laden"' > "$werk/mods/rws-test/keuze.lua"
mkdir -p "$FACTORIO/saves"
uit="$FACTORIO/script-output/rws-test.txt"; save="$FACTORIO/saves/rws-laad.zip"; rm -f "$uit" "$save"
echo '{"name":"rws","description":"proef","visibility":{"public":false,"lan":false},"auto_pause":false}' > "$werk/server.json"
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --create "$werk/w.zip" > "$werk/log" 2>&1
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --start-server "$werk/w.zip" --server-settings "$werk/server.json" > "$werk/log" 2>&1 & pid=$!
i=0; until [ -s "$save" ] || [ $i -ge 90 ]; do sleep 1; i=$((i+1)); done
sleep 3; kill $pid 2>/dev/null || true; wait $pid 2>/dev/null || true
[ -s "$save" ] || { echo "FOUT laden: niet opgeslagen"; grep -iA8 error "$werk/log"; exit 1; }
rm -f "$uit"
"$FACTORIO/bin/x64/factorio" --mod-directory "$werk/mods" --benchmark "$save" --benchmark-ticks 7000 > "$werk/log" 2>&1 || { grep -iA8 error "$werk/log"; exit 1; }
[ -s "$uit" ] || { echo "FOUT laden: geen uitslag"; exit 1; }
cat "$uit"; ! grep -q '^FOUT' "$uit"
