#!/bin/bash
# Exporta Deadwood Gospel. Uso: Export_Presets/exporta.sh [windows] [linux] [macos] [android] [aab] [ios] [paquetes]   (sin nada: windows linux macos android paquetes)
# Necesita Godot 4.7.2 y sus plantillas. Variables: GODOT (ruta del ejecutable). Para firmar Android con tu clave:
#   GODOT_ANDROID_KEYSTORE_RELEASE_PATH, GODOT_ANDROID_KEYSTORE_RELEASE_USER, GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
set -e
cd "$(dirname "$0")/.."
G=${GODOT:-godot}; R=$PWD; B=$R/Builds; V=1.0.0
[ $# = 0 ] && set -- windows linux macos android paquetes
"$G" --headless --path Godot_Project --import > /dev/null 2>&1 || true
sale() { "$G" --headless --path Godot_Project --export-release "$1" "$2" 2>&1 | grep -E "ERROR|error:" || true; [ -e "$2" ] || { echo "no salió: $2"; exit 1; }; }
for q in "$@"; do case $q in
  windows) D="$B/Windows/Deadwood Gospel"; mkdir -p "$D"; sale Windows "$D/DeadwoodGospel.exe"; cp LICENCIAS.txt "$D/"; sed 's/$/\r/' Export_Presets/LEEME-windows.txt > "$D/LEEME.txt";;
  linux) D="$B/Linux/Deadwood Gospel"; mkdir -p "$D"; sale Linux "$D/DeadwoodGospel.x86_64"; cp LICENCIAS.txt "$D/";;
  macos) mkdir -p "$B/macOS"; sale macOS "$B/macOS/DeadwoodGospel-$V-macos.zip";;
  android) mkdir -p "$B/Android"; sale "Android APK" "$B/Android/DeadwoodGospel-$V.apk";;
  # La primera vez instala la plantilla de Gradle en Godot_Project/android (1,4 GB, fuera de git)
  aab) mkdir -p "$B/Android"; [ -d Godot_Project/android/build ] || "$G" --headless --path Godot_Project --install-android-build-template --quit > /dev/null 2>&1 || true
       sale "Android AAB" "$B/Android/DeadwoodGospel-$V.aab";;
  ios) mkdir -p "$B/iOS/DeadwoodGospel"; "$G" --headless --path Godot_Project --export-release iOS "$B/iOS/DeadwoodGospel/DeadwoodGospel.ipa" 2>&1 | grep -E "ERROR|WARNING" || true;;
  paquetes) (cd "$B/Windows" && rm -f DeadwoodGospel-$V-windows-portable.zip && zip -qr9 DeadwoodGospel-$V-windows-portable.zip "Deadwood Gospel")
       if command -v makensis > /dev/null; then makensis -V2 -DORIGEN="$B/Windows/Deadwood Gospel" -DSALIDA="$B/Windows/DeadwoodGospel-$V-windows-instalador.exe" -DICONO="$R/Godot_Project/assets/icono/windows.ico" Export_Presets/instalador.nsi; else echo "sin makensis: no hay instalador"; fi
       (cd "$B/Linux" && rm -f DeadwoodGospel-$V-linux.zip && zip -qr9 DeadwoodGospel-$V-linux.zip "Deadwood Gospel");;
  *) echo "no conozco «$q»"; exit 1;; esac; echo "hecho: $q"; done
