#!/usr/bin/env bash
# Setzt App-Version und Android-versionCode für ein Release.
#
# Aufruf:
#   tools/bump_app_version.sh 1.2.0 12
#
# Aktualisiert project.godot und alle Android-Presets in export_presets.cfg.
# Der versionCode muss größer als der bisherige sein.

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

VERSION="${1:-}"
CODE="${2:-}"

if ! [[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version muss wie 1.2.0 aussehen." >&2
  exit 64
fi
if ! [[ "$CODE" =~ ^[0-9]+$ ]] || [ "$CODE" -lt 1 ]; then
  echo "versionCode muss eine positive Ganzzahl sein." >&2
  exit 64
fi

python3 - "$VERSION" "$CODE" <<'PY'
import re
import sys
from pathlib import Path

version, code = sys.argv[1], int(sys.argv[2])
project = Path("project.godot")
presets = Path("export_presets.cfg")

text = project.read_text(encoding="utf-8")
if not re.search(r'^config/version="[^"]*"$', text, re.M):
    raise SystemExit("config/version fehlt in project.godot")
project.write_text(
    re.sub(r'^config/version="[^"]*"$', f'config/version="{version}"', text, flags=re.M),
    encoding="utf-8",
)

text = presets.read_text(encoding="utf-8")
codes = [int(value) for value in re.findall(r'^version/code=(\d+)$', text, re.M)]
if not codes:
    raise SystemExit("Keine Android-versionCodes gefunden")
if code <= max(codes):
    raise SystemExit(f"versionCode {code} muss größer als {max(codes)} sein")

text = re.sub(r'^version/code=\d+$', f'version/code={code}', text, flags=re.M)
text = re.sub(r'^version/name="[^"]*"$', f'version/name="{version}"', text, flags=re.M)
presets.write_text(text, encoding="utf-8")
print(f"Version {version}, versionCode {code} gesetzt.")
PY

git --no-pager diff --stat -- project.godot export_presets.cfg
