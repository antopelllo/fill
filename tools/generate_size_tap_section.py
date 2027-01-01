#!/usr/bin/env python3
"""Erzeugt den Vorschul-Abschnitt „Groß, klein, dick, dünn“.

Der Abschnitt liegt in data/lessons/sachunterricht_k0.json und wird
deterministisch aus festen Layouts und einem Seed erzeugt. So bleiben die
Größen eindeutig, die Formen überlappen nicht und der Abschnitt ist
reproduzierbar.

Aufruf:
    python3 tools/generate_size_tap_section.py
    python3 tools/generate_size_tap_section.py --check
"""
from __future__ import annotations

import argparse
import json
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LESSON = ROOT / "data" / "lessons" / "sachunterricht_k0.json"
SECTION_ID = "su_k0_s06"

CANVAS_W = 620
CANVAS_H = 360


def _grid_positions(rng, cols, rows, margin_x, margin_y, jitter):
    xs = [margin_x + (CANVAS_W - 2 * margin_x) * i / (cols - 1) for i in range(cols)]
    ys = [margin_y + (CANVAS_H - 2 * margin_y) * j / (rows - 1) for j in range(rows)]
    positions = []
    for y in ys:
        for x in xs:
            positions.append((x + rng.uniform(-jitter, jitter), y + rng.uniform(-jitter, jitter)))
    rng.shuffle(positions)
    return positions


def _pick_sizes(target, count):
    tables = {
        ("smallest", 6): [10, 18, 23, 27, 31, 36],
        ("largest", 6): [12, 17, 22, 27, 32, 44],
        ("smallest", 9): [9, 15, 18, 21, 24, 27, 30, 33, 37],
        ("largest", 9): [10, 14, 18, 22, 25, 28, 31, 35, 42],
        ("smallest", 12): [8, 14, 16, 18, 20, 22, 24, 26, 28, 30, 32, 35],
        ("largest", 12): [9, 12, 14, 16, 18, 20, 22, 24, 26, 28, 31, 39],
    }
    return list(tables[(target, count)])


def _assign_target(rng, target, count, values):
    target_value = min(values) if target in ("smallest", "thinnest") else max(values)
    target_index = rng.randrange(count)
    rest = [v for v in values if v != target_value]
    rng.shuffle(rest)
    assigned = []
    rest_index = 0
    for index in range(count):
        if index == target_index:
            assigned.append(target_value)
        else:
            assigned.append(rest[rest_index])
            rest_index += 1
    return assigned, target_index


def dot_task(rng, index, target, count, color, prompt):
    cols, rows, mx, my, jitter = {
        6: (3, 2, 92, 92, 16),
        9: (3, 3, 92, 72, 12),
        12: (4, 3, 82, 72, 10),
    }[count]
    positions = _grid_positions(rng, cols, rows, mx, my, jitter)
    values, target_index = _assign_target(rng, target, count, _pick_sizes(target, count))
    items = []
    for i, ((x, y), size) in enumerate(zip(positions, values)):
        x = min(max(x, size + 12), CANVAS_W - size - 12)
        y = min(max(y, size + 12), CANVAS_H - size - 12)
        items.append({
            "id": f"p{i + 1}",
            "x": round(x),
            "y": round(y),
            "size": size,
        })
    return _task(index, "dot", target, color, prompt, items, items[target_index]["id"])


def bar_task(rng, index, target, count, color, prompt):
    ys = [60, 120, 180, 240, 300] if count == 5 else [50, 104, 158, 212, 266, 320]
    values = [6, 12, 16, 20, 24] if target == "thinnest" and count == 5 else \
             [8, 14, 18, 22, 32] if target == "thickest" and count == 5 else \
             [5, 10, 13, 16, 19, 23] if target == "thinnest" else \
             [7, 11, 15, 19, 23, 34]
    values, target_index = _assign_target(rng, target, count, values)
    items = []
    for i, (y, thickness) in enumerate(zip(ys, values)):
        width = rng.randint(190, 440)
        x = 310 + rng.randint(-24, 24)
        x = min(max(x, width // 2 + 40), CANVAS_W - width // 2 - 40)
        items.append({
            "id": f"b{i + 1}",
            "x": x,
            "y": y,
            "w": width,
            "h": thickness,
        })
    return _task(index, "bar", target, color, prompt, items, items[target_index]["id"])


def ring_task(rng, index, target, count, color, prompt):
    positions = [(130, 100), (310, 100), (490, 100), (130, 260), (310, 260), (490, 260)]
    values = [4, 8, 11, 14, 17, 20] if target == "thinnest" else [5, 9, 12, 15, 18, 26]
    values, target_index = _assign_target(rng, target, count, values)
    radii = [26, 30, 34, 38, 42, 46]
    rng.shuffle(radii)
    items = []
    for i, ((x, y), thickness) in enumerate(zip(positions, values)):
        items.append({
            "id": f"r{i + 1}",
            "x": x,
            "y": y,
            "r": radii[i],
            "t": thickness,
        })
    return _task(index, "ring", target, color, prompt, items, items[target_index]["id"])


def image_task(rng, index, target, count, image, prompt):
    positions = _grid_positions(rng, 3, 2, 120, 100, 6)
    values = [40, 48, 58, 68, 80, 100] if target == "largest" else [36, 50, 60, 70, 80, 90]
    values, target_index = _assign_target(rng, target, count, values)
    items = []
    for i, ((x, y), size) in enumerate(zip(positions, values)):
        x = min(max(x, size / 2 + 20), CANVAS_W - size / 2 - 20)
        y = min(max(y, size / 2 + 20), CANVAS_H - size / 2 - 20)
        items.append({
            "id": f"i{i + 1}",
            "x": round(x),
            "y": round(y),
            "size": size,
        })
    task = _task(index, "image", target, "teal", prompt, items, items[target_index]["id"])
    task["image"] = image
    return task


def _task(index, shape, target, color, prompt, items, answer):
    return {
        "id": f"{SECTION_ID}_t{index:02d}",
        "type": "size_tap",
        "prompt": prompt,
        "spoken": prompt,
        "language": "de",
        "shape": shape,
        "target": target,
        "color": color,
        "items": items,
        "answer": answer,
    }


def build_section():
    rng = random.Random(20261202)
    tasks = [
        dot_task(rng, 1, "smallest", 6, "teal", "Tippe den kleinsten Punkt."),
        dot_task(rng, 2, "largest", 6, "orange", "Tippe den größten Punkt."),
        dot_task(rng, 3, "smallest", 9, "purple", "Tippe den kleinsten Punkt."),
        dot_task(rng, 4, "largest", 9, "blue", "Tippe den größten Punkt."),
        dot_task(rng, 5, "smallest", 12, "red", "Tippe den kleinsten Punkt."),
        dot_task(rng, 6, "largest", 12, "green", "Tippe den größten Punkt."),
        bar_task(rng, 7, "thickest", 5, "orange", "Tippe den dicksten Balken."),
        bar_task(rng, 8, "thinnest", 5, "blue", "Tippe den dünnsten Balken."),
        ring_task(rng, 9, "thickest", 6, "purple", "Tippe den dicksten Ring."),
        ring_task(rng, 10, "thinnest", 6, "teal", "Tippe den dünnsten Ring."),
        image_task(rng, 11, "largest", 6, "res://assets/ui/pictures/essen/apfel.png",
                   "Tippe den größten Apfel."),
        image_task(rng, 12, "smallest", 6, "res://assets/ui/pictures/essen/kirsche.png",
                   "Tippe die kleinste Kirsche."),
    ]
    return {
        "id": SECTION_ID,
        "title": "Groß, klein, dick, dünn",
        "type": "size_tap",
        "tasks": tasks,
    }


def _check_section(section):
    for task in section["tasks"]:
        shape = task["shape"]
        target = task["target"]
        items = task["items"]
        ids = {item["id"] for item in items}
        if task["answer"] not in ids:
            raise SystemExit(f"{task['id']}: answer fehlt in items")
        if shape in ("dot", "image"):
            values = [item["size"] for item in items]
        elif shape == "bar":
            values = [item["h"] for item in items]
        else:
            values = [item["t"] for item in items]
        expected = min(values) if target in ("smallest", "thinnest") else max(values)
        if len([v for v in values if v == expected]) != 1:
            raise SystemExit(f"{task['id']}: Zielgröße ist nicht eindeutig")
        answer_value = values[[item["id"] for item in items].index(task["answer"])]
        if answer_value != expected:
            raise SystemExit(f"{task['id']}: answer ist nicht die Zielgröße")
        ordered = sorted(values)
        if len(ordered) > 1:
            if target in ("smallest", "thinnest") and ordered[1] < ordered[0] * 1.15:
                raise SystemExit(f"{task['id']}: Ziel ist zu wenig kleiner")
            if target in ("largest", "thickest") and ordered[-2] > ordered[-1] / 1.15:
                raise SystemExit(f"{task['id']}: Ziel ist zu wenig größer")
        rects = [_hit_rect(item, shape) for item in items]
        for i in range(len(rects)):
            for j in range(i + 1, len(rects)):
                a, b = rects[i], rects[j]
                if a[0] < b[2] and b[0] < a[2] and a[1] < b[3] and b[1] < a[3]:
                    raise SystemExit(f"{task['id']}: Trefferflächen überlappen ({i}, {j})")
        for item in items:
            if shape == "dot":
                r = item["size"]
                if item["x"] - r < 8 or item["x"] + r > CANVAS_W - 8 or item["y"] - r < 8 or item["y"] + r > CANVAS_H - 8:
                    raise SystemExit(f"{task['id']}: Punkt außerhalb")
            elif shape == "bar":
                if item["x"] - item["w"] / 2 < 8 or item["x"] + item["w"] / 2 > CANVAS_W - 8:
                    raise SystemExit(f"{task['id']}: Balken außerhalb")
            elif shape == "ring":
                outer = item["r"] + item["t"] / 2
                if item["x"] - outer < 8 or item["x"] + outer > CANVAS_W - 8 or item["y"] - outer < 8 or item["y"] + outer > CANVAS_H - 8:
                    raise SystemExit(f"{task['id']}: Ring außerhalb")
            else:
                s = item["size"] / 2
                if item["x"] - s < 8 or item["x"] + s > CANVAS_W - 8 or item["y"] - s < 8 or item["y"] + s > CANVAS_H - 8:
                    raise SystemExit(f"{task['id']}: Bild außerhalb")


def _hit_rect(item, shape):
    x, y = item["x"], item["y"]
    if shape == "bar":
        w = max(item["w"], 24)
        h = max(item["h"], 52)
        return (x - w / 2, y - h / 2, x + w / 2, y + h / 2)
    if shape == "ring":
        side = (item["r"] + item["t"] / 2) * 2 + 16
        return (x - side / 2, y - side / 2, x + side / 2, y + side / 2)
    if shape == "image":
        side = max(item["size"], 56) + 12
        return (x - side / 2, y - side / 2, x + side / 2, y + side / 2)
    r = max(item["size"], 28) + 6
    return (x - r, y - r, x + r, y + r)


def main():
    parser = argparse.ArgumentParser(description="Erzeugt den Größen-Abschnitt für Sachunterricht K0.")
    parser.add_argument("--check", action="store_true", help="Nur prüfen, nicht schreiben")
    args = parser.parse_args()

    section = build_section()
    _check_section(section)
    data = json.loads(LESSON.read_text(encoding="utf-8"))
    sections = data.get("sections", [])
    replaced = False
    for index, existing in enumerate(sections):
        if isinstance(existing, dict) and existing.get("id") == SECTION_ID:
            sections[index] = section
            replaced = True
            break
    if not replaced:
        sections.append(section)
    data["sections"] = sections
    content = json.dumps(data, ensure_ascii=False, indent=2) + "\n"
    if args.check:
        current = LESSON.read_text(encoding="utf-8")
        if current != content:
            raise SystemExit("FEHLER: Abschnitt ist nicht aktuell. Bitte ohne --check ausführen.")
        print(f"OK: {SECTION_ID} ist aktuell ({len(section['tasks'])} Aufgaben).")
        return
    LESSON.write_text(content, encoding="utf-8")
    print(f"OK: {SECTION_ID} mit {len(section['tasks'])} Aufgaben geschrieben.")


if __name__ == "__main__":
    main()
