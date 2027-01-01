#!/usr/bin/env bash
# Baut und prüft ein Content-Paket für ein Git-/GitHub-Release.
#
# Aufruf:
#   tools/release_content_pack.sh data/content_packs/deutsch-k2-2026-11.json
#   tools/release_content_pack.sh <spec> [ausgabeordner]
#
# Danach die Ausgabe als GitHub-Release veröffentlichen:
#   git tag content-<pack_id>@<version>
#   git push origin content-<pack_id>@<version>
#
# Der Workflow .github/workflows/content-release.yml baut das Paket aus
# data/content_packs/<pack_id>.json und hängt es an das Release.

set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SPEC="${1:-}"
OUT_DIR="${2:-build/packs}"

if [ -z "$SPEC" ] || [ ! -f "$SPEC" ]; then
  echo "Spec nicht gefunden: ${SPEC:-<leer>}" >&2
  exit 66
fi

read -r PACK_ID VERSION < <(python3 - "$SPEC" <<'PY'
import json, sys
spec = json.load(open(sys.argv[1], encoding="utf-8"))
print(spec.get("pack_id", ""), spec.get("version", ""))
PY
)

if [ -z "$PACK_ID" ] || [ -z "$VERSION" ]; then
  echo "pack_id oder version fehlt in $SPEC" >&2
  exit 65
fi

IS_PACK=$(python3 - "$SPEC" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
print("1" if data.get("format") == "fill.contentpack" else "0")
PY
)

mkdir -p "$OUT_DIR"
echo "== Inhalte prüfen =="
python3 tools/validate_lessons.py

if [ "$IS_PACK" = "1" ]; then
  OUT="$OUT_DIR/$(basename "$SPEC")"
  cp "$SPEC" "$OUT"
  echo "== Fertiges Paket übernehmen =="
else
  OUT="$OUT_DIR/${PACK_ID}-${VERSION}.fillpack.json"
  echo "== Paket bauen =="
  python3 tools/build_content_pack.py --spec "$SPEC" --out "$OUT"
fi

echo "== Paket prüfen =="
python3 tools/build_content_pack.py --check "$OUT"
if [ ! -f "$OUT.sha256" ]; then
  sha256sum "$OUT" > "$OUT.sha256"
fi

echo
echo "Fertig:"
echo "  Paket:   $OUT"
echo "  Prüfsumme: $OUT.sha256"
echo
echo "Git-Release:"
echo "  git add $SPEC"
echo "  git commit -m \"Content: $PACK_ID $VERSION\""
echo "  git tag content-$PACK_ID@$VERSION"
echo "  git push origin HEAD content-$PACK_ID@$VERSION"
echo
echo "Der Tag startet .github/workflows/content-release.yml und hängt"
echo "Paket + .sha256 an das GitHub-Release."
