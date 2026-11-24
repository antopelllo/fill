#!/usr/bin/env python3
"""Erzeugt creator/images.js aus data/picture_index.json.

Aufruf:
    python3 tools/generate_creator_images.py

Nach neuen Bildern in assets/ui/ (und Einträgen in data/picture_index.json)
einmal ausführen, damit der Content Creator die neuen Vorschaubilder anbietet.
"""

from __future__ import annotations

import json
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INDEX = ROOT / "data" / "picture_index.json"
OUT = ROOT / "creator" / "images.js"

CATEGORY_LABELS = {
    "animals": "Tiere",
    "berufe": "Berufe",
    "dinge": "Dinge",
    "essen": "Essen",
    "formen": "Formen",
    "forschen": "Forschen",
    "koerper": "Körper",
    "medien": "Medien",
    "schule": "Schule",
    "wetter": "Wetter",
}


def main() -> None:
    entries = json.loads(INDEX.read_text(encoding="utf-8"))
    images = []
    seen = set()
    for entry in entries:
        path = str(entry.get("path", "")).strip()
        if not path or path in seen:
            continue
        relative = path[len("res://"):] if path.startswith("res://") else path
        if not (ROOT / relative).exists():
            continue
        seen.add(path)
        label = str(entry.get("de") or entry.get("id") or Path(relative).stem).strip()
        category = str(entry.get("category") or "sonstiges")
        images.append({
            "path": path,
            "label": label,
            "category": category,
            "en": str(entry.get("en", "") or ""),
            "id": str(entry.get("id", "") or ""),
        })
    images.sort(key=lambda item: (item["category"].lower(), item["label"].lower()))

    categories = sorted({item["category"] for item in images})
    payload = {
        "generated": date.today().isoformat(),
        "categories": [
            {"id": category, "label": CATEGORY_LABELS.get(category, category.title())}
            for category in categories
        ],
        "images": images,
    }
    content = (
        "// Automatisch erzeugt von tools/generate_creator_images.py.\n"
        "// Nach neuen Bildern erneut ausführen.\n"
        "window.FILL_IMAGES = "
        + json.dumps(payload, ensure_ascii=False, indent=2)
        + ";\n"
    )
    if "--check" in sys.argv:
        current = OUT.read_text(encoding="utf-8") if OUT.exists() else ""
        if current != content:
            print("FEHLER: creator/images.js ist nicht aktuell.", file=sys.stderr)
            print("Bitte python3 tools/generate_creator_images.py ausführen.", file=sys.stderr)
            raise SystemExit(1)
        print(f"OK: creator/images.js ist aktuell ({len(images)} Bilder).")
        return
    OUT.write_text(content, encoding="utf-8")
    print(f"OK: {OUT} ({len(images)} Bilder, {len(categories)} Kategorien)")


if __name__ == "__main__":
    main()
