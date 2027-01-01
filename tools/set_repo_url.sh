#!/usr/bin/env bash
# Setzt die öffentlichen Repository-URLs in Metadaten und Dokumenten.
#
# Aufruf:
#   tools/set_repo_url.sh https://github.com/DEINNAME/fill [https://codeberg.org/DEINNAME/fill]
#
# Primär-URL wird für F-Droid, SourceCode, Issues und Datenschutz verwendet.
# Die optionale Zweit-URL ersetzt den Codeberg-Platzhalter (Mirror).

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

PRIMARY="${1:-}"
MIRROR="${2:-}"

if [ -z "$PRIMARY" ]; then
  echo "Aufruf: tools/set_repo_url.sh <primary-repo-url> [mirror-repo-url]" >&2
  echo "Beispiel: tools/set_repo_url.sh https://github.com/DEINNAME/fill" >&2
  exit 64
fi

python3 - "$PRIMARY" "$MIRROR" <<'PY'
import re
import sys
from pathlib import Path

primary = sys.argv[1].rstrip("/")
mirror = sys.argv[2].rstrip("/") if len(sys.argv) > 2 else ""

if primary.endswith(".git"):
    primary = primary[:-4]
if mirror.endswith(".git"):
    mirror = mirror[:-4]

m = re.match(r"https://github\.com/([^/]+)/([^/]+)$", primary)
if m:
    pages = f"https://{m.group(1)}.github.io/{m.group(2)}"
else:
    m = re.match(r"https://codeberg\.org/([^/]+)/([^/]+)$", primary)
    pages = f"https://{m.group(1)}.codeberg.page/{m.group(2)}" if m else primary

files = [
    "fdroid/org.fill.learning.yml",
    "docs/RELEASE_GUIDE.md",
    "docs/STORE_LISTING.md",
    "docs/FDROID_SUBMISSION.md",
    "PRIVACY.md",
]

for name in files:
    path = Path(name)
    if not path.exists():
        continue
    text = path.read_text(encoding="utf-8")
    text = text.replace("https://github.com/DEINNAME/fill", primary)
    if mirror:
        text = text.replace("https://codeberg.org/DEINNAME/fill", mirror)
    text = text.replace("https://DEINNAME.github.io/fill", pages)
    path.write_text(text, encoding="utf-8")
    print(f"aktualisiert: {name}")

print(f"Primär: {primary}")
print(f"Mirror: {mirror}")
print(f"Pages:  {pages}")
print("Bitte danach prüfen: grep -rn 'DEINNAME' fdroid docs PRIVACY.md || true")
PY

grep -rn "DEINNAME" fdroid docs PRIVACY.md README.md 2>/dev/null || true
