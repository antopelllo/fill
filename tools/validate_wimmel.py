#!/usr/bin/env python3
"""Validiert die eingebauten Wimmelbild-Szenen und ihre Bilddateien.

Aufruf:
    python3 tools/validate_wimmel.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "data" / "wimmel" / "catalog.json"
MAX_FACT = 180


def fail(message: str) -> None:
    print(f"FEHLER: {message}", file=sys.stderr)
    raise SystemExit(1)


def resolve_res(path: str) -> Path:
    if not path.startswith("res://"):
        fail(f"Kein res://-Pfad: {path}")
    return ROOT / path.removeprefix("res://")


def check_image(path: str, expected_size: list) -> None:
    image_path = resolve_res(path)
    if not image_path.is_file():
        fail(f"Bild fehlt: {path}")
    try:
        with Image.open(image_path) as image:
            width, height = image.size
    except Exception as exc:  # noqa: BLE001
        fail(f"Bild kann nicht gelesen werden: {path}: {exc}")
    if len(expected_size) >= 2:
        if int(expected_size[0]) != width or int(expected_size[1]) != height:
            fail(
                f"Bildgröße passt nicht zu image_size: {path}: "
                f"{width}x{height} statt {expected_size}"
            )


def check_sound(sound_path: str, where: str) -> None:
    if not sound_path.startswith("res://assets/audio/"):
        fail(f"Ungültiger Tonpfad ({where}): {sound_path}")
    audio_file = resolve_res(sound_path)
    if not audio_file.is_file() or audio_file.stat().st_size <= 0:
        fail(f"Tondatei fehlt oder ist leer ({where}): {sound_path}")
    if audio_file.suffix.lower() not in {".ogg", ".wav", ".mp3"}:
        fail(f"Unerwartetes Audioformat ({where}): {sound_path}")


def check_scene(path: Path) -> int:
    try:
        task = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        fail(f"Szene ist kein gültiges JSON: {path}: {exc}")
    if task.get("type") != "wimmel":
        fail(f"Szene hat nicht type=wimmel: {path}")
    if not str(task.get("id", "")).strip():
        fail(f"Szene ohne ID: {path}")
    if not str(task.get("title", "")).strip():
        fail(f"Szene ohne Titel: {path}")
    if not str(task.get("prompt", "")).strip():
        fail(f"Szene ohne Prompt: {path}")
    image_path = str(task.get("scene_image", "")).strip()
    if not image_path:
        fail(f"Szene ohne scene_image: {path}")
    image_size = task.get("image_size", [])
    if not isinstance(image_size, list) or len(image_size) < 2:
        fail(f"Szene ohne image_size: {path}")
    check_image(image_path, image_size)
    # Optional: ausgemalte Fassung zum Einfärben beim Finden. Sie muss genau
    # auf dem Schwarz-Weiß-Bild liegen, also dieselbe Größe haben.
    color_path = str(task.get("scene_image_color", "")).strip()
    if color_path:
        check_image(color_path, image_size)
    items = task.get("items", [])
    if not isinstance(items, list) or not items:
        fail(f"Szene ohne Items: {path}")
    seen: dict[str, dict] = {}
    for index, item in enumerate(items):
        if not isinstance(item, dict):
            fail(f"Item {index + 1} ist kein Objekt: {path}")
        item_id = str(item.get("id", "")).strip()
        if not item_id:
            fail(f"Item {index + 1} ohne ID: {path}")
        if item_id in seen:
            fail(f"Doppelte Item-ID {item_id}: {path}")
        seen[item_id] = item
        if not str(item.get("label", "")).strip():
            fail(f"Item {item_id} ohne Label: {path}")
        fact = str(item.get("fact", ""))
        if len(fact) > MAX_FACT:
            fail(f"Fact von {item_id} ist zu lang ({len(fact)}): {path}")
        sound_path = str(item.get("sound", "")).strip()
        if sound_path:
            check_sound(sound_path, f"{path}: {item_id}")
        hitbox = item.get("hitbox")
        if not isinstance(hitbox, dict):
            fail(f"Item {item_id} ohne hitbox: {path}")
        if hitbox.get("shape") == "polygon":
            points = hitbox.get("points", [])
            if not isinstance(points, list) or len(points) < 3:
                fail(f"Item {item_id} hat kein gültiges Polygon: {path}")
            for point in points:
                if (
                    not isinstance(point, list)
                    or len(point) < 2
                    or float(point[0]) < 0
                    or float(point[0]) > 1
                    or float(point[1]) < 0
                    or float(point[1]) > 1
                ):
                    fail(f"Item {item_id} hat einen Punkt außerhalb 0..1: {path}")
        else:
            rect = hitbox.get("rect", [])
            if not isinstance(rect, list) or len(rect) != 4:
                fail(f"Item {item_id} hat kein Rechteck: {path}")
            try:
                x, y, width, height = (float(value) for value in rect)
            except (TypeError, ValueError):
                fail(f"Item {item_id} hat kein numerisches Rechteck: {path}")
            if x < 0 or y < 0 or width <= 0 or height <= 0:
                fail(f"Item {item_id} hat eine ungültige Größe: {path}")
            if x + width > 1.001 or y + height > 1.001:
                fail(f"Item {item_id} liegt außerhalb 0..1: {path}")
    missions = task.get("missions", [])
    if not isinstance(missions, list) or not missions:
        fail(f"Szene ohne Missionen: {path}")
    seen_missions: set[str] = set()
    for index, mission in enumerate(missions):
        if not isinstance(mission, dict):
            fail(f"Mission {index + 1} ist kein Objekt: {path}")
        mission_id = str(mission.get("id", "")).strip()
        if not mission_id or mission_id in seen_missions:
            fail(f"Mission ohne eindeutige ID: {path}")
        seen_missions.add(mission_id)
        if not str(mission.get("prompt", "")).strip():
            fail(f"Mission {mission_id} ohne Prompt: {path}")
        mode = str(mission.get("mode", "find")).strip().lower() or "find"
        if mode not in {"find", "listen"}:
            fail(f"Mission {mission_id} hat unbekannten Modus {mode}: {path}")
        targets = mission.get("targets", [])
        if not isinstance(targets, list) or not 2 <= len(targets) <= 12:
            fail(f"Mission {mission_id} braucht 2–12 Ziele: {path}")
        for target in targets:
            if str(target) not in seen:
                fail(f"Mission {mission_id} verweist auf unbekanntes Ziel {target}: {path}")
            item = seen[str(target)]
            if not str(item.get("fact", "")).strip():
                fail(f"Ziel {target} hat keinen Fakt: {path}")
            if mode == "listen":
                sound_path = str(item.get("sound", "")).strip()
                if not sound_path:
                    fail(f"Ziel {target} braucht für den Hör-Auftrag einen Ton: {path}")
                check_sound(sound_path, f"{path}: {mission_id}/{target}")
    print(f"OK: {task['id']} ({len(seen)} Objekte, {len(missions)} Missionen)")
    return len(seen)


def main() -> int:
    if not CATALOG.is_file():
        fail(f"Katalog fehlt: {CATALOG}")
    try:
        catalog = json.loads(CATALOG.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001
        fail(f"Katalog ist kein gültiges JSON: {exc}")
    if catalog.get("format") != "fill.wimmel.catalog":
        fail("Falsches Katalogformat.")
    scenes = catalog.get("scenes", [])
    if not isinstance(scenes, list) or not scenes:
        fail("Katalog enthält keine Szenen.")
    total_items = 0
    playable = 0
    coming_soon = 0
    seen_ids: set[str] = set()
    for entry in scenes:
        if not isinstance(entry, dict):
            fail("Katalogeintrag ist kein Objekt.")
        if entry.get("coming_soon"):
            # Angekündigte Szene: nur Titel und Stufe, kein Bild, keine Daten.
            scene_id = str(entry.get("id", "")).strip()
            if not scene_id or scene_id in seen_ids:
                fail(f"Coming-soon-Eintrag ohne eindeutige ID: {entry}")
            seen_ids.add(scene_id)
            if not str(entry.get("title", "")).strip():
                fail(f"Coming-soon-Eintrag {scene_id} ohne Titel.")
            if entry.get("path") or entry.get("thumbnail"):
                fail(f"Coming-soon-Eintrag {scene_id} darf kein Bild und keine Szene haben.")
            if playable == 0:
                fail("Coming-soon-Einträge gehören hinter die spielbaren Szenen.")
            coming_soon += 1
            continue
        if coming_soon:
            fail("Spielbare Szenen müssen vor den Coming-soon-Einträgen stehen.")
        playable += 1
        scene_path = entry.get("path", "")
        if not str(scene_path).startswith("res://"):
            fail(f"Katalogeintrag ohne res://-Pfad: {scene_path}")
        scene_file = resolve_res(str(scene_path))
        if not scene_file.is_file():
            fail(f"Szenendatei fehlt: {scene_path}")
        task = json.loads(scene_file.read_text(encoding="utf-8"))
        scene_id = str(task.get("id", ""))
        if scene_id in seen_ids:
            fail(f"Doppelte Szenen-ID: {scene_id}")
        seen_ids.add(scene_id)
        total_items += check_scene(scene_file)
        thumbnail = entry.get("thumbnail", "")
        if thumbnail:
            check_image(str(thumbnail), [])
    print(f"Wimmel-Validierung OK: {playable} Szene(n), {total_items} Objekte, {coming_soon} angekündigt.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
