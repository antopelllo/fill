#!/usr/bin/env python3
"""Erzeugt die neuen Programmier-Abschnitte mit Wasser, Eis und Sprungstein.

Die Aufgaben werden deterministisch aufgebaut und mit einem kleinen Simulator
geprüft. Jede Aufgabe enthält eine explizite Lösung; der Validator und die
GDScript-Tests können damit dieselben Regeln prüfen.

Aufruf:
    python3 tools/generate_code_specials.py
    python3 tools/generate_code_specials.py --check
"""
from __future__ import annotations

import argparse
import json
import sys
from collections import deque
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import code_content_data as content_data  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
CODE_K0 = ROOT / "data" / "lessons" / "code_k0.json"
CODE_K1 = ROOT / "data" / "lessons" / "code_k1.json"
GRID = 5
FACINGS = ["east", "south", "west", "north"]
FACING_VECTORS = [(1, 0), (0, 1), (-1, 0), (0, -1)]


def cell(value) -> tuple[int, int]:
    return (int(value[0]), int(value[1]))


def in_bounds(pos: tuple[int, int]) -> bool:
    return 0 <= pos[0] < GRID and 0 <= pos[1] < GRID


def walkable(pos, walls, water, ice):
    return in_bounds(pos) and pos not in walls and (pos not in water or pos in ice)


def placeable_jump(pos, player, goal, walls, water, ice, jump, collectibles):
    if not walkable(pos, walls, water, ice) or pos == player or pos == goal:
        return False
    return pos not in ice and pos not in jump and pos not in collectibles


def compute_move(pos, direction, goal, walls, water, ice, jump):
    nxt = (pos[0] + direction[0], pos[1] + direction[1])
    if not in_bounds(nxt):
        return None, "rand"
    if nxt in walls:
        return None, "mauer"
    if nxt in water and nxt not in ice:
        return None, "wasser"
    if nxt in jump:
        landing = (nxt[0] + 2 * direction[0], nxt[1] + 2 * direction[1])
        if not walkable(landing, walls, water, ice):
            return None, "kein_landeplatz"
        return [nxt, landing], "jump"
    if nxt in ice:
        path = [nxt]
        current = nxt
        guard = 0
        while current in ice and guard < 64:
            further = (current[0] + direction[0], current[1] + direction[1])
            if not walkable(further, walls, water, ice):
                break
            current = further
            path.append(current)
            if current == goal or current not in ice:
                break
            guard += 1
        return path, "slide"
    return [nxt], "walk"


def bfs(start, goal, blocked):
    if start == goal:
        return []
    queue = deque([start])
    previous = {start: start}
    while queue:
        current = queue.popleft()
        for direction in FACING_VECTORS:
            nxt = (current[0] + direction[0], current[1] + direction[1])
            if not in_bounds(nxt) or nxt in blocked or nxt in previous:
                continue
            previous[nxt] = current
            if nxt == goal:
                path = []
                cursor = nxt
                while cursor != start:
                    path.append(cursor)
                    cursor = previous[cursor]
                path.reverse()
                return path
            queue.append(nxt)
    return None


def simulate_tap(start, goal, facing, walls, water, ice, jump, inventory, collectibles, actions):
    pos = start
    water = set(water)
    ice = set(ice)
    jump = set(jump)
    inv = dict(inventory)
    for action in actions:
        kind = str(action.get("action", ""))
        if kind == "move":
            target = cell(action.get("to", (-1, -1)))
            if abs(target[0] - pos[0]) + abs(target[1] - pos[1]) != 1:
                return False, "move not adjacent"
            direction = (target[0] - pos[0], target[1] - pos[1])
            path, reason = compute_move(pos, direction, goal, walls, water, ice, jump)
            if path is None:
                return False, "move blocked: " + reason
            for step in path:
                if step in collectibles:
                    collectibles.discard(step)
            pos = path[-1]
        elif kind == "place_ice":
            target = cell(action.get("at", (-1, -1)))
            if abs(target[0] - pos[0]) + abs(target[1] - pos[1]) != 1:
                return False, "ice not adjacent"
            if target not in water or target in ice:
                return False, "ice target is not water"
            if inv.get("ice", 0) <= 0:
                return False, "no ice left"
            water.discard(target)
            ice.add(target)
            inv["ice"] -= 1
        elif kind == "place_jump":
            target = cell(action.get("at", (-1, -1)))
            if abs(target[0] - pos[0]) + abs(target[1] - pos[1]) != 1:
                return False, "jump not adjacent"
            if not placeable_jump(target, pos, goal, walls, water, ice, jump, collectibles):
                return False, "jump target invalid"
            if inv.get("jump", 0) <= 0:
                return False, "no jump left"
            jump.add(target)
            inv["jump"] -= 1
        else:
            return False, "unknown tap action " + kind
    return pos == goal and not collectibles, "end"


def simulate_code(start, goal, facing_name, walls, water, ice, jump, inventory, collectibles, commands, limit):
    pos = start
    facing = FACINGS.index(facing_name)
    water = set(water)
    ice = set(ice)
    jump = set(jump)
    inv = dict(inventory)
    if len(commands) > limit:
        return False, "too many commands"
    for command in commands:
        kind = str(command.get("kind", ""))
        repeat = max(1, min(4, int(command.get("repeat", 1))))
        for _ in range(repeat):
            if kind == "forward":
                path, reason = compute_move(pos, FACING_VECTORS[facing], goal, walls, water, ice, jump)
                if path is None:
                    return False, "forward blocked: " + reason
                for step in path:
                    if step in collectibles:
                        collectibles.discard(step)
                pos = path[-1]
            elif kind == "left":
                facing = (facing - 1) % 4
            elif kind == "right":
                facing = (facing + 1) % 4
            elif kind == "place_jump":
                target = (pos[0] + FACING_VECTORS[facing][0], pos[1] + FACING_VECTORS[facing][1])
                if inv.get("jump", 0) <= 0:
                    return False, "no jump left"
                if not placeable_jump(target, pos, goal, walls, water, ice, jump, collectibles):
                    return False, "jump target invalid"
                jump.add(target)
                inv["jump"] -= 1
            elif kind == "place_ice":
                target = (pos[0] + FACING_VECTORS[facing][0], pos[1] + FACING_VECTORS[facing][1])
                if inv.get("ice", 0) <= 0:
                    return False, "no ice left"
                if target not in water or target in ice:
                    return False, "ice target is not water"
                water.discard(target)
                ice.add(target)
                inv["ice"] -= 1
            else:
                return False, "unknown command " + kind
    return pos == goal and not collectibles, "end"


# ---------------------------------------------------------------- Aufgaben

def make_tap_river_tasks():
    specs = [
        ((0, 2), (4, 2), 2, [], 2),
        ((0, 0), (4, 4), 2, [], 2),
        ((1, 1), (4, 3), 2, [], 2),
        ((0, 4), (4, 0), 2, [(0, 1)], 3),
        ((0, 2), (4, 2), 3, [], 2),
        ((1, 0), (4, 4), 3, [(1, 2)], 3),
        ((0, 3), (4, 3), 2, [(0, 1)], 2),
        ((2, 0), (4, 4), 3, [], 3),
        ((1, 4), (4, 0), 3, [(1, 1)], 3),
        ((0, 0), (4, 2), 2, [(0, 4)], 3),
    ]
    tasks = []
    for index, (start, goal, river_x, walls, level) in enumerate(specs, 1):
        water = [(river_x, y) for y in range(GRID)]
        walls_set = set(walls)
        solution = None
        for crossing_y in range(GRID):
            bank = (river_x - 1, crossing_y)
            far = (river_x + 1, crossing_y)
            if bank in walls_set or far in walls_set or bank in water or far in water:
                continue
            path1 = bfs(start, bank, walls_set | set(water))
            path2 = bfs(far, goal, walls_set | set(water))
            if path1 is None or path2 is None:
                continue
            actions = [{"action": "move", "to": list(pos)} for pos in path1]
            actions.append({"action": "place_ice", "at": [river_x, crossing_y]})
            actions.append({"action": "move", "to": [river_x, crossing_y]})
            actions += [{"action": "move", "to": list(pos)} for pos in path2]
            ok, _ = simulate_tap(start, goal, "east", walls_set, set(water), set(), set(), {"ice": 1, "jump": 0}, set(), actions)
            if ok:
                solution = actions
                break
        if solution is None:
            raise SystemExit(f"tap river task {index} has no solution")
        tasks.append({
            "id": f"code_k0_s02_t{index:02d}",
            "type": "code",
            "mode": "tap_path",
            "level": level,
            "prompt": "Überquere den Fluss zum Ziel.",
            "spoken": "Überquere den Fluss zum Ziel.",
            "hint": "Laufe zur Flussbank, wähle unten den Eisstein und tippe auf das Wasser.",
            "start": list(start),
            "goal": list(goal),
            "facing": "east",
            "walls": [list(w) for w in walls],
            "water": [list(w) for w in water],
            "ice": [],
            "jump": [],
            "inventory": {"ice": 1, "jump": 0},
            "solution": solution,
        })
    return tasks


def make_tap_wide_river_tasks():
    specs = [
        ((0, 2), (4, 2), [], 3),
        ((0, 0), (4, 4), [], 3),
        ((1, 1), (4, 3), [(1, 2)], 3),
        ((0, 4), (4, 0), [(0, 1)], 4),
        ((0, 2), (4, 4), [], 3),
        ((0, 0), (4, 3), [], 4),
        ((0, 3), (4, 1), [(0, 0)], 4),
        ((1, 4), (4, 0), [], 4),
        ((0, 1), (4, 4), [(0, 4)], 4),
        ((0, 2), (4, 4), [], 3),
    ]
    tasks = []
    for index, (start, goal, walls, level) in enumerate(specs, 1):
        water = [(2, y) for y in range(GRID)] + [(3, y) for y in range(GRID)]
        walls_set = set(walls)
        solution = None
        for crossing_y in range(GRID):
            bank = (1, crossing_y)
            far = (4, crossing_y)
            if bank in walls_set or far in walls_set:
                continue
            path1 = bfs(start, bank, walls_set | set(water))
            path2 = bfs(far, goal, walls_set | set(water))
            if path1 is None or path2 is None:
                continue
            actions = [{"action": "move", "to": list(pos)} for pos in path1]
            actions.append({"action": "place_ice", "at": [2, crossing_y]})
            actions.append({"action": "move", "to": [2, crossing_y]})
            actions.append({"action": "place_ice", "at": [3, crossing_y]})
            actions.append({"action": "move", "to": [3, crossing_y]})
            actions += [{"action": "move", "to": list(pos)} for pos in path2]
            ok, _ = simulate_tap(start, goal, "east", walls_set, set(water), set(), set(), {"ice": 2, "jump": 0}, set(), actions)
            if ok:
                solution = actions
                break
        if solution is None:
            raise SystemExit(f"tap wide river task {index} has no solution")
        tasks.append({
            "id": f"code_k0_s03_t{index:02d}",
            "type": "code",
            "mode": "tap_path",
            "level": level,
            "prompt": "Überquere den breiten Fluss.",
            "spoken": "Überquere den breiten Fluss.",
            "hint": "Du brauchst zwei Eissteine: einen für jede Wasserreihe.",
            "start": list(start),
            "goal": list(goal),
            "facing": "east",
            "walls": [list(w) for w in walls],
            "water": [list(w) for w in water],
            "ice": [],
            "jump": [],
            "inventory": {"ice": 2, "jump": 0},
            "solution": solution,
        })
    return tasks


def make_tap_jump_tasks():
    specs = [
        ((0, 2), (4, 2), 2, [], 2),
        ((0, 0), (4, 4), 2, [], 3),
        ((1, 1), (4, 3), 2, [(1, 3)], 3),
        ((0, 4), (4, 0), 2, [(0, 1)], 3),
        ((0, 2), (4, 2), 3, [], 3),
        ((1, 0), (4, 4), 3, [(0, 1)], 4),
        ((0, 3), (4, 3), 2, [(0, 1)], 3),
        ((0, 0), (4, 2), 3, [], 3),
        ((1, 4), (4, 0), 3, [(0, 2)], 4),
        ((0, 1), (4, 4), 2, [(0, 4)], 4),
    ]
    tasks = []
    for index, (start, goal, river_x, walls, level) in enumerate(specs, 1):
        water = [(river_x, y) for y in range(GRID)]
        walls_set = set(walls)
        solution = None
        for crossing_y in range(GRID):
            jump_cell = (river_x - 1, crossing_y)
            launch = (river_x - 2, crossing_y)
            landing = (river_x + 1, crossing_y)
            if any(pos in walls_set or pos in water for pos in (jump_cell, launch, landing)):
                continue
            path1 = bfs(start, launch, walls_set | set(water))
            path2 = bfs(landing, goal, walls_set | set(water))
            if path1 is None or path2 is None:
                continue
            actions = [{"action": "move", "to": list(pos)} for pos in path1]
            actions.append({"action": "place_jump", "at": list(jump_cell)})
            actions.append({"action": "move", "to": list(jump_cell)})
            actions += [{"action": "move", "to": list(pos)} for pos in path2]
            ok, _ = simulate_tap(start, goal, "east", walls_set, set(water), set(), set(), {"ice": 0, "jump": 1}, set(), actions)
            if ok:
                solution = actions
                break
        if solution is None:
            raise SystemExit(f"tap jump task {index} has no solution")
        tasks.append({
            "id": f"code_k0_s04_t{index:02d}",
            "type": "code",
            "mode": "tap_path",
            "level": level,
            "prompt": "Spring über den Fluss.",
            "spoken": "Spring über den Fluss.",
            "hint": "Lege den Sprungstein auf das Feld vor Fill und tippe ihn dann an.",
            "start": list(start),
            "goal": list(goal),
            "facing": "east",
            "walls": [list(w) for w in walls],
            "water": [list(w) for w in water],
            "ice": [],
            "jump": [],
            "inventory": {"ice": 0, "jump": 1},
            "solution": solution,
        })
    return tasks


def make_code_river_tasks():
    specs = [
        # start, goal, facing, river columns, program, max_commands, inventory
        ((0, 0), (4, 0), "east", [(2, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 1), (4, 1), "east", [(2, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 3), (4, 3), "east", [(2, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 4), (4, 4), "east", [(2, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 1), (4, 1), "east", [(3, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 3), (4, 3), "east", [(3, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}
        ], 8, 1),
        ((0, 2), (4, 4), "east", [(2, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "right"},
            {"kind": "forward"}, {"kind": "forward"}, {"kind": "left"}, {"kind": "forward"}
        ], 10, 1),
        ((0, 4), (4, 0), "east", [(2, y) for y in range(GRID)], [
            {"kind": "left"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"},
            {"kind": "forward"}, {"kind": "right"}, {"kind": "forward"}, {"kind": "place_ice"},
            {"kind": "forward"}, {"kind": "forward"}
        ], 12, 1),
        ((0, 2), (4, 2), "east", [(2, y) for y in range(GRID)] + [(3, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"},
            {"kind": "place_ice"}, {"kind": "forward"}
        ], 10, 2),
        ((0, 0), (4, 4), "east", [(2, y) for y in range(GRID)] + [(3, y) for y in range(GRID)], [
            {"kind": "forward"}, {"kind": "place_ice"}, {"kind": "forward"},
            {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "right"},
            {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}, {"kind": "forward"}
        ], 12, 2),
    ]
    tasks = []
    for index, (start, goal, facing, water, program, limit, ice_count) in enumerate(specs, 1):
        water_set = set(water)
        collectibles = set()
        ok, reason = simulate_code(
            start, goal, facing, set(), water_set, set(), set(),
            {"ice": ice_count, "jump": 0}, collectibles, program, limit,
        )
        if not ok:
            raise SystemExit(f"code river task {index} has no solution: {reason}")
        tasks.append({
            "id": f"code_k1_s07_t{index:02d}",
            "type": "code",
            "mode": "move",
            "level": 3,
            "prompt": "Bringe Fill über den Fluss zum Ziel.",
            "spoken": "Bringe Fill über den Fluss zum Ziel.",
            "hint": "Laufe zur Bank, lege den Eisstein ab und gehe dann über das Eis.",
            "start": list(start),
            "goal": list(goal),
            "facing": facing,
            "walls": [],
            "water": [list(w) for w in water],
            "ice": [],
            "jump": [],
            "inventory": {"ice": ice_count, "jump": 0},
            "max_commands": limit,
            "solution": program,
        })
    return tasks


def build_sections():
    return {
        "code_k0_s02": {
            "id": "code_k0_s02",
            "title": "Der Fluss",
            "type": "code",
            "level": 2,
            "ordered": True,
            "tasks": make_tap_river_tasks(),
        },
        "code_k0_s03": {
            "id": "code_k0_s03",
            "title": "Der breite Fluss",
            "type": "code",
            "level": 3,
            "ordered": True,
            "tasks": make_tap_wide_river_tasks(),
        },
        "code_k0_s04": {
            "id": "code_k0_s04",
            "title": "Sprung über den Fluss",
            "type": "code",
            "level": 3,
            "ordered": True,
            "tasks": make_tap_jump_tasks(),
        },
        "code_k1_s07": {
            "id": "code_k1_s07",
            "title": "Der Fluss",
            "type": "code",
            "level": 3,
            "ordered": True,
            "tasks": make_code_river_tasks(),
        },
    }


def apply_sections(path: Path, sections: dict[str, dict]):
    data = json.loads(path.read_text(encoding="utf-8"))
    existing = data.get("sections", [])
    by_id = {str(section.get("id", "")): index for index, section in enumerate(existing) if isinstance(section, dict)}
    for section_id, section in sections.items():
        for task in section.get("tasks", []):
            content_data.decorate_special_task(task)
        content_data.decorate_section(section)
        if section_id in by_id:
            existing[by_id[section_id]] = section
        else:
            existing.append(section)
    data["sections"] = existing
    return json.dumps(data, ensure_ascii=False, indent=2) + "\n"


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    sections = build_sections()
    k0_content = apply_sections(CODE_K0, {
        "code_k0_s02": sections["code_k0_s02"],
        "code_k0_s03": sections["code_k0_s03"],
        "code_k0_s04": sections["code_k0_s04"],
    })
    k1_content = apply_sections(CODE_K1, {"code_k1_s07": sections["code_k1_s07"]})
    if args.check:
        if CODE_K0.read_text(encoding="utf-8") != k0_content:
            raise SystemExit("FEHLER: code_k0.json ist nicht aktuell.")
        if CODE_K1.read_text(encoding="utf-8") != k1_content:
            raise SystemExit("FEHLER: code_k1.json ist nicht aktuell.")
        print("OK: Spezialstein-Abschnitte sind aktuell.")
        return
    CODE_K0.write_text(k0_content, encoding="utf-8")
    CODE_K1.write_text(k1_content, encoding="utf-8")
    print("OK: Spezialstein-Abschnitte geschrieben.")


if __name__ == "__main__":
    main()
