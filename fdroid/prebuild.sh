#!/usr/bin/env bash
# F-Droid-Prebuild: Godot 4.7.2 + Export-Templates + Android-Debug-Keystore.
# Der F-Droid-Buildserver stellt ANDROID_HOME/JAVA_HOME bereit; bei Bedarf
# können die Pfade überschrieben werden.
set -euo pipefail

GODOT_VERSION="4.7.2"
GODOT_TAG="${GODOT_VERSION}-stable"
GODOT_DIR="${GODOT_DIR:-$HOME/godot}"
TEMPLATE_ROOT="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${GODOT_VERSION}.stable"
ANDROID_HOME="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}"
JAVA_HOME="${JAVA_HOME:-/usr/lib/jvm/default-java}"

mkdir -p "$GODOT_DIR" "$TEMPLATE_ROOT" "$HOME/.config/godot" "$HOME/.android"

# Godot-Editor
GODOT_ZIP="$GODOT_DIR/Godot_v${GODOT_TAG}_linux.x86_64.zip"
GODOT_BIN="$GODOT_DIR/Godot_v${GODOT_TAG}_linux.x86_64"
if [ ! -x "$GODOT_BIN" ]; then
  echo "Lade Godot ${GODOT_VERSION} ..."
  curl -L --fail --retry 2 -o "$GODOT_ZIP" \
    "https://github.com/godotengine/godot/releases/download/${GODOT_TAG}/Godot_v${GODOT_TAG}_linux.x86_64.zip"
  unzip -q -o "$GODOT_ZIP" -d "$GODOT_DIR"
  chmod +x "$GODOT_BIN"
fi

# Export-Templates
if [ ! -f "$TEMPLATE_ROOT/android_debug.apk" ]; then
  echo "Lade Godot-Export-Templates ${GODOT_VERSION} ..."
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf "$TMP_DIR"' EXIT
  curl -L --fail --retry 2 -o "$TMP_DIR/templates.tpz" \
    "https://github.com/godotengine/godot/releases/download/${GODOT_TAG}/Godot_v${GODOT_TAG}_export_templates.tpz"
  unzip -q -o "$TMP_DIR/templates.tpz" -d "$TMP_DIR"
  mkdir -p "$TEMPLATE_ROOT"
  cp -a "$TMP_DIR/templates/." "$TEMPLATE_ROOT/"
fi

# Android-Debug-Keystore (nur für den Build; F-Droid signiert das Ergebnis neu)
if [ ! -f "$HOME/.android/debug.keystore" ]; then
  KEYTOOL="$JAVA_HOME/bin/keytool"
  if [ ! -x "$KEYTOOL" ]; then KEYTOOL="keytool"; fi
  "$KEYTOOL" -genkeypair -v \
    -keystore "$HOME/.android/debug.keystore" \
    -storepass android -alias androiddebugkey -keypass android \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Android Debug,O=Android,C=US" >/dev/null 2>&1
fi

# Godot-Editor-Einstellungen für Android (minimal; Rest bleibt Default)
cat > "$HOME/.config/godot/editor_settings-4.7.tres" <<EOF
[gd_resource type="EditorSettings" format=3]

[resource]
export/android/java_sdk_path = "$JAVA_HOME"
export/android/android_sdk_path = "$ANDROID_HOME"
EOF

echo "Prebuild fertig: $GODOT_BIN"
echo "Android SDK: $ANDROID_HOME"
echo "Java: $JAVA_HOME"
