#!/usr/bin/env python3
"""Erzeugt und pflegt die FillCode-Inhalte (`data/lessons/code_k0–k4.json`).

Der Generator ist idempotent und ergänzt:
  - `solution` und `par` (kürzestes Programm) für alle lösbaren Aufgaben,
  - `story` / `story_done` je Abschnitt (Texte in `code_content_data.py`),
  - „Zitronen“ statt „Sterne“ in den Anzeige-Texten,
  - Klasse 1: Abschnitt 1 mit festen Pfeilen, neuer Abschnitt 8 „Pfeil-Wege“,
  - neue Abschnitte „Muster“ (Klasse 2–4) mit Wiederhole-Blöcken,
  - neuer Abschnitt „Zaubersprüche“ (Klasse 4) mit Unterprogramm.

Die Spezialstein-Abschnitte (`code_k0_s02–s04`, `code_k1_s07`) gehören
`generate_code_specials.py`; hier bekommen sie nur Geschichte und `par`.

Aufruf:
    python3 tools/generate_code_content.py
    python3 tools/generate_code_content.py --check
"""
from __future__ import annotations

import argparse
import json
import random
import sys
from pathlib import Path
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))

import code_content_data as data_tools  # noqa: E402
import code_model as model
import code_winter  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
LESSONS = ROOT / "data" / "lessons"
SPECIAL_SECTIONS = {"code_k0_s02", "code_k0_s03", "code_k0_s04", "code_k1_s07"}
SOLVABLE_MODES = {"move", "collect", "loop", "debug"}
STAR_MODES = {"move", "collect", "loop"}
F = {"kind": "forward"}
L = {"kind": "left"}
R = {"kind": "right"}


def cell_json(cell: model.Cell) -> dict[str, int]:
    return {"x": cell[0], "y": cell[1]}


# ------------------------------------------------------------ Lösungen und par

def decorate_task(task: dict[str, Any], section: dict[str, Any]) -> None:
    mode = str(task.get("mode", section.get("mode", "move"))).lower()
    if mode == "modify":
        mode = "debug"
    if mode not in SOLVABLE_MODES:
        return
    try:
        code_task = model.task_from_json(task)
    except (KeyError, TypeError, ValueError, IndexError):
        return
    if code_task.has_specials():
        return
    limit = int(task.get("max_commands", 8))
    controls = str(task.get("controls", section.get("controls", "turn"))).lower()
    absolute = controls == "absolute"
    loops_allowed = bool(task.get("loops", section.get("loops", True)))
    attempts = [True] if mode == "loop" else [False, True]
    solution = None
    for allow in attempts:
        if allow and not loops_allowed:
            continue
        solution = model.solve(code_task, limit, allow, absolute)
        if solution is not None:
            break
    if solution is None:
        return
    task["solution"] = solution
    if mode in STAR_MODES:
        task["par"] = model.count_commands(solution)


# ------------------------------------------------------------ Klasse 1: Pfeile

def convert_arrows_section(section: dict[str, Any]) -> None:
    section["controls"] = "absolute"
    section["loops"] = False
    section["instruction"] = "Tippe den Pfeil. Fill geht einen Schritt in die Richtung des Pfeils."
    section["hint"] = "Zähle die Felder bis zum Ziel."


def loops_unneeded(section: dict[str, Any]) -> bool:
    """True, wenn jede Aufgabe des Abschnitts ohne Wiederhole-Block lösbar ist."""
    for task in section.get("tasks", []):
        try:
            code_task = model.task_from_json(task)
        except (KeyError, TypeError, ValueError, IndexError):
            return False
        controls = str(task.get("controls", section.get("controls", "turn"))).lower()
        if model.solve(code_task, int(task.get("max_commands", 8)), False, controls == "absolute") is None:
            return False
    return True


def build_arrow_paths() -> dict[str, Any]:
    """Abschnitt „Pfeil-Wege“: Wege mit Ecken, nur mit Richtungspfeilen."""
    rng = random.Random(11)
    specs = [
        ((0, 0), (3, 2)), ((4, 0), (1, 2)), ((0, 4), (3, 2)), ((4, 4), (2, 1)),
        ((1, 0), (1, 4)), ((0, 2), (4, 2)), ((2, 0), (4, 3)), ((3, 4), (0, 1)),
        ((0, 1), (3, 4)), ((4, 3), (1, 0)), ((1, 1), (4, 3)), ((3, 0), (0, 3)),
    ]
    tasks: list[dict[str, Any]] = []
    for index, (start, goal) in enumerate(specs, 1):
        walls: list[model.Cell] = []
        if index > 4:
            # Ein Hindernis neben der direkten Linie, ohne den Weg zu sperren.
            candidates = [
                (x, y) for x in range(model.GRID_SIZE) for y in range(model.GRID_SIZE)
                if (x, y) not in (start, goal) and abs(x - goal[0]) + abs(y - goal[1]) == 1
            ]
            rng.shuffle(candidates)
            for wall in candidates:
                test = model.CodeTask(start=start, goal=goal, walls={wall})
                if model.solve(test, 8, False, True) is not None:
                    walls = [wall]
                    break
        code_task = model.CodeTask(start=start, goal=goal, walls=set(walls))
        solution = model.solve(code_task, 8, True, True)
        assert solution is not None, (start, goal, walls)
        par = model.count_commands(solution)
        tasks.append({
            "id": f"code_k1_s08_t{index:02d}",
            "type": "code",
            "mode": "move",
            "level": 3,
            "prompt": "Bringe Fill mit den Pfeilen zum Ziel.",
            "spoken": f"Tippe die Pfeile und bringe Fill zum Ziel. Aufgabe {number_word(index)} von 12.",
            "hint": "Zerlege den Weg in gerade Stücke.",
            "start": cell_json(start),
            "goal": cell_json(goal),
            "facing": "east",
            "walls": [cell_json(w) for w in walls],
            "collectibles": [],
            "max_commands": max(par + 2, 4),
            "solution": solution,
            "par": par,
        })
    tasks.sort(key=lambda task: (task["par"], task["id"]))
    for index, task in enumerate(tasks, 1):
        task["id"] = f"code_k1_s08_t{index:02d}"
        task["spoken"] = f"Tippe die Pfeile und bringe Fill zum Ziel. Aufgabe {number_word(index)} von 12."
    return {
        "id": "code_k1_s08",
        "title": "Pfeil-Wege",
        "type": "code",
        "instruction": "Nutze die Pfeile und plane den Weg um die Ecken. Mit dem Wiederhole-Block sparst du Befehle.",
        "level": 3,
        "mode": "move",
        "hint": "Zerlege den Weg in gerade Stücke.",
        "controls": "absolute",
        "tasks": tasks,
    }


def number_word(index: int) -> str:
    return "eins" if index == 1 else str(index)


# ------------------------------------------------------------ Muster-Abschnitte

BODIES: list[list[dict[str, Any]]] = [
    [F, R, F, L], [F, L, F, R], [F, F, R], [F, F, L], [F, R], [F, L], [F, F, R, F, F, L], [F, R, F, R],
]
PREFIXES: list[list[dict[str, Any]]] = [[], [F], [R], [L], [F, F]]
SUFFIXES: list[list[dict[str, Any]]] = [[], [F], [R, F], [L, F]]
NEIGHBORS = [(1, 0), (0, 1), (-1, 0), (0, -1)]


def _shape_key(program: list[dict[str, Any]]) -> str:
    return model.canonical(program)


def pattern_candidates(rng: random.Random) -> list[tuple[list[dict[str, Any]], model.Cell, int, list[model.Cell]]]:
    found: list[tuple[list[dict[str, Any]], model.Cell, int, list[model.Cell]]] = []
    for body in BODIES:
        for times in (2, 3, 4):
            for prefix in PREFIXES:
                for suffix in SUFFIXES:
                    program = prefix + [{"kind": "repeat", "times": times, "body": body}] + suffix
                    for facing in range(4):
                        for x in range(model.GRID_SIZE):
                            for y in range(model.GRID_SIZE):
                                task = model.CodeTask(start=(x, y), goal=(-1, -1), facing=facing)
                                result = model.run_program(task, program)
                                if result["crashed"]:
                                    continue
                                trail = result["trail"]
                                distinct = list(dict.fromkeys(trail))
                                if len(distinct) < 6 or result["cell"] == (x, y):
                                    continue
                                found.append((program, (x, y), facing, trail))
    rng.shuffle(found)
    return found


def build_pattern_section(grade: int, count: int = 12) -> dict[str, Any]:
    rng = random.Random(1000 + grade)
    candidates = pattern_candidates(rng)
    with_walls = grade >= 3
    wall_count = 2 if grade == 3 else (3 if grade == 4 else 0)
    min_gain = 3 if grade <= 3 else 4
    chosen: list[dict[str, Any]] = []
    used_shapes: dict[str, int] = {}
    used_starts: set[tuple[model.Cell, int]] = set()
    for program, start, facing, trail in candidates:
        if len(chosen) >= count:
            break
        shape = _shape_key([c for c in program if c["kind"] == "repeat"])
        if used_shapes.get(shape, 0) >= 2 or (start, facing) in used_starts:
            continue
        distinct = list(dict.fromkeys(trail))
        goal = trail[-1]
        inner = [cell for cell in distinct if cell not in (start, goal)]
        if len(inner) < 3:
            continue
        stride = max(1, len(inner) // (4 if grade == 2 else 5))
        lemons = inner[::stride][:5]
        walls: list[model.Cell] = []
        if with_walls:
            around = [
                (cx + dx, cy + dy) for (cx, cy) in distinct for (dx, dy) in NEIGHBORS
                if model.in_bounds((cx + dx, cy + dy)) and (cx + dx, cy + dy) not in distinct
            ]
            around = sorted(set(around))
            rng.shuffle(around)
            walls = around[:wall_count]
        task = model.CodeTask(start=start, goal=goal, facing=facing, walls=set(walls), collectibles=set(lemons))
        loop_solution = model.solve(task, 9, True)
        if loop_solution is None:
            continue
        loop_min = model.count_commands(loop_solution)
        flat = model.solve(task, loop_min + min_gain - 1, False)
        if flat is not None:
            continue
        single = model.solve(task, loop_min, True, False, 1)
        if single is not None:
            continue
        used_shapes[shape] = used_shapes.get(shape, 0) + 1
        used_starts.add((start, facing))
        chosen.append({
            "loop_min": loop_min, "trail": len(distinct), "start": start, "goal": goal,
            "facing": facing, "walls": walls, "lemons": lemons, "solution": loop_solution,
        })
    if len(chosen) < count:
        raise SystemExit(f"Nur {len(chosen)} von {count} Muster-Aufgaben für Klasse {grade} gefunden.")
    chosen.sort(key=lambda entry: (entry["loop_min"], entry["trail"], entry["start"]))
    tasks: list[dict[str, Any]] = []
    for index, entry in enumerate(chosen, 1):
        slack = 1 if grade <= 3 else 0
        prompt = "Sammle alle Zitronen und erreiche das Ziel mit wenigen Befehlen."
        hint = {
            2: "Das Muster wiederholt sich. Packe die gleichen Befehle in einen Wiederhole-Block.",
            3: "Welche Befehle kommen immer wieder? Lege sie gemeinsam in einen Block.",
            4: "Ein Wiederhole-Block darf mehrere Befehle enthalten. Such das Muster.",
        }[grade]
        tasks.append({
            "id": f"code_k{grade}_s07_t{index:02d}",
            "type": "code",
            "mode": "loop",
            "level": grade + 1,
            "prompt": prompt,
            "spoken": f"Sammle die Zitronen und nutze einen Wiederhole-Block mit mehreren Befehlen. Aufgabe {number_word(index)} von {count}.",
            "hint": hint,
            "start": cell_json(entry["start"]),
            "goal": cell_json(entry["goal"]),
            "facing": model.FACING_NAMES[entry["facing"]],
            "walls": [cell_json(w) for w in entry["walls"]],
            "collectibles": [cell_json(c) for c in entry["lemons"]],
            "max_commands": entry["loop_min"] + slack,
            "solution": entry["solution"],
            "par": entry["loop_min"],
        })
    title = {2: "Treppen-Muster", 3: "Schleifen-Muster", 4: "Muster-Meister"}[grade]
    instruction = {
        2: "Ein Muster wiederholt sich. Nutze einen Wiederhole-Block mit mehreren Befehlen.",
        3: "Sammle die Zitronen. Ein Block darf mehrere Befehle enthalten.",
        4: "Lange Muster mit Hindernissen. Wähle die Befehle im Block klug.",
    }[grade]
    return {
        "id": f"code_k{grade}_s07",
        "title": title,
        "type": "code",
        "instruction": instruction,
        "level": grade + 1,
        "mode": "loop",
        "hint": hint,
        "tasks": tasks,
    }


# ------------------------------------------------------------ Zaubersprüche (Klasse 4)

FUNCTION_BODIES: list[list[dict[str, Any]]] = [[F, F, R], [F, R, F], [F, F, L], [F, L, F], [F, R], [F, L]]


def build_function_section(count: int = 12) -> dict[str, Any]:
    rng = random.Random(4242)
    chosen: list[dict[str, Any]] = []
    seen: set[str] = set()
    attempts = 0
    while len(chosen) < count and attempts < 20000:
        attempts += 1
        function = list(rng.choice(FUNCTION_BODIES))
        length = rng.choice([4, 4, 5, 5, 6])
        main = [rng.choice([{"kind": "call"}, {"kind": "call"}, {"kind": "call"}, F, L, R]) for _ in range(length)]
        calls = sum(1 for command in main if command["kind"] == "call")
        if calls < 3 or calls == length:
            continue
        key = model.canonical(main) + "|" + model.canonical(function)
        if key in seen:
            continue
        start = (rng.randrange(model.GRID_SIZE), rng.randrange(model.GRID_SIZE))
        facing = rng.randrange(4)
        base = model.CodeTask(start=start, goal=(-1, -1), facing=facing, function=function)
        result = model.run_program(base, main)
        if result["crashed"]:
            continue
        trail = result["trail"]
        distinct = list(dict.fromkeys(trail))
        goal = trail[-1]
        if len(distinct) < 8 or goal == start:
            continue
        inner = [cell for cell in distinct if cell not in (start, goal)]
        lemons = inner[1::4][:3]
        plain = model.CodeTask(start=start, goal=goal, facing=facing, collectibles=set(lemons))
        # Ohne Zauberspruch darf das Programm nicht in dasselbe Befehlslimit passen.
        if model.solve(plain, len(main), True) is not None:
            continue
        task_with_function = model.CodeTask(start=start, goal=goal, facing=facing, collectibles=set(lemons), function=function)
        if not model.run_program(task_with_function, main)["success"]:
            continue
        seen.add(key)
        chosen.append({"main": main, "function": function, "start": start, "goal": goal, "facing": facing, "lemons": lemons, "trail": len(distinct)})
    if len(chosen) < count:
        raise SystemExit(f"Nur {len(chosen)} von {count} Zauberspruch-Aufgaben gefunden.")
    chosen.sort(key=lambda entry: (len(entry["main"]), len(entry["function"]), entry["trail"]))
    tasks: list[dict[str, Any]] = []
    for index, entry in enumerate(chosen, 1):
        collect = bool(entry["lemons"])
        tasks.append({
            "id": f"code_k4_s08_t{index:02d}",
            "type": "code",
            "mode": "loop",
            "level": 5,
            "prompt": "Baue einen Zauberspruch und rufe ihn auf. Sammle die Zitronen und erreiche das Ziel." if collect else "Baue einen Zauberspruch und erreiche das Ziel.",
            "spoken": f"Baue einen Zauberspruch und rufe ihn mehrmals auf. Aufgabe {number_word(index)} von {count}.",
            "hint": "Was sich wiederholt, kommt in den Zauberspruch. Rufe ihn dann mit dem grünen Block auf.",
            "start": cell_json(entry["start"]),
            "goal": cell_json(entry["goal"]),
            "facing": model.FACING_NAMES[entry["facing"]],
            "walls": [],
            "collectibles": [cell_json(c) for c in entry["lemons"]],
            "max_commands": len(entry["main"]),
            "function_limit": len(entry["function"]),
            "solution": entry["main"],
            "solution_function": entry["function"],
            "par": len(entry["main"]) + len(entry["function"]),
        })
    return {
        "id": "code_k4_s08",
        "title": "Zaubersprüche",
        "type": "code",
        "instruction": "Baue einen Zauberspruch aus bis zu drei Befehlen und rufe ihn im Programm auf.",
        "level": 5,
        "mode": "loop",
        "hint": "Was sich wiederholt, kommt in den Zauberspruch. Rufe ihn dann mit dem grünen Block auf.",
        "tasks": tasks,
    }


# ------------------------------------------------------------ Klasse 4: Bedingungen

UNTIL = {"kind": "until_goal"}


def _until(body: list[dict[str, Any]]) -> dict[str, Any]:
    return {"kind": "until_goal", "body": body}


def _if(cond: str, then: list[dict[str, Any]], otherwise: list[dict[str, Any]]) -> dict[str, Any]:
    return {"kind": "if", "cond": cond, "then": then, "else": otherwise}


def _garden_json(start: model.Cell, facing: int, walls: set[model.Cell], first: bool) -> dict[str, Any]:
    entry: dict[str, Any] = {"x": start[0], "y": start[1], "facing": model.FACING_NAMES[facing]}
    entry["walls"] = [cell_json(cell) for cell in sorted(walls, key=lambda c: (c[1], c[0]))]
    return entry


def _condition_task(task_id: str, index: int, count: int, gardens: list[dict[str, Any]], goal: model.Cell, solution: list[dict[str, Any]], prompt: str, hint: str, spoken_tail: str, extra: int = 2) -> dict[str, Any]:
    """Baut eine Bedingungs-Aufgabe mit mehreren Gärten. Der erste Garten ist die Aufgabe selbst."""
    first = gardens[0]
    par = model.count_commands(solution)
    return {
        "id": task_id,
        "type": "code",
        "mode": "loop",
        "level": 5,
        "prompt": prompt,
        "spoken": f"{spoken_tail} Aufgabe {number_word(index)} von {count}.",
        "hint": hint,
        "start": {"x": first["x"], "y": first["y"]},
        "goal": cell_json(goal),
        "facing": first["facing"],
        "walls": first["walls"],
        "collectibles": [],
        "starts": gardens,
        "max_commands": max(3, par + extra),
        "solution": solution,
        "par": par,
    }


def _trajectory_states(body: list[dict[str, Any]], start: model.Cell, facing: int, rounds: int) -> list[tuple[model.Cell, int]] | None:
    """Zustände (Feld, Blickrichtung) nach 0, 1, 2 … Durchläufen des Körpers ohne Hindernisse."""
    states: list[tuple[model.Cell, int]] = [(start, facing)]
    cell, face = start, facing
    for _ in range(rounds):
        for command in body:
            kind = command["kind"]
            if kind == "left":
                face = (face + 3) % 4
            elif kind == "right":
                face = (face + 1) % 4
            else:
                nxt = (cell[0] + model.VECTORS[face][0], cell[1] + model.VECTORS[face][1])
                if not model.in_bounds(nxt):
                    return None
                cell = nxt
        states.append((cell, face))
    return states


UNTIL_SLOTS: list[tuple[list[dict[str, Any]], int]] = [
    ([F], 2), ([F], 2), ([F, F, R], 2), ([F, F, L], 2), ([F, F, R], 2), ([F, F, L], 2),
    ([F, R, F, L], 2), ([F, L, F, R], 2), ([F], 3), ([F, R, F, L], 3), ([F, L, F, R], 3), ([F], 3),
]


def build_until_section(count: int = 12) -> dict[str, Any]:
    rng = random.Random(9090)
    found: list[dict[str, Any]] = []
    seen: set[str] = set()
    for slot in range(count):
        # Jede Körper-Form kommt höchstens zweimal vor; die letzten Aufgaben haben 3 Gärten.
        body, garden_count = UNTIL_SLOTS[slot % len(UNTIL_SLOTS)]
        body = list(body)
        for _attempt in range(40000):
            rounds = rng.choice([3, 4, 5, 6])
            start = (rng.randrange(model.GRID_SIZE), rng.randrange(model.GRID_SIZE))
            facing = rng.randrange(4)
            states = _trajectory_states(body, start, facing, rounds)
            if states is None:
                continue
            goal = states[-1][0]
            if goal in [state[0] for state in states[:-1]]:
                continue
            # Gärten: Zustände nach verschieden vielen Durchläufen (verschieden weit vom Ziel).
            picks = sorted(rng.sample(range(0, rounds - 1), min(garden_count, rounds - 1)))
            if len(picks) < garden_count:
                continue
            # Alle Felder entlang des Weges (auch innerhalb der Durchläufe) bleiben frei.
            visited = set()
            cell, face = start, facing
            visited.add(cell)
            for _ in range(rounds):
                for command in body:
                    if command["kind"] == "left":
                        face = (face + 3) % 4
                    elif command["kind"] == "right":
                        face = (face + 1) % 4
                    else:
                        cell = (cell[0] + model.VECTORS[face][0], cell[1] + model.VECTORS[face][1])
                        visited.add(cell)
            free = [(x, y) for x in range(model.GRID_SIZE) for y in range(model.GRID_SIZE) if (x, y) not in visited]
            rng.shuffle(free)
            walls = set(free[: rng.choice([3, 4, 5])])
            gardens = [_garden_json(states[pick][0], states[pick][1], walls, pick == picks[0]) for pick in picks]
            if len({(g["x"], g["y"], g["facing"]) for g in gardens}) != len(gardens):
                continue
            solution = [_until(body)]
            raw = {"start": {"x": gardens[0]["x"], "y": gardens[0]["y"]}, "goal": cell_json(goal), "facing": gardens[0]["facing"], "walls": gardens[0]["walls"], "starts": gardens}
            if not all(result["success"] for result in model.run_all(raw, solution)):
                continue
            limit = max(3, model.count_commands(solution) + 2)
            if model.solve_all(raw, limit, False) is not None:
                continue
            key = model.canonical(solution) + "|" + json.dumps(gardens, sort_keys=True)
            if key in seen:
                continue
            seen.add(key)
            found.append({"gardens": gardens, "goal": goal, "solution": solution, "rounds": rounds, "body": len(body)})
            break
        else:
            raise SystemExit(f"Keine „Bis zum Ziel“-Aufgabe für Platz {slot + 1} gefunden.")
    found.sort(key=lambda entry: (len(entry["gardens"]), entry["body"], entry["rounds"]))
    tasks: list[dict[str, Any]] = []
    for index, entry in enumerate(found, 1):
        gardens = len(entry["gardens"])
        tasks.append(_condition_task(
            f"code_k4_s09_t{index:02d}", index, count, entry["gardens"], entry["goal"], entry["solution"],
            f"Fill startet in {gardens} Gärten. Ein Programm soll ihn überall zum Ziel bringen.",
            "Lege „Bis Ziel“ in dein Programm. Alles darin wiederholt Fill, bis er am Limonadenglas ist.",
            f"Fill startet in {gardens} Gärten. Baue ein Programm mit dem Block Bis Ziel, das in jedem Garten ankommt.",
        ))
    return {
        "id": "code_k4_s09",
        "title": "Bis zum Ziel",
        "type": "code",
        "instruction": "Fill probiert mehrere Gärten. Wiederhole so lange, bis er am Ziel ist.",
        "level": 5,
        "mode": "loop",
        "hint": "Lege „Bis Ziel“ in dein Programm. Alles darin wiederholt Fill, bis er am Limonadenglas ist.",
        "loops": False,
        "until_goal": True,
        "tasks": tasks,
    }


def _wall_layout(rng: random.Random, keep: set[model.Cell], count: int) -> set[model.Cell]:
    free = [(x, y) for x in range(model.GRID_SIZE) for y in range(model.GRID_SIZE) if (x, y) not in keep]
    rng.shuffle(free)
    return set(free[:count])


IF_TEMPLATES: list[list[dict[str, Any]]] = [
    [_until([_if("path_ahead", [F], [R])])],
    [_until([_if("path_ahead", [F], [L])])],
    [_until([F, _if("bush_ahead", [R], [])])],
    [_until([_if("bush_ahead", [L], [F])])],
    [_until([_if("bush_ahead", [R], [F])])],
    [_until([F, _if("bush_ahead", [L], [])])],
]


# (Vorlage, Anzahl Gärten): erst 2 Gärten mit allen Vorlagen, dann 3 Gärten mit dem robusten Weg-Muster.
IF_SLOTS: list[tuple[int, int]] = [(0, 2), (1, 2), (2, 2), (3, 2), (4, 2), (5, 2), (0, 3), (1, 3), (0, 3), (1, 3), (0, 3), (1, 3)]


def build_if_section(count: int = 12) -> dict[str, Any]:
    rng = random.Random(7070)
    found: list[dict[str, Any]] = []
    seen: set[str] = set()
    for slot in range(count):
        template_index, garden_count = IF_SLOTS[slot % len(IF_SLOTS)]
        solution = IF_TEMPLATES[template_index]
        for _attempt in range(200000):
            start = (rng.randrange(model.GRID_SIZE), rng.randrange(model.GRID_SIZE))
            goal = (rng.randrange(model.GRID_SIZE), rng.randrange(model.GRID_SIZE))
            if start == goal or abs(start[0] - goal[0]) + abs(start[1] - goal[1]) < 3:
                continue
            facing = rng.randrange(4)
            layouts = [_wall_layout(rng, {start, goal}, rng.choice([5, 6, 7, 8])) for _ in range(garden_count)]
            gardens = [_garden_json(start, facing, layout, index == 0) for index, layout in enumerate(layouts)]
            raw = {"start": cell_json(start), "goal": cell_json(goal), "facing": model.FACING_NAMES[facing], "walls": gardens[0]["walls"], "starts": gardens}
            results = model.run_all(raw, solution)
            if not all(result["success"] for result in results):
                continue
            trails = [tuple(result["trail"]) for result in results]
            if len(set(trails)) != len(trails) or min(len(set(trail)) for trail in trails) < 5:
                continue
            # Die Bedingung muss wirklich nötig sein: ohne sie reicht das Limit nicht.
            limit = max(3, model.count_commands(solution) + 2)
            if model.solve_all(raw, limit, False) is not None:
                continue
            key = model.canonical(solution) + "|" + json.dumps(gardens, sort_keys=True)
            if key in seen:
                continue
            seen.add(key)
            found.append({"gardens": gardens, "goal": goal, "solution": solution, "steps": min(len(set(trail)) for trail in trails)})
            break
        else:
            raise SystemExit(f"Keine Wenn-Dann-Aufgabe für Platz {slot + 1} gefunden.")
    found.sort(key=lambda entry: (len(entry["gardens"]), model.count_commands(entry["solution"]), entry["steps"]))
    tasks: list[dict[str, Any]] = []
    for index, entry in enumerate(found, 1):
        gardens = len(entry["gardens"])
        tasks.append(_condition_task(
            f"code_k4_s10_t{index:02d}", index, count, entry["gardens"], entry["goal"], entry["solution"],
            f"In {gardens} Gärten stehen die Büsche woanders. Mit „Wenn“ findet Fill in jedem Garten ans Ziel.",
            "Der Wenn-Block fragt, was vor Fill ist. Tippe die Felder: Frage, dann und sonst.",
            f"In {gardens} Gärten stehen die Büsche anders. Baue ein Programm mit dem Wenn-Block, das überall ans Ziel kommt.",
        ))
    return {
        "id": "code_k4_s10",
        "title": "Wenn-Dann",
        "type": "code",
        "instruction": "Fill schaut vor sich und entscheidet: Wenn da ein Busch ist, dann … sonst …",
        "level": 5,
        "mode": "loop",
        "hint": "Der Wenn-Block fragt, was vor Fill ist. Tippe die Felder: Frage, dann und sonst.",
        "loops": False,
        "until_goal": True,
        "conditions": ["path_ahead", "bush_ahead"],
        "tasks": tasks,
    }


# ------------------------------------------------------------ Führerschein

FUEHRERSCHEIN = ROOT / "data" / "fuehrerscheine" / "code.json"
COUNT_WORDS = {4: "vier", 5: "fünf", 6: "sechs", 7: "sieben", 8: "acht", 9: "neun", 10: "zehn"}
NEW_MODULES: dict[int, list[dict[str, str]]] = {
    1: [{"section_id": "code_k1_s08", "title": "Pfeil-Wege", "description": "Mit Richtungspfeilen Wege um die Ecken bauen.", "icon": "path"}],
    2: [
        {"section_id": "code_k2_s07", "title": "Treppen-Muster", "description": "Muster aus mehreren Befehlen in einen Block packen.", "icon": "loop"},
        {"section_id": "code_k2_s08", "title": "Winter: Schlüssel & Schalter", "description": "Mit Schlüssel und Schalter durch den verschneiten Garten.", "icon": "river"},
    ],
    3: [
        {"section_id": "code_k3_s07", "title": "Schleifen-Muster", "description": "Zitronen sammeln und Muster wiederholen.", "icon": "puzzle"},
        {"section_id": "code_k3_s08", "title": "Winter: Eisfuchs", "description": "Dem Eisfuchs ausweichen und im richtigen Moment warten.", "icon": "target"},
    ],
    4: [
        {"section_id": "code_k4_s07", "title": "Muster-Meister", "description": "Lange Muster mit Hindernissen knapp programmieren.", "icon": "gear"},
        {"section_id": "code_k4_s08", "title": "Zaubersprüche", "description": "Einen eigenen Zauberspruch bauen und mehrfach aufrufen.", "icon": "star"},
        {"section_id": "code_k4_s09", "title": "Bis zum Ziel", "description": "Wiederholen, bis Fill am Ziel ist – in mehreren Gärten.", "icon": "loop"},
        {"section_id": "code_k4_s10", "title": "Wenn-Dann", "description": "Fill schaut vor sich und entscheidet: Wenn Busch, dann abbiegen.", "icon": "puzzle"},
        {"section_id": "code_k4_s11", "title": "Winter: Meisterweg", "description": "Schlüssel, Schalter und der Eisfuchs im verschneiten Garten.", "icon": "flag"},
    ],
}
MODULE_TEXT = {"code_k1_s01": "Mit Richtungspfeilen einen geraden Weg bauen."}


def build_fuehrerschein() -> str:
    data = json.loads(FUEHRERSCHEIN.read_text(encoding="utf-8"))
    for level in data["levels"]:
        grade = int(level["grade"])
        modules: list[dict[str, Any]] = level["modules"]
        known = {str(module["section_id"]) for module in modules}
        for module in NEW_MODULES.get(grade, []):
            if module["section_id"] not in known:
                modules.append(dict(module))
        for index, module in enumerate(modules):
            modules[index] = data_tools.rewrite_strings(module)
            if module["section_id"] in MODULE_TEXT:
                modules[index]["description"] = MODULE_TEXT[module["section_id"]]
        exam = level.get("exam")
        if isinstance(exam, dict) and "aus allen" in str(exam.get("description", "")):
            word = COUNT_WORDS.get(len(modules), str(len(modules)))
            head, _sep, _tail = str(exam["description"]).partition(" aus allen ")
            exam["description"] = f"{head} aus allen {word} Modulen."
        level["subtitle"] = data_tools.rewrite_text(str(level.get("subtitle", "")))
    return data_tools.canonical_json(data)


# ------------------------------------------------------------ Dateien

def build_file(grade: int, regenerate: bool = False) -> str:
    path = LESSONS / f"code_k{grade}.json"
    data = json.loads(path.read_text(encoding="utf-8"))
    sections: list[dict[str, Any]] = data["sections"]
    by_id = {str(section.get("id", "")): index for index, section in enumerate(sections)}

    wanted: dict[str, Any] = {}
    if grade == 1:
        wanted["code_k1_s08"] = build_arrow_paths
    if grade in (2, 3, 4):
        wanted[f"code_k{grade}_s07"] = lambda grade=grade: build_pattern_section(grade)
    if grade in (2, 3):
        wanted[f"code_k{grade}_s08"] = lambda grade=grade: code_winter.build_winter_section(f"code_k{grade}_s08")
    if grade == 4:
        wanted["code_k4_s11"] = lambda: code_winter.build_winter_section("code_k4_s11")
    if grade == 4:
        wanted["code_k4_s08"] = build_function_section
        wanted["code_k4_s09"] = build_until_section
        wanted["code_k4_s10"] = build_if_section
    new_sections: dict[str, Any] = {}
    for section_id, builder in wanted.items():
        if section_id in by_id and not regenerate:
            new_sections[section_id] = sections[by_id[section_id]]
            continue
        section = builder()
        new_sections[section_id] = section
        if section_id in by_id:
            sections[by_id[section_id]] = section
        else:
            by_id[section_id] = len(sections)
            sections.append(section)

    for index, section in enumerate(sections):
        section_id = str(section.get("id", ""))
        if section_id in SPECIAL_SECTIONS:
            for task in section.get("tasks", []):
                data_tools.decorate_special_task(task)
            data_tools.decorate_section(section)
            continue
        if section_id not in new_sections:
            sections[index] = section = data_tools.rewrite_strings(section)
            if section_id == "code_k1_s01":
                convert_arrows_section(section)
            elif section_id in ("code_k1_s02", "code_k1_s03") and loops_unneeded(section):
                section["loops"] = False
            for task in section.get("tasks", []):
                decorate_task(task, section)
        data_tools.decorate_section(section)
    return data_tools.canonical_json(data)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--regenerate", action="store_true", help="neue Abschnitte (Pfeile, Muster, Zaubersprüche) neu suchen")
    args = parser.parse_args()
    exit_code = 0
    for grade in range(0, 5):
        path = LESSONS / f"code_k{grade}.json"
        content = build_file(grade, args.regenerate)
        if args.check:
            if path.read_text(encoding="utf-8") != content:
                print(f"FEHLER: {path.relative_to(ROOT)} ist nicht aktuell (python3 tools/generate_code_content.py).")
                exit_code = 1
        else:
            path.write_text(content, encoding="utf-8")
            print(f"geschrieben: {path.relative_to(ROOT)}")
    fuehrerschein = build_fuehrerschein()
    if args.check:
        if FUEHRERSCHEIN.read_text(encoding="utf-8") != fuehrerschein:
            print(f"FEHLER: {FUEHRERSCHEIN.relative_to(ROOT)} ist nicht aktuell (python3 tools/generate_code_content.py).")
            exit_code = 1
    else:
        FUEHRERSCHEIN.write_text(fuehrerschein, encoding="utf-8")
        print(f"geschrieben: {FUEHRERSCHEIN.relative_to(ROOT)}")
    if args.check and exit_code == 0:
        print("OK: FillCode-Inhalte sind aktuell.")
    return exit_code


if __name__ == "__main__":
    sys.exit(main())
