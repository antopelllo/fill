#!/usr/bin/env python3
"""Prüft Tierstimmen-/Geräusche-Manifest und Dateien (keine Netzwerkzugriffe).

Aufruf: python3 tools/check_animal_sounds.py
"""
import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MANIFEST = os.path.join(ROOT, "data", "animal_sounds.json")
AUDIO_DIRS = (
    os.path.join(ROOT, "assets", "audio", "animals"),
    os.path.join(ROOT, "assets", "audio", "sounds"),
)
PICTURES = os.path.join(ROOT, "data", "picture_index.json")
CATEGORIES = {"animal", "vehicle", "profession", "nature", "everyday"}


def fail(errors):
    for error in errors:
        print("check_animal_sounds: " + error, file=sys.stderr)
    return 1


def main():
    errors = []
    try:
        data = json.load(open(MANIFEST, encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        return fail([f"Manifest nicht lesbar: {exc}"])

    pictures = {x["id"]: x for x in json.load(open(PICTURES, encoding="utf-8"))}
    animals = {x for x, p in pictures.items() if p.get("category") == "animals"}

    sounds = data.get("sounds", [])
    silent = data.get("silent", [])
    seen = set()

    for entry in sounds:
        sid = entry.get("id", "")
        if not sid or sid in seen:
            errors.append(f"ID fehlt oder doppelt: {sid!r}")
            continue
        seen.add(sid)
        category = str(entry.get("category", "animal")).strip()
        if category not in CATEGORIES:
            errors.append(f"{sid}: unbekannte Kategorie {category!r}")
        if category == "animal" and sid not in animals:
            errors.append(f"{sid}: keine Tier-ID in data/picture_index.json")
        for field in ("de", "en", "file", "image", "source", "title", "license",
                      "license_url", "source_url", "edits", "download_date"):
            if not str(entry.get(field, "")).strip():
                errors.append(f"{sid}: Feld {field} fehlt")
        if not isinstance(entry.get("duration_s"), (int, float)) or entry["duration_s"] <= 0:
            errors.append(f"{sid}: duration_s ungültig")
        rel = str(entry.get("file", "")).removeprefix("res://")
        path = os.path.join(ROOT, rel)
        if not os.path.isfile(path):
            errors.append(f"{sid}: Datei fehlt: {rel}")
        elif os.path.getsize(path) != entry.get("bytes"):
            errors.append(f"{sid}: Größe weicht ab ({os.path.getsize(path)} != {entry.get('bytes')})")
        image_rel = str(entry.get("image", "")).removeprefix("res://")
        image_path = os.path.join(ROOT, image_rel)
        if not os.path.isfile(image_path):
            errors.append(f"{sid}: Bild fehlt: {image_rel}")
        elif not image_rel.startswith("assets/ui/"):
            errors.append(f"{sid}: Bild liegt nicht unter assets/ui/: {image_rel}")
        if entry.get("license", "").startswith("CC BY") and not entry.get("author"):
            errors.append(f"{sid}: CC BY ohne Urheber")

    for entry in silent:
        sid = entry.get("id", "")
        if sid in seen:
            errors.append(f"{sid}: gleichzeitig mit Ton und ohne Ton gelistet")
        if not str(entry.get("reason", "")).strip():
            errors.append(f"{sid}: Begründung fehlt")
        if any(os.path.exists(os.path.join(folder, f"{sid}.ogg")) for folder in AUDIO_DIRS):
            errors.append(f"{sid}: als stumm dokumentiert, aber Datei vorhanden")

    on_disk = set()
    for folder in AUDIO_DIRS:
        if os.path.isdir(folder):
            on_disk.update(f[:-4] for f in os.listdir(folder) if f.endswith(".ogg"))
    for orphan in sorted(on_disk - seen):
        errors.append(f"{orphan}.ogg liegt im Audio-Ordner, steht aber nicht im Manifest")

    uses = scan_animal_uses(errors)

    if errors:
        return fail(errors)
    print(f"check_animal_sounds: OK ({len(sounds)} Geräusche, {len(silent)} stumm, "
          f"{sum(e['bytes'] for e in sounds) // 1024} KB, {uses} Aufgaben mit Geräusch)")
    return 0


def scan_animal_uses(errors):
    """Prüft alle Aufgaben in Lektionen und Content-Paketen auf gültige Sound-IDs."""
    sources = []
    for folder in ("data/lessons", "data/content_packs"):
        base = os.path.join(ROOT, folder)
        if not os.path.isdir(base):
            continue
        for name in sorted(os.listdir(base)):
            if name.endswith(".json"):
                sources.append(os.path.join(base, name))
    manifest = json.load(open(MANIFEST, encoding="utf-8"))
    valid = {str(entry.get("id")) for entry in manifest.get("sounds", [])}
    count = 0

    def walk(node, path):
        nonlocal count
        if isinstance(node, dict):
            if "animal" in node:
                sound_id = str(node.get("animal", ""))
                count += 1
                if sound_id not in valid:
                    errors.append(f"{path}: unbekanntes Geräusch '{sound_id}'")
                elif str(node.get("type", "")) != "audio":
                    if not (str(node.get("type", "")) == "puzzle" and str(node.get("puzzle_kind", "")) == "sound_picture"):
                        errors.append(f"{path}: Geräusch nur bei type audio oder Puzzle 'sound_picture' erlaubt")
            for value in node.values():
                walk(value, path)
        elif isinstance(node, list):
            for value in node:
                walk(value, path)

    for path in sources:
        try:
            walk(json.load(open(path, encoding="utf-8")), os.path.relpath(path, ROOT))
        except (OSError, json.JSONDecodeError) as exc:
            errors.append(f"{os.path.relpath(path, ROOT)}: nicht lesbar ({exc})")
    return count


if __name__ == "__main__":
    sys.exit(main())
