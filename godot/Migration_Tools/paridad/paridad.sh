#!/bin/bash
# Juega las partidas en la web y en Godot, repartidas en cuatro, y las compara.   ./paridad.sh [filtro]    WEB=0: no repite la web
cd "$(dirname "$0")"; F=${1:-.}; T=${TMPDIR:-/tmp}/paridad; mkdir -p "$T"
[ "$WEB" = 0 ] || for i in 0 1 2 3; do node web.js "$T/web$i.json" "$F" $i >"$T/web$i.txt" 2>&1 & done; wait
for i in 0 1 2 3; do [ -f "$T/godot$i.json" ] && unlink "$T/godot$i.json"; XDG_DATA_HOME=$T/usuario$i timeout 100 godot --headless --path ../../Godot_Project -s tests/partidas.gd -- "$T/godot$i.json" "$F" $i >"$T/godot$i.txt" 2>&1 & done 2>/dev/null; wait 2>/dev/null
cat "$T"/godot?.txt >"$T/godot.txt"; echo "errores de guion: $(grep -c 'SCRIPT ERROR' "$T/godot.txt")"; node compara.js "$T"/web?.json "$T"/godot?.json
