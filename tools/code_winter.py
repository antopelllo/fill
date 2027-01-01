"""Winter-Welt von FillCode: Aufgaben-Generator.

Mechaniken (Regeln in `code_model.py` / `CodeSimulator.gd`):
  - Schlüssel & Tür:   ein Schlüssel öffnet alle Türen,
  - Schalter & Brücke: ein Schalter lässt alle Brücken über das Wasser erscheinen,
  - Eisfuchs:          zieht nach jedem Bewegungs- oder Warten-Befehl ein Feld weiter,
  - Warten-Block:      Fill bleibt stehen, der Fuchs zieht weiter.

Je Abschnitt entstehen 12 Aufgaben mit festem Zufall (`random.Random(Seed)`); jede
wird mit der Breitensuche `code_model.solve_winter` gelöst. Die Lösung ist das
kürzeste flache Programm; `par` ist seine Länge.
"""
from __future__ import annotations

import random
from typing import Any

import code_model as model

Cell = model.Cell
GRID = model.GRID_SIZE
MAX_SOLUTION = 12

# Abschnitt → (Klasse, Titel, Anweisung, Stufe, Seed, Aufgabenarten in Reihenfolge)
SECTIONS: dict[str, dict[str, Any]] = {
    "code_k2_s08": {
        "grade": 2, "title": "Winter: Schlüssel & Schalter", "level": 3, "seed": 5151, "wait": False, "max_solution": 10,
        "instruction": "Im verschneiten Garten braucht Fill einen Schlüssel für die Tür und einen Schalter für die Brücke.",
        "kinds": ["key"] * 6 + ["bridge"] * 6,
    },
    "code_k3_s08": {
        "grade": 3, "title": "Winter: Eisfuchs", "level": 4, "seed": 6161, "wait": True, "max_solution": 12,
        "instruction": "Der Eisfuchs läuft durch den Garten. Mit „Warten“ lässt Fill ihn vorbei.",
        "kinds": ["keylemon", "keylemon", "bridgekey", "bridgekey", "fox", "fox", "fox", "fox", "foxkey", "foxkey", "foxlemon", "foxlemon"],
    },
    "code_k4_s11": {
        "grade": 4, "title": "Winter: Meisterweg", "level": 5, "seed": 7171, "wait": True, "max_solution": 12,
        "instruction": "Schlüssel, Schalter und der Eisfuchs: Plane den Weg und warte im richtigen Moment.",
        "kinds": ["fox", "fox", "foxkey", "foxkey", "foxbridge", "foxbridge", "foxbridge", "bridgekey", "bridgekey", "foxkey", "foxbridge", "foxlemon"],
    },
}

PROMPTS = {
    "key": ("Hol den Schlüssel, öffne die Tür und bring Fill zum Ziel.", "Der Schlüssel öffnet die Tür. Hol ihn zuerst."),
    "keylemon": ("Hol den Schlüssel, sammle die Zitrone und bring Fill zum Ziel.", "Schlüssel, Zitrone, Tür: Plane die Reihenfolge."),
    "bridge": ("Tritt auf den Schalter, damit die Brücke erscheint, und geh zum Ziel.", "Auf dem Schalter erscheint die Brücke über das Wasser."),
    "bridgekey": ("Schalter für die Brücke, Schlüssel für die Tür: Bring Fill zum Ziel.", "Erst der Schalter, dann der Schlüssel, dann die Tür."),
    "fox": ("Weiche dem Eisfuchs aus. Mit „Warten“ bleibt Fill stehen.", "Der Fuchs zieht nach jedem Schritt weiter. Warte, bis der Weg frei ist."),
    "foxkey": ("Hol den Schlüssel und weiche dem Eisfuchs aus.", "Der Fuchs zieht nach jedem Schritt weiter. Warte, bis der Weg frei ist."),
    "foxbridge": ("Tritt auf den Schalter und weiche dem Eisfuchs aus.", "Der Fuchs zieht nach jedem Schritt weiter. Warte, bis der Weg frei ist."),
    "foxlemon": ("Sammle die Zitrone und weiche dem Eisfuchs aus.", "Der Fuchs zieht nach jedem Schritt weiter. Warte, bis der Weg frei ist."),
}


def _cell_json(cell: Cell) -> dict[str, int]:
    return {"x": cell[0], "y": cell[1]}


def _sorted(cells: set[Cell] | list[Cell]) -> list[Cell]:
    return sorted(cells, key=lambda c: (c[1], c[0]))


def _all_cells() -> list[Cell]:
    return [(x, y) for y in range(GRID) for x in range(GRID)]


def _ring(top_left: Cell) -> list[Cell]:
    x, y = top_left
    return [(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1)]


def _barrier(rng: random.Random, vertical: bool, line: int, gap: int) -> tuple[set[Cell], Cell]:
    """Eine Linie über das ganze Feld; an einer Stelle ist die Lücke."""
    cells: set[Cell] = set()
    for step in range(GRID):
        cells.add((line, step) if vertical else (step, line))
    gap_cell = (line, gap) if vertical else (gap, line)
    cells.discard(gap_cell)
    return cells, gap_cell


def _task_dict(kind: str, task_id: str, index: int, count: int, level: int, layout: dict[str, Any], solution: list[dict[str, Any]], max_extra: int) -> dict[str, Any]:
    collect = bool(layout["collectibles"])
    prompt, hint = PROMPTS[kind]
    par = model.count_commands(solution)
    task: dict[str, Any] = {
        "id": task_id,
        "type": "code",
        "mode": "collect" if collect else "move",
        "level": level,
        "prompt": prompt,
        "spoken": f"{prompt} Aufgabe {_number_word(index)} von {count}.",
        "hint": hint,
        "start": _cell_json(layout["start"]),
        "goal": _cell_json(layout["goal"]),
        "facing": model.FACING_NAMES[layout["facing"]],
        "walls": [_cell_json(c) for c in _sorted(layout["walls"])],
        "collectibles": [_cell_json(c) for c in _sorted(layout["collectibles"])],
    }
    if layout["water"]:
        task["water"] = [_cell_json(c) for c in _sorted(layout["water"])]
    for key in ("keys", "doors", "switches", "bridges"):
        if layout[key]:
            task[key] = [_cell_json(c) for c in _sorted(layout[key])]
    if layout["fox_path"]:
        task["fox_path"] = [_cell_json(c) for c in layout["fox_path"]]
    task["max_commands"] = min(20, par + max_extra)
    task["solution"] = solution
    task["par"] = par
    return task


_WORDS = {1: "eins", 2: "zwei", 3: "drei", 4: "vier", 5: "fünf", 6: "sechs", 7: "sieben", 8: "acht", 9: "neun", 10: "zehn", 11: "elf", 12: "zwölf"}


def _number_word(index: int) -> str:
    return _WORDS.get(index, str(index))


def _empty_layout() -> dict[str, Any]:
    return {"start": (0, 0), "goal": (0, 0), "facing": 0, "walls": set(), "water": set(), "collectibles": set(), "keys": set(), "doors": set(), "switches": set(), "bridges": set(), "fox_path": []}


def _random_layout(kind: str, rng: random.Random) -> dict[str, Any] | None:
    layout = _empty_layout()
    uses_key = "key" in kind
    uses_bridge = "bridge" in kind
    uses_fox = "fox" in kind
    wants_lemon = "lemon" in kind
    vertical = rng.choice([True, False])
    flip = rng.choice([False, True])

    def side(cell_axis: int, band: str) -> bool:
        # band: "near" (Startseite) oder "far" (Zielseite)
        near = cell_axis < 2 if not flip else cell_axis > 2
        return near if band == "near" else not near

    barriers: list[tuple[str, int]] = []
    if uses_key and uses_bridge:
        lines = (1, 3)
        barriers = [("bridge", lines[0] if not flip else lines[1]), ("key", lines[1] if not flip else lines[0])]
    elif uses_key:
        barriers = [("key", rng.choice([1, 2, 3]))]
    elif uses_bridge:
        barriers = [("bridge", rng.choice([1, 2, 3]))]
    for barrier_kind, line in barriers:
        gap = rng.randrange(GRID)
        cells, gap_cell = _barrier(rng, vertical, line, gap)
        if barrier_kind == "key":
            layout["walls"] |= cells
            layout["doors"].add(gap_cell)
        else:
            layout["water"] |= cells
            layout["bridges"].add(gap_cell)
    # Start und Ziel gegenüber der Linien; ohne Linien beliebig mit Mindestabstand.
    if barriers:
        axis = (lambda c: c[0]) if vertical else (lambda c: c[1])
        near_cells = [c for c in _all_cells() if (axis(c) == (0 if not flip else 4)) and c not in layout["walls"] | layout["water"]]
        far_cells = [c for c in _all_cells() if (axis(c) == (4 if not flip else 0)) and c not in layout["walls"] | layout["water"]]
        if not near_cells or not far_cells:
            return None
        layout["start"] = rng.choice(near_cells)
        layout["goal"] = rng.choice(far_cells)
        occupied = {layout["start"], layout["goal"]} | layout["walls"] | layout["water"] | layout["doors"] | layout["bridges"]
        # Schalter auf der Startseite, Schlüssel auf der erreichbaren Seite vor der Tür
        if uses_bridge:
            bridge_line = next(line for kind_name, line in barriers if kind_name == "bridge")
            options = [c for c in _all_cells() if c not in occupied and axis(c) < bridge_line] if not flip else [c for c in _all_cells() if c not in occupied and axis(c) > bridge_line]
            if not options:
                return None
            layout["switches"].add(rng.choice(options))
            occupied |= layout["switches"]
        if uses_key:
            key_line = next(line for kind_name, line in barriers if kind_name == "key")
            if uses_bridge:
                bridge_line = next(line for kind_name, line in barriers if kind_name == "bridge")
                low, high = sorted((bridge_line, key_line))
                options = [c for c in _all_cells() if c not in occupied and low < axis(c) < high]
            else:
                options = [c for c in _all_cells() if c not in occupied and ((axis(c) < key_line) if not flip else (axis(c) > key_line))]
            if not options:
                return None
            layout["keys"].add(rng.choice(options))
            occupied |= layout["keys"]
        # ein bis zwei zusätzliche Büsche zur Abwechslung (nicht auf den Linien)
        extras = [c for c in _all_cells() if c not in occupied]
        rng.shuffle(extras)
        layout["walls"] |= set(extras[: rng.choice([0, 1, 2])])
    else:
        start = (rng.randrange(GRID), rng.randrange(GRID))
        goal = (rng.randrange(GRID), rng.randrange(GRID))
        if abs(start[0] - goal[0]) + abs(start[1] - goal[1]) < 4:
            return None
        layout["start"], layout["goal"] = start, goal
        extras = [c for c in _all_cells() if c not in (start, goal)]
        rng.shuffle(extras)
        layout["walls"] = set(extras[: rng.choice([3, 4, 5])])
    layout["facing"] = rng.randrange(4)
    occupied_all = {layout["start"], layout["goal"]} | layout["walls"] | layout["water"] | layout["doors"] | layout["bridges"] | layout["keys"] | layout["switches"]
    if wants_lemon:
        options = [c for c in _all_cells() if c not in occupied_all]
        rng.shuffle(options)
        layout["collectibles"] = set(options[: rng.choice([1, 2])])
        occupied_all |= layout["collectibles"]
    if uses_fox:
        ring_options = [_ring((x, y)) for x in range(GRID - 1) for y in range(GRID - 1)]
        rng.shuffle(ring_options)
        chosen = None
        for ring in ring_options:
            if any(cell in occupied_all for cell in ring):
                continue
            chosen = ring
            break
        if chosen is None:
            return None
        if rng.random() < 0.5:
            chosen = [chosen[0], chosen[1], chosen[2], chosen[1]]  # hin und zurück statt Kreis
        layout["fox_path"] = chosen
    return layout


def _make_task(layout: dict[str, Any]) -> model.CodeTask:
    return model.CodeTask(
        start=layout["start"], goal=layout["goal"], facing=layout["facing"], walls=set(layout["walls"]), water=set(layout["water"]),
        collectibles=set(layout["collectibles"]), keys=set(layout["keys"]), doors=set(layout["doors"]), switches=set(layout["switches"]),
        bridges=set(layout["bridges"]), fox_path=list(layout["fox_path"]),
    )


def _acceptable(kind: str, layout: dict[str, Any], limit: int) -> list[dict[str, Any]] | None:
    task = _make_task(layout)
    solution = model.solve_winter(task, limit)
    if solution is None or len(solution) < 5:
        return None
    if "fox" in kind and not any(command["kind"] == model.WAIT_KIND for command in solution):
        return None
    if "fox" not in kind and any(command["kind"] == model.WAIT_KIND for command in solution):
        return None
    # Tür und Brücke müssen wirklich nötig sein.
    if layout["doors"]:
        without_key = _make_task({**layout, "keys": set()})
        if model.solve_winter(without_key, MAX_SOLUTION) is not None:
            return None
    if layout["bridges"]:
        without_switch = _make_task({**layout, "switches": set()})
        if model.solve_winter(without_switch, MAX_SOLUTION) is not None:
            return None
    return solution


def build_winter_section(section_id: str, count: int = 12) -> dict[str, Any]:
    spec = SECTIONS[section_id]
    rng = random.Random(int(spec["seed"]))
    kinds: list[str] = list(spec["kinds"])
    found: list[tuple[str, dict[str, Any], list[dict[str, Any]]]] = []
    seen: set[str] = set()
    for kind in kinds:
        for _attempt in range(30000):
            layout = _random_layout(kind, rng)
            if layout is None:
                continue
            solution = _acceptable(kind, layout, int(spec["max_solution"]))
            if solution is None:
                continue
            key = repr(sorted((k, sorted(v) if isinstance(v, set) else v) for k, v in layout.items()))
            if key in seen:
                continue
            seen.add(key)
            found.append((kind, layout, solution))
            break
        else:
            raise SystemExit(f"Keine Winter-Aufgabe '{kind}' für {section_id} gefunden.")
    # Innerhalb der Aufgabenarten nach Lösungslänge ordnen (leicht → schwer).
    order = {kind: position for position, kind in enumerate(dict.fromkeys(kinds))}
    found.sort(key=lambda entry: (order[entry[0]], len(entry[2])))
    tasks = [
        _task_dict(kind, f"{section_id}_t{index:02d}", index, count, int(spec["level"]), layout, solution, 3)
        for index, (kind, layout, solution) in enumerate(found, 1)
    ]
    section: dict[str, Any] = {
        "id": section_id,
        "title": spec["title"],
        "type": "code",
        "instruction": spec["instruction"],
        "level": int(spec["level"]),
        "mode": "move",
        "hint": "Plane den Weg Schritt für Schritt und starte dann das Programm.",
        "world": "winter",
    }
    if spec["wait"]:
        section["wait"] = True
    section["tasks"] = tasks
    return section
