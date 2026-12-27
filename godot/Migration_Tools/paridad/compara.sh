#!/bin/bash
# Compara la web y Godot recorriendo el juego.   ./compara.sh recorre|paseo [filtro]     WEB=0: no repite la web
cd "$(dirname "$0")"; P=$1; L=${1:0:1}; F=${2:-}; T=${TMPDIR:-/tmp}/paridad; mkdir -p "$T"
[ "$WEB" = 0 ] || for i in 0 1 2 3; do node $P.js "$T/web$L$i.json" "$F" $i >"$T/web$L$i.txt" 2>&1 & done; wait
for i in 0 1 2 3; do [ -f "$T/godot$L$i.json" ] && unlink "$T/godot$L$i.json"; XDG_DATA_HOME=$T/usuario$L$i timeout ${TOPE:-100} godot --headless --path ../../Godot_Project -s tests/$P.gd -- "$T/godot$L$i.json" "$F" $i >"$T/godot$L$i.txt" 2>&1 & done 2>/dev/null; wait 2>/dev/null
cat "$T"/godot$L?.txt >"$T/godot$L.txt"; echo "errores de guion: $(grep -c 'SCRIPT ERROR' "$T/godot$L.txt")"
node -e "
const fs=require('fs'),J=r=>Object.assign({},...[0,1,2,3].map(i=>'$T/'+r+i+'.json').filter(f=>fs.existsSync(f)).map(f=>JSON.parse(fs.readFileSync(f)))),A=J('web$L'),B=J('godot$L');let ok=0,mal=0;
for(const k in A){const a=A[k],b=B[k];if(!b){if(++mal<=(${M:-14}))console.log(k,'falta en Godot');continue}let i=0;while(i<Math.max(a.length,b.length)&&a[i]===b[i])i++;if(i>=a.length&&i>=b.length){ok++;continue}mal++;const x=a[i]||'',y=b[i]||'';let c=0;while(x[c]===y[c]&&c<x.length)c++;const d=Math.max(0,c-40);if(mal<=(${M:-14}))console.log(k,i,(a.slice(0,i+1).reverse().find(t=>'·→'.includes(t[0]))||''),'\n   web  ',x.slice(d,c+110),'\n   godot',y.slice(d,c+110))}
console.log('idénticos',ok,'de',ok+mal)"
