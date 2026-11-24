#!/usr/bin/env bash
# Installiert die Android-Gradle-Buildvorlage aus den Godot-Export-Templates.
# Nötig für den AAB-Export (Preset "Android AAB", Gradle-Build).
#
# Aufruf: tools/install_android_template.sh
# Danach: tools/build_android_release.sh

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TEMPLATE_DIR="${GODOT_TEMPLATE_DIR:-$HOME/.local/share/godot/export_templates/4.7.2.stable}"
GODOT_VERSION="${GODOT_VERSION:-$(basename "$TEMPLATE_DIR")}"
SOURCE_ZIP="$TEMPLATE_DIR/android_source.zip"
TARGET="android/build"

if [ ! -f "$SOURCE_ZIP" ]; then
  echo "Android-Buildvorlage nicht gefunden: $SOURCE_ZIP" >&2
  echo "Installiere die Godot-Export-Templates (Editor → Projekt → Export-Templates verwalten)." >&2
  exit 66
fi

if [ ! -d "$TARGET" ] || [ ! -f "$TARGET/build.gradle" ]; then
  mkdir -p "$TARGET"
  unzip -q "$SOURCE_ZIP" -d "$TARGET"
  echo "Android-Buildvorlage entpackt: $TARGET"
else
  echo "Buildvorlage ist bereits vorhanden: $TARGET"
fi

# Godot erwartet die Vorlagenversion in res://android/.build_version.
# Ohne diese Datei bricht der AAB-Export mit „keine Versionsinformation“ ab.
printf '%s\n' "$GODOT_VERSION" > android/.build_version

echo "Version markiert: android/.build_version = $GODOT_VERSION"
echo "Hinweis: android/build/ und android/.build_version sind per .gitignore ausgeschlossen."
