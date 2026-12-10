#!/usr/bin/env python3
"""Liest die gemalte Wegmitte aus den Führerschein-Bühnen.

Die weißen Striche im Weg sind der zuverlässigste Marker für die Mitte des
gebackenen Weges. Statt einzelner heller Pixel werden zusammenhängende
Strich-Flächen erkannt und deren Mittelpunkte verwendet; so verfälschen
einzelne Glanzlichter oder ausgefranste Ränder die Tabelle nicht. Das Skript
erzeugt daraus eine kleine Lookup-Tabelle in `data/fuehrerschein_paths.json`,
damit `FuehrerscheinPath.gd` die Knoten exakt auf den gemalten Weg setzen kann.

Aufruf:
    python3 tools/extract_fuehrerschein_paths.py
"""
from __future__ import annotations

import json
import math
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
HOME = ROOT / "assets" / "ui" / "fuehrerschein"
OUT = ROOT / "data" / "fuehrerschein_paths.json"

PATH_X = 210.0
PATH_Y = 280.0
LEFT = 20.0
RIGHT = 1010.0
BASE_Y = 100.0
AMPLITUDE = 50.0
WAVES = 1.15
X_MIN = -40.0
X_MAX = 1010.0
STEP = 5.0


def guide_y(local_x: float) -> float:
    t = (local_x - LEFT) / (RIGHT - LEFT)
    return BASE_Y + math.sin(t * math.tau * WAVES) * AMPLITUDE


DASH_MIN_CHANNEL = 195
DASH_MAX_CHROMA = 40
DASH_MIN_PIXELS = 8
DASH_MAX_WIDTH = 42
DASH_MAX_HEIGHT = 18
DASH_MIN_ASPECT = 1.5


def _blob_centers(image: Image.Image) -> list[tuple[float, float]]:
    mask: set[tuple[int, int]] = set()
    for x in range(170, 1241):
        for y in range(300, 466):
            r, g, b = image.getpixel((x, y))
            if min(r, g, b) > DASH_MIN_CHANNEL and max(r, g, b) - min(r, g, b) < DASH_MAX_CHROMA:
                mask.add((x, y))
    seen: set[tuple[int, int]] = set()
    centers: list[tuple[float, float]] = []
    for start in list(mask):
        if start in seen:
            continue
        stack = [start]
        seen.add(start)
        pixels: list[tuple[int, int]] = []
        while stack:
            px, py = stack.pop()
            pixels.append((px, py))
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    neighbour = (px + dx, py + dy)
                    if neighbour in mask and neighbour not in seen:
                        seen.add(neighbour)
                        stack.append(neighbour)
        if len(pixels) < DASH_MIN_PIXELS:
            continue
        xs = [px for px, _ in pixels]
        ys = [py for _, py in pixels]
        width = max(xs) - min(xs) + 1
        height = max(ys) - min(ys) + 1
        if width > DASH_MAX_WIDTH or height > DASH_MAX_HEIGHT:
            continue
        if height <= 0 or width / height < DASH_MIN_ASPECT:
            continue
        centers.append((sum(xs) / len(xs), sum(ys) / len(ys)))
    centers.sort()
    return centers


def detect_points(name: str) -> list[tuple[float, float]]:
    image = Image.open(HOME / f"bg_journey_{name}.webp").convert("RGB").resize((1280, 720), Image.Resampling.LANCZOS)
    return [(x - PATH_X, y - PATH_Y) for x, y in _blob_centers(image)]


def _interpolate(points: list[tuple[float, float]], x: float) -> float:
    """Folgt der Strichmitte; außerhalb wird mit der Randsteigung verlängert."""
    if not points:
        return guide_y(x)
    if len(points) == 1:
        return points[0][1]
    first_x, first_y = points[0]
    last_x, last_y = points[-1]
    if x <= first_x:
        next_x, next_y = points[1]
        slope = (next_y - first_y) / max(0.001, next_x - first_x)
        return first_y + slope * (x - first_x)
    if x >= last_x:
        prev_x, prev_y = points[-2]
        slope = (last_y - prev_y) / max(0.001, last_x - prev_x)
        return last_y + slope * (x - last_x)
    for index in range(len(points) - 1):
        x0, y0 = points[index]
        x1, y1 = points[index + 1]
        if x0 <= x <= x1:
            t = 0.0 if math.isclose(x0, x1) else (x - x0) / (x1 - x0)
            return y0 + (y1 - y0) * t
    return points[-1][1]


def build_table(points: list[tuple[float, float]]) -> list[list[float]]:
    points = sorted(points)
    table: list[list[float]] = []
    x = X_MIN
    while x <= X_MAX + 0.1:
        y = _interpolate(points, x)
        table.append([round(x, 1), round(max(30.0, min(180.0, y)), 1)])
        x += STEP

    # Leichte Glättung.
    smoothed: list[list[float]] = []
    for index, (x, y) in enumerate(table):
        values = [table[j][1] for j in range(max(0, index - 3), min(len(table), index + 4))]
        smoothed.append([x, round(sum(values) / len(values), 1)])
    return smoothed


def main() -> None:
    data = {}
    for name in ("medien", "code"):
        points = detect_points(name)
        table = build_table(points)
        data[name] = table
        print(f"  {name}: {len(points)} Stützpunkte, {len(table)} Tabellenwerte")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n", encoding="utf-8")
    print(f"extract_fuehrerschein_paths: {OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
