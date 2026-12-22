#!/usr/bin/env python3
"""Schneidet die Spielfeld-Grafiken von FillCode aus den Recraft-Quellen.

Quellen (assets/ui/code/board/source/, nicht im Build):
  - objects_sheet_cut.webp  Recraft-Bogen (4 × 2 Objekte) mit freigestelltem Hintergrund
  - meadow_recraft.webp     Recraft-Wiese (1024²)
  - winter_sheet_cut.webp   Winter-Bogen (3 × 3 Objekte), freigestellt
  - winter_meadow_recraft.webp  Winter-Wiese (1024²)

Ergebnisse (assets/ui/code/board/):
  - obj_bush / obj_rock / obj_pond / obj_ice / obj_jump / obj_glass / obj_lemon / obj_sign .webp
  - board_meadow.webp       grüner getönte Wiese mit runden Ecken
  - winter_bush / winter_rock / winter_key / winter_door_closed / winter_door_open /
    winter_bridge / winter_switch_up / winter_switch_down / winter_fox .webp
  - winter_meadow.webp      Winter-Wiese mit runden Ecken

Aufruf:
    python3 tools/generate_code_board_assets.py
    python3 tools/generate_code_board_assets.py --world winter   # nur die Winter-Welt
    python3 tools/generate_code_board_assets.py --check
"""
from __future__ import annotations

import argparse
import hashlib
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = Path(__file__).resolve().parents[1]
BOARD_DIR = ROOT / "assets" / "ui" / "code" / "board"
SOURCE_DIR = BOARD_DIR / "source"
SHEET = SOURCE_DIR / "objects_sheet_cut.webp"
MEADOW = SOURCE_DIR / "meadow_recraft.webp"
WINTER_SHEET = SOURCE_DIR / "winter_sheet_cut.webp"
WINTER_MEADOW = SOURCE_DIR / "winter_meadow_recraft.webp"
WINTER_ORDER = ["bush", "rock", "key", "door_closed", "door_open", "bridge", "switch_up", "switch_down", "fox"]

OBJECT_ORDER = ["bush", "rock", "pond", "ice", "jump", "glass", "lemon", "sign"]
COLUMNS = 4
ROWS = 2
OBJECT_MAX = 420
MEADOW_SIZE = 1024
MEADOW_RADIUS = 64
PAD = 6


def _trim(image: Image.Image) -> Image.Image:
    alpha = image.getchannel("A").point(lambda value: 255 if value > 12 else 0)
    box = alpha.getbbox()
    if box is None:
        raise SystemExit("Leeres Objekt im Bogen gefunden.")
    cropped = image.crop(box)
    padded = Image.new("RGBA", (cropped.width + PAD * 2, cropped.height + PAD * 2), (0, 0, 0, 0))
    padded.paste(cropped, (PAD, PAD))
    return padded


def _runs(projection: list[int], min_gap: int = 6) -> list[tuple[int, int]]:
    """Fasst aufeinanderfolgende nicht-leere Zeilen/Spalten zusammen (Lücken < min_gap überbrückt)."""
    runs: list[list[int]] = []
    for index, value in enumerate(projection):
        if not value:
            continue
        if runs and index - runs[-1][1] <= min_gap:
            runs[-1][1] = index
        else:
            runs.append([index, index])
    return [(start, end + 1) for start, end in runs]


def build_objects(sheet_path: Path = SHEET, order: list[str] = OBJECT_ORDER, columns_wanted: int = COLUMNS, rows_wanted: int = ROWS) -> dict[str, Image.Image]:
    sheet = Image.open(sheet_path).convert("RGBA")
    mask = sheet.getchannel("A").point(lambda value: 255 if value > 12 else 0)
    _x_projection, y_projection = mask.getprojection()
    bands = _runs(list(y_projection), min_gap=4)
    if len(bands) != rows_wanted:
        raise SystemExit(f"Erwartet {rows_wanted} Zeilen im Bogen, gefunden {len(bands)}.")
    result: dict[str, Image.Image] = {}
    index = 0
    for top, bottom in bands:
        band_mask = mask.crop((0, top, sheet.width, bottom))
        x_projection, _y = band_mask.getprojection()
        columns = _runs(list(x_projection), min_gap=4)
        if len(columns) != columns_wanted:
            raise SystemExit(f"Erwartet {columns_wanted} Objekte pro Zeile, gefunden {len(columns)}.")
        for left, right in columns:
            cell = sheet.crop((left, top, right, bottom))
            trimmed = _trim(cell)
            scale = OBJECT_MAX / max(trimmed.size)
            if scale < 1.0:
                trimmed = trimmed.resize(
                    (max(1, round(trimmed.width * scale)), max(1, round(trimmed.height * scale))),
                    Image.LANCZOS,
                )
            result[order[index]] = trimmed
            index += 1
    return result


def build_grid_objects(sheet_path: Path, order: list[str], columns: int, rows: int) -> dict[str, Image.Image]:
    """Schneidet einen Bogen mit Rasteranordnung per Zusammenhangskomponenten.

    Die Zeilen dürfen sich in der Höhe überlappen (Figur neben hohem Objekt); jedes
    Objekt wird dem Rasterfeld zugeordnet, in dem sein Mittelpunkt liegt.
    """
    sheet = Image.open(sheet_path).convert("RGBA")
    scale = 4
    small = sheet.getchannel("A").point(lambda value: 255 if value > 12 else 0).resize((sheet.width // scale, sheet.height // scale), Image.BOX)
    small = small.point(lambda value: 255 if value > 40 else 0).filter(ImageFilter.MaxFilter(7))
    width, height = small.size
    pixels = small.load()
    seen = [[False] * width for _ in range(height)]
    components: list[list[int]] = []
    for start_y in range(height):
        for start_x in range(width):
            if pixels[start_x, start_y] == 0 or seen[start_y][start_x]:
                continue
            stack = [(start_x, start_y)]
            seen[start_y][start_x] = True
            left, top, right, bottom = start_x, start_y, start_x, start_y
            count = 0
            while stack:
                x, y = stack.pop()
                count += 1
                left, right, top, bottom = min(left, x), max(right, x), min(top, y), max(bottom, y)
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if 0 <= nx < width and 0 <= ny < height and not seen[ny][nx] and pixels[nx, ny]:
                        seen[ny][nx] = True
                        stack.append((nx, ny))
            if count > 20:
                components.append([left, top, right, bottom])
    cells: dict[tuple[int, int], list[int]] = {}
    for left, top, right, bottom in components:
        column = min(columns - 1, int((left + right) / 2 / width * columns))
        row = min(rows - 1, int((top + bottom) / 2 / height * rows))
        box = cells.get((row, column))
        cells[(row, column)] = [left, top, right, bottom] if box is None else [min(box[0], left), min(box[1], top), max(box[2], right), max(box[3], bottom)]
    if len(cells) != rows * columns:
        raise SystemExit(f"Erwartet {rows * columns} Objekte im Bogen, gefunden {len(cells)}.")
    result: dict[str, Image.Image] = {}
    for row in range(rows):
        for column in range(columns):
            left, top, right, bottom = cells[(row, column)]
            crop = sheet.crop((max(0, (left - 2) * scale), max(0, (top - 2) * scale), min(sheet.width, (right + 3) * scale), min(sheet.height, (bottom + 3) * scale)))
            trimmed = _trim(crop)
            factor = OBJECT_MAX / max(trimmed.size)
            if factor < 1.0:
                trimmed = trimmed.resize((max(1, round(trimmed.width * factor)), max(1, round(trimmed.height * factor))), Image.LANCZOS)
            result[order[row * columns + column]] = trimmed
    return result


def build_meadow() -> Image.Image:
    image = Image.open(MEADOW).convert("RGB").resize((MEADOW_SIZE, MEADOW_SIZE), Image.LANCZOS)
    # Warmes Gelb der Quelle Richtung Wiesengrün schieben, Farben bleiben weich.
    hsv = image.convert("HSV")
    hue, sat, val = hsv.split()
    hue = hue.point(lambda value: min(255, value + 13) if 18 <= value <= 60 else value)
    sat = sat.point(lambda value: min(255, int(value * 0.80)))
    graded = Image.merge("HSV", (hue, sat, val)).convert("RGB")
    tint = Image.new("RGB", graded.size, (205, 230, 170))
    graded = Image.blend(graded, ImageChops.multiply(graded, tint), 0.35)
    rgba = graded.convert("RGBA")
    mask = Image.new("L", rgba.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, rgba.width - 1, rgba.height - 1), radius=MEADOW_RADIUS, fill=255)
    mask = mask.filter(ImageFilter.GaussianBlur(0.8))
    rgba.putalpha(mask)
    return rgba


def _cool(image: Image.Image, strength: float) -> Image.Image:
    """Macht ein Objekt kühler (weniger Gelb, leicht bläulich), z. B. für den Eisfuchs."""
    alpha = image.getchannel("A")
    rgb = image.convert("RGB")
    hsv = rgb.convert("HSV")
    hue, sat, val = hsv.split()
    sat = sat.point(lambda value: int(value * (1.0 - 0.55 * strength)))
    cooled = Image.merge("HSV", (hue, sat, val)).convert("RGB")
    cooled = Image.blend(cooled, ImageChops.multiply(cooled, Image.new("RGB", cooled.size, (215, 232, 255))), 0.55 * strength)
    result = cooled.convert("RGBA")
    result.putalpha(alpha)
    return result


def build_winter_meadow() -> Image.Image:
    image = Image.open(WINTER_MEADOW).convert("RGB").resize((MEADOW_SIZE, MEADOW_SIZE), Image.LANCZOS)
    # Etwas Blaugrau, damit die weißen Feldflächen und Fill sichtbar bleiben.
    graded = ImageChops.multiply(image, Image.new("RGB", image.size, (226, 236, 248)))
    rgba = graded.convert("RGBA")
    mask = Image.new("L", rgba.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, rgba.width - 1, rgba.height - 1), radius=MEADOW_RADIUS, fill=255)
    rgba.putalpha(mask.filter(ImageFilter.GaussianBlur(0.8)))
    return rgba


def winter_outputs() -> dict[Path, Image.Image]:
    files: dict[Path, Image.Image] = {}
    for name, image in build_grid_objects(WINTER_SHEET, WINTER_ORDER, 3, 3).items():
        if name == "fox":
            image = _cool(image, 0.85)
        elif name in ("bush", "rock"):
            image = _cool(image, 0.30)
        files[BOARD_DIR / f"winter_{name}.webp"] = image
    files[BOARD_DIR / "winter_meadow.webp"] = build_winter_meadow()
    return files


def outputs(world: str = "all") -> dict[Path, Image.Image]:
    files: dict[Path, Image.Image] = {}
    if world in ("all", "garden"):
        for name, image in build_objects().items():
            files[BOARD_DIR / f"obj_{name}.webp"] = image
        files[BOARD_DIR / "board_meadow.webp"] = build_meadow()
    if world in ("all", "winter"):
        files.update(winter_outputs())
    return files


def encode(image: Image.Image) -> bytes:
    from io import BytesIO

    buffer = BytesIO()
    image.save(buffer, format="WEBP", quality=90, method=6)
    return buffer.getvalue()


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="prüft nur, ob alle Dateien existieren")
    parser.add_argument("--world", choices=["all", "garden", "winter"], default="all", help="welche Welt schneiden")
    args = parser.parse_args()
    if args.check:
        missing = [name for name in OBJECT_ORDER if not (BOARD_DIR / f"obj_{name}.webp").is_file()]
        if not (BOARD_DIR / "board_meadow.webp").is_file():
            missing.append("board_meadow")
        missing += [f"winter_{name}" for name in WINTER_ORDER if not (BOARD_DIR / f"winter_{name}.webp").is_file()]
        if not (BOARD_DIR / "winter_meadow.webp").is_file():
            missing.append("winter_meadow")
        if missing:
            print("FEHLER: Spielfeld-Grafiken fehlen: " + ", ".join(missing))
            return 1
        print("OK: Spielfeld-Grafiken vorhanden.")
        return 0
    for path, image in outputs(args.world).items():
        data = encode(image)
        path.write_bytes(data)
        digest = hashlib.sha1(data).hexdigest()[:8]
        print(f"{path.relative_to(ROOT)}  {image.width}x{image.height}  {len(data) // 1024} KB  {digest}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
