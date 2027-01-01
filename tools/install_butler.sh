#!/usr/bin/env bash
# Installiert oder aktualisiert itch.io butler in ~/.local/bin.
#
# Aufruf:
#   tools/install_butler.sh              # neueste Version
#   tools/install_butler.sh 15.32.0      # feste Version
#
# butler benötigt libc7zip.so und 7z.so im selben Verzeichnis wie das Binary;
# deshalb werden alle drei Dateien nach ~/.local/bin kopiert.

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION="${1:-latest}"
ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) ARCH="amd64" ;;
  aarch64|arm64) ARCH="arm64" ;;
  *) echo "Nicht unterstützte Architektur: $ARCH" >&2; exit 64 ;;
esac

api="https://api.github.com/repos/itchio/butler/releases/latest"
if [ "$VERSION" = "latest" ]; then
  VERSION="$(curl -fsSL --max-time 30 "$api" | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"].lstrip("v"))')"
fi
if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version muss wie 15.32.0 aussehen (oder 'latest')." >&2
  exit 65
fi

URL="https://github.com/itchio/butler/releases/download/v${VERSION}/butler-linux-${ARCH}.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Lade butler v${VERSION} (linux-${ARCH}) ..."
curl -fsSL --max-time 180 -o "$TMP/butler.zip" "$URL"
unzip -q -o "$TMP/butler.zip" -d "$TMP"
SRC="$TMP/linux-${ARCH}"
mkdir -p "$HOME/.local/bin"
install -m 755 "$SRC/butler" "$HOME/.local/bin/butler"
for lib in libc7zip.so 7z.so; do
  if [ -f "$SRC/$lib" ]; then
    install -m 644 "$SRC/$lib" "$HOME/.local/bin/$lib"
  fi
done

"$HOME/.local/bin/butler" version
echo "butler installiert: $HOME/.local/bin/butler"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "Hinweis: $HOME/.local/bin ist nicht im PATH." >&2 ;;
esac
