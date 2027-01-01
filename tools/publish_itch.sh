#!/usr/bin/env bash
# Lädt den Web-Build zu itch.io hoch (butler).
#
# Einmalige Anmeldung:
#   butler login
#   # oder BUTLER_API_KEY aus https://itch.io/user/settings/api-keys setzen
#
# Aufruf:
#   tools/publish_itch.sh                 # vorhandenen build/web hochladen
#   tools/publish_itch.sh --build         # Web-Build mit Medium-Piper-Stimmen erzeugen
#   tools/publish_itch.sh --with-apk      # zusätzlich die Release-APK hochladen
#   tools/publish_itch.sh --dry-run       # nur zeigen, was hochgeladen würde
#
# Überschreiben per Umgebung:
#   ITCH_TARGET="fill-a-gab-games/fill-lernabenteuer"
#   ITCH_CHANNEL="html5"
#   ITCH_APK_CHANNEL="android"
#   ITCH_VERSION="1.0.3"
#   BUTLER_BIN="$HOME/.local/bin/butler"

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TARGET="${ITCH_TARGET:-fill-a-gab-games/fill-lernabenteuer}"
CHANNEL="${ITCH_CHANNEL:-html5}"
APK_CHANNEL="${ITCH_APK_CHANNEL:-android}"
BUILD=0
WITH_APK=0
DRY_RUN=0
IF_CHANGED=1
NO_PIPER=0

while [ $# -gt 0 ]; do
  case "$1" in
    --build) BUILD=1 ;;
    --with-apk) WITH_APK=1 ;;
    --no-piper) NO_PIPER=1 ;;
    --dry-run) DRY_RUN=1 ;;
    --force) IF_CHANGED=0 ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "Unbekannte Option: $1" >&2; exit 64 ;;
  esac
  shift
done

BUTLER_BIN="${BUTLER_BIN:-}"
if [ -z "$BUTLER_BIN" ]; then
  if command -v butler >/dev/null 2>&1; then
    BUTLER_BIN="$(command -v butler)"
  elif [ -x "$HOME/.local/bin/butler" ]; then
    BUTLER_BIN="$HOME/.local/bin/butler"
  else
    echo "butler nicht gefunden. Installation: tools/install_butler.sh" >&2
    exit 69
  fi
fi

VERSION="${ITCH_VERSION:-}"
if [ -z "$VERSION" ]; then
  VERSION="$(python3 - <<'PY'
import re
from pathlib import Path
m = re.search(r'^config/version="([^"]+)"', Path("project.godot").read_text(encoding="utf-8"), re.M)
print(m.group(1) if m else "")
PY
)"
fi
if [ -z "$VERSION" ]; then
  echo "Version fehlt in project.godot (config/version)." >&2
  exit 65
fi

if [ "$BUILD" -eq 1 ]; then
  if [ "$NO_PIPER" -eq 1 ]; then
    FILL_NO_PIPER=1 FILL_WEB_VOICE="${FILL_WEB_VOICE:-high}" tools/build_web.sh
  else
    FILL_NO_PIPER=0 FILL_WEB_VOICE="${FILL_WEB_VOICE:-medium}" tools/build_web.sh
  fi
fi

SRC="$ROOT/build/web"
if [ ! -f "$SRC/index.html" ]; then
  echo "Web-Build fehlt: $SRC/index.html (mit --build erzeugen)." >&2
  exit 66
fi

if [ -z "${BUTLER_API_KEY:-}" ] && [ ! -s "$HOME/.config/itch/butler_creds" ]; then
  echo "butler ist nicht angemeldet." >&2
  echo "Einmalig 'butler login' ausführen oder BUTLER_API_KEY setzen:" >&2
  echo "  https://itch.io/user/settings/api-keys (Schlüssel mit Quelle 'wharf')" >&2
  exit 67
fi

ARGS=(push --assume-yes --userversion "$VERSION")
if [ "$IF_CHANGED" -eq 1 ]; then
  ARGS+=(--if-changed)
fi
if [ "$DRY_RUN" -eq 1 ]; then
  ARGS+=(--dry-run)
fi

echo "butler: $("$BUTLER_BIN" version)"
echo "Ziel:   $TARGET:$CHANNEL"
echo "Version: $VERSION"
echo "Quelle: $SRC"
"$BUTLER_BIN" "${ARGS[@]}" "$SRC" "$TARGET:$CHANNEL"

if [ "$WITH_APK" -eq 1 ]; then
  APK="$ROOT/dist/fill-$VERSION/fill-$VERSION-release.apk"
  if [ ! -f "$APK" ]; then
    echo "Release-APK fehlt: $APK (zuerst tools/package_releases.sh ausführen)." >&2
    exit 68
  fi
  echo
  echo "APK:    $APK"
  echo "Ziel:   $TARGET:$APK_CHANNEL"
  "$BUTLER_BIN" "${ARGS[@]}" "$APK" "$TARGET:$APK_CHANNEL"
fi

if [ "$DRY_RUN" -eq 0 ]; then
  echo "Fertig. Seite: https://${TARGET%%/*}.itch.io/${TARGET##*/}"
fi
