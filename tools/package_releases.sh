#!/usr/bin/env bash
# Baut und paketiert alle Release-Artefakte:
#   - unsignierte F-Droid-APK
#   - signierte Release-APK (nur mit FILL_KEYSTORE)
#   - signiertes Play-AAB (nur mit FILL_KEYSTORE)
#   - itch.io-Web-ZIP
#
# Aufruf:
#   export GODOT_BIN="$HOME/Schreibtisch/Godot_v4.7.2-stable_linux.x86_64"
#   export FILL_KEYSTORE="$HOME/.config/fill/fill-release.keystore"
#   export FILL_KEYSTORE_PASSWORD="…"
#   tools/package_releases.sh [--with-piper] [--skip-build] [--skip-android] [--skip-web]
#
# --with-piper baut den itch.io-Web-Build mit den beiden Medium-Stimmen
# (de_DE-thorsten-medium, en_GB-cori-medium).
#
# Ergebnis: dist/fill-<version>/

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

GODOT_BIN="${GODOT_BIN:-godot}"
WITH_PIPER=0
SKIP_BUILD=0
SKIP_ANDROID=0
SKIP_WEB=0

for arg in "$@"; do
  case "$arg" in
    --with-piper) WITH_PIPER=1 ;;
    --skip-build) SKIP_BUILD=1 ;;
    --skip-android) SKIP_ANDROID=1 ;;
    --skip-web) SKIP_WEB=1 ;;
    -h|--help)
      sed -n '2,20p' "$0"
      exit 0
      ;;
    *)
      echo "Unbekannte Option: $arg" >&2
      exit 64
      ;;
  esac
done

VERSION="$(python3 - <<'PY'
import re
from pathlib import Path
m = re.search(r'^config/version="([^"]+)"', Path("project.godot").read_text(encoding="utf-8"), re.M)
print(m.group(1) if m else "")
PY
)"
if [ -z "$VERSION" ]; then
  echo "Version fehlt in project.godot (config/version)." >&2
  exit 65
fi

DIST="$ROOT/dist/fill-$VERSION"
mkdir -p "$DIST" build/android

need_godot() {
  if ! command -v "$GODOT_BIN" >/dev/null 2>&1 && [ ! -x "$GODOT_BIN" ]; then
    echo "Godot-Binary nicht gefunden: $GODOT_BIN (GODOT_BIN setzen)" >&2
    exit 69
  fi
}

if [ "$SKIP_BUILD" -eq 0 ]; then
  need_godot

  if [ "$SKIP_ANDROID" -eq 0 ]; then
    echo "[1/4] Unsignierte F-Droid-APK"
    "$GODOT_BIN" --headless --path . --export-release "Android F-Droid" \
      build/android/fill-unsigned.apk

    if [ -n "${FILL_KEYSTORE:-}" ] && [ -n "${FILL_KEYSTORE_PASSWORD:-}" ]; then
      echo "[2/4] Signierte Release-APK"
      FILL_ANDROID_PRESET="Android APK" FILL_ANDROID_OUT="build/android/fill-release.apk" \
        tools/build_android_release.sh
      echo "[3/4] Signiertes Play-AAB"
      FILL_ANDROID_PRESET="Android AAB" FILL_ANDROID_OUT="build/android/fill-release.aab" \
        tools/build_android_release.sh
    else
      echo "[2/4] Signierte APK/AAB übersprungen (FILL_KEYSTORE/FILL_KEYSTORE_PASSWORD fehlen)."
      echo "[3/4] übersprungen."
    fi
  else
    echo "[1-3/4] Android übersprungen."
  fi

  if [ "$SKIP_WEB" -eq 0 ]; then
    echo "[4/4] Web-Build für itch.io"
    if [ "$WITH_PIPER" -eq 1 ]; then
      FILL_NO_PIPER=0 FILL_WEB_VOICE="${FILL_WEB_VOICE:-medium}" tools/build_web.sh
    else
      FILL_NO_PIPER=1 tools/build_web.sh
    fi
  else
    echo "[4/4] Web übersprungen."
  fi
else
  echo "Builds übersprungen (--skip-build), paketiere vorhandene Artefakte."
fi

copy_if_exists() {
  local src="$1" dst="$2"
  if [ -f "$src" ]; then
    cp -f "$src" "$dst"
    echo "  + $(basename "$dst") ($(du -h "$dst" | cut -f1))"
  else
    echo "  - fehlt: $src"
  fi
}

echo "Paketiere nach $DIST"
copy_if_exists build/android/fill-unsigned.apk "$DIST/fill-$VERSION-fdroid-unsigned.apk"
copy_if_exists build/android/fill-release.apk "$DIST/fill-$VERSION-release.apk"
copy_if_exists build/android/fill-release.aab "$DIST/fill-$VERSION-play.aab"

if [ -f build/web/index.html ]; then
  python3 - "$ROOT/build/web" "$DIST/fill-$VERSION-itch-web.zip" <<'PY'
import os
import sys
import zipfile

src, dst = sys.argv[1], sys.argv[2]
if os.path.exists(dst):
    os.remove(dst)
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as zf:
    for base, dirs, files in os.walk(src):
        dirs.sort()
        for name in sorted(files):
            path = os.path.join(base, name)
            if name in {".DS_Store"} or name.endswith(".map"):
                continue
            zf.write(path, os.path.relpath(path, src))
print(f"  + {os.path.basename(dst)} ({os.path.getsize(dst) // (1024*1024)} MB)")
PY
else
  echo "  - Web-Build fehlt: build/web/index.html"
fi

echo "Prüfsummen"
( cd "$DIST" && sha256sum ./*.apk ./*.aab ./*.zip > "SHA256SUMS-$VERSION.txt" 2>/dev/null || true )
if [ -f "$DIST/SHA256SUMS-$VERSION.txt" ]; then
  sed 's/^/  /' "$DIST/SHA256SUMS-$VERSION.txt"
fi

echo
echo "Fertig. Upload-Dateien:"
ls -lh "$DIST"
echo
echo "Weiter: docs/RELEASE_GUIDE.md (GitHub/Codeberg, F-Droid, Play, itch.io)"
