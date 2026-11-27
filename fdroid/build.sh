#!/usr/bin/env bash
# F-Droid-Build: unsignierte Release-APK (F-Droid signiert selbst).
set -euo pipefail
GODOT_BIN="${GODOT_BIN:-$HOME/godot/Godot_v4.7.2-stable_linux.x86_64}"
if [ ! -x "$GODOT_BIN" ]; then
  echo "Godot fehlt: $GODOT_BIN (fdroid/prebuild.sh ausführen)" >&2
  exit 1
fi
mkdir -p build/android
"$GODOT_BIN" --headless --path . --editor --quit
"$GODOT_BIN" --headless --path . --export-release "Android F-Droid" build/android/fill-unsigned.apk
echo "APK: build/android/fill-unsigned.apk"
