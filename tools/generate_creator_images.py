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
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
INDEX = ROOT / "data" / "picture_index.json"
SOUNDS_INDEX = ROOT / "data" / "animal_sounds.json"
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


def pretty_stem(path: Path) -> str:
    name = path.stem.replace("_", " ").replace("-", " ").strip()
    words = [word[:1].upper() + word[1:] for word in name.split() if word]
    return " ".join(words) if words else path.stem


def main() -> None:
    entries = json.loads(INDEX.read_text(encoding="utf-8"))
    by_path = {str(entry.get("path", "")).strip(): entry for entry in entries}
    images = []
    seen = set()

    def add(path: str, entry: dict | None) -> None:
        if not path or path in seen:
            return
        relative = path[len("res://"):] if path.startswith("res://") else path
        if not (ROOT / relative).exists():
            return
        seen.add(path)
        entry = entry or {}
        label = str(entry.get("de") or entry.get("id") or pretty_stem(Path(relative))).strip()
        category = str(entry.get("category") or Path(relative).parent.name or "sonstiges")
        images.append({
            "path": path,
            "label": label,
            "category": category,
            "en": str(entry.get("en", "") or ""),
            "id": str(entry.get("id", "") or Path(relative).stem),
        })

    # Alles, was in picture_index.json steht (inkl. Maskottchen).
    for path, entry in by_path.items():
        add(path, entry)

    # Neue PNGs in den Bildordnern automatisch mit aufnehmen, auch ohne
    # Eintrag in data/picture_index.json.
    for base in ("assets/ui/pictures", "assets/ui/animals"):
        for png in sorted((ROOT / base).rglob("*.png")):
            add("res://" + str(png.relative_to(ROOT)), None)

    images.sort(key=lambda item: (item["category"].lower(), item["label"].lower()))

    categories = sorted({item["category"] for item in images})

    sounds = []
    if SOUNDS_INDEX.exists():
        for entry in json.loads(SOUNDS_INDEX.read_text(encoding="utf-8")).get("sounds", []):
            animal_id = str(entry.get("id", "")).strip()
            if not animal_id:
                continue
            audio_path = str(entry.get("file", "")).strip()
            if not audio_path:
                audio_path = f"res://assets/audio/animals/{animal_id}.ogg"
            if not (ROOT / audio_path.removeprefix("res://")).exists():
                continue
            image_path = str(entry.get("image", "")).strip()
            if not image_path:
                image_path = f"res://assets/ui/animals/{animal_id}.png"
            sounds.append({
                "id": animal_id,
                "label": str(entry.get("de", animal_id)),
                "en": str(entry.get("en", "")),
                "category": str(entry.get("category", "animal")),
                "path": audio_path,
                "image": image_path if (ROOT / image_path.removeprefix("res://")).exists() else "",
            })
        sounds.sort(key=lambda item: item["label"].lower())
    # Bewusst ohne Zeitstempel: Der Check in tools/run_checks.sh vergleicht die
    # Datei byte-genau und würde sonst an jedem neuen Tag fehlschlagen.
    payload = {
        "categories": [
            {"id": category, "label": CATEGORY_LABELS.get(category, category.title())}
            for category in categories
        ],
        "images": images,
        "sounds": sounds,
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
        print(f"OK: creator/images.js ist aktuell ({len(images)} Bilder, {len(sounds)} Geräusche).")
        return
    OUT.write_text(content, encoding="utf-8")
    print(f"OK: {OUT} ({len(images)} Bilder, {len(categories)} Kategorien, {len(sounds)} Geräusche)")


if __name__ == "__main__":
    main()
