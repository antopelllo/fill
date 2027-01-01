#!/usr/bin/env bash
# Baut ein signiertes Android-App-Bundle (AAB) für den Play Store.
#
# Voraussetzungen:
#   - Release-Keystore (tools/create_release_keystore.sh)
#   - Android SDK + JDK (in den Godot-Editor-Einstellungen hinterlegt)
#   - Godot 4.7.2 mit Android-Export-Templates
#
# Aufruf:
#   FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore" \
#   FILL_KEYSTORE_PASSWORD="…" \
#   tools/build_android_release.sh
#
# Optionale Variablen:
#   FILL_KEYSTORE_USER   Alias im Keystore (Standard: fill)
#   FILL_ANDROID_PRESET  Export-Preset (Standard: "Android AAB")
#   FILL_ANDROID_OUT     Zieldatei (Standard: build/android/fill-release.aab)
#   GODOT_BIN            Godot-Binary (Standard: godot)
#   EXPORT_TIMEOUT       Timeout in Sekunden (Standard: 900)

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT_BIN="${GODOT_BIN:-godot}"
PRESET="${FILL_ANDROID_PRESET:-Android AAB}"
OUT="${FILL_ANDROID_OUT:-build/android/fill-release.aab}"
KEYSTORE_USER="${FILL_KEYSTORE_USER:-fill}"

if [ -z "${FILL_KEYSTORE:-}" ] || [ -z "${FILL_KEYSTORE_PASSWORD:-}" ]; then
  echo "Fehlende Umgebungsvariablen." >&2
  echo "Setze FILL_KEYSTORE und FILL_KEYSTORE_PASSWORD (siehe Kopf dieser Datei)." >&2
  exit 64
fi
if [ ! -f "$FILL_KEYSTORE" ]; then
  echo "Keystore nicht gefunden: $FILL_KEYSTORE" >&2
  exit 66
fi
if ! command -v "$GODOT_BIN" >/dev/null 2>&1 && [ ! -x "$GODOT_BIN" ]; then
  echo "Godot-Binary nicht gefunden: $GODOT_BIN" >&2
  exit 69
fi

mkdir -p "$(dirname "$OUT")"

# Godot liest die Release-Signatur aus diesen Variablen; die Zugangsdaten
# landen dadurch nicht in export_presets.cfg oder im Repository.
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$(realpath "$FILL_KEYSTORE")"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="$KEYSTORE_USER"
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$FILL_KEYSTORE_PASSWORD"

echo "Baue \"$PRESET\" → $OUT"
STATUS=0
timeout "${EXPORT_TIMEOUT:-900}" "$GODOT_BIN" --headless --path . --export-release "$PRESET" "$OUT" || STATUS=$?

if [ "$STATUS" -ne 0 ]; then
  echo "Export fehlgeschlagen (Status $STATUS)." >&2
  exit "$STATUS"
fi
if [ ! -f "$OUT" ]; then
  echo "Export meldet Erfolg, aber $OUT fehlt." >&2
  exit 70
fi

# Signatur prüfen (AAB ist ein JAR). Nur eine Warnung, falls jarsigner fehlt.
JARSIGNER="${JARSIGNER:-$(command -v jarsigner || true)}"
if [ -n "$JARSIGNER" ] && [ -x "$JARSIGNER" ]; then
  if "$JARSIGNER" -verify "$OUT" >/dev/null 2>&1; then
    echo "Signatur: gültig ($OUT)"
  else
    echo "Warnung: jarsigner findet keine gültige Signatur in $OUT." >&2
  fi
else
  echo "Hinweis: jarsigner nicht gefunden, Signatur nicht geprüft."
fi

echo "Fertig: $OUT ($(du -h "$OUT" | cut -f1))"
