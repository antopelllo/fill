#!/usr/bin/env python3
"""Python-Spiegel der FillCode-Regeln (`CodeSimulator.gd`).

Wird vom Validator (`validate_lessons.py`), vom Inhalts-Generator
(`generate_code_content.py`) und vom Spezialstein-Generator genutzt. Die Regeln
müssen mit `src/subjects/fill_code/CodeSimulator.gd` übereinstimmen; der
GDScript-Test `check_code_simulator.gd` vergleicht gespeicherte `par`-Werte mit
dem GDScript-Löser.

Ein Programm ist eine Liste von Befehlen:
  {"kind": "forward"|"left"|"right"|"place_jump"|"place_ice"}
  {"kind": "go", "dir": "east"|"south"|"west"|"north"}
  {"kind": "call"}
  {"kind": "repeat", "times": 2..5, "body": [Befehl, ...]}
  {"kind": "until_goal", "body": [Befehl, ...]}            (wiederhole bis zum Ziel)
  {"kind": "if", "cond": BEDINGUNG, "then": [Befehl], "else": [Befehl]}
Bedingungen: path_ahead, bush_ahead, water_ahead, lemon_ahead.
  {"kind": "wait"}                                         (Warten, nur mit Eisfuchs)
Winter-Welt: `keys`/`doors` (ein Schlüssel öffnet alle Türen), `switches`/`bridges`
(ein Schalter lässt alle Brücken erscheinen) und der Eisfuchs `fox_path` (zyklische
Liste benachbarter Felder; nach jedem Bewegungs- oder Warten-Befehl von Fill zieht
er ein Feld weiter; gleiches Feld oder Tausch = Zusammenstoß). Ein `if` ist ein
Blatt (kein Schleifen-Inhalt, Zweige nur mit Einzelbefehlen) und darf im
Hauptprogramm oder in einer Schleife stehen. Aufgaben können mit `starts`
mehrere Gärten haben; das Programm muss für alle funktionieren.
Das Altformat `"repeat": n` an einem Einzelbefehl wird in einen Block umgewandelt.
"""
from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any

GRID_SIZE = 5
FACING_NAMES = ["east", "south", "west", "north"]
VECTORS = [(1, 0), (0, 1), (-1, 0), (0, -1)]
MIN_TIMES = 2
MAX_TIMES = 5
BASIC_KINDS = ("forward", "left", "right")
WAIT_KIND = "wait"
PLACE_KINDS = ("place_jump", "place_ice")
MAX_BODY = 3
CONDITIONS = ("path_ahead", "bush_ahead", "water_ahead", "lemon_ahead")
LOOP_KINDS = ("repeat", "until_goal")
MAX_UNTIL = 40
VARIANT_KEYS = ("facing", "goal", "walls", "collectibles", "water", "ice", "jump", "inventory", "keys", "doors", "switches", "bridges", "fox_path")

Cell = tuple[int, int]


@dataclass
class CodeTask:
    start: Cell
    goal: Cell
    facing: int = 0
    walls: set[Cell] = field(default_factory=set)
    water: set[Cell] = field(default_factory=set)
    ice: set[Cell] = field(default_factory=set)
    jump: set[Cell] = field(default_factory=set)
    collectibles: set[Cell] = field(default_factory=set)
    inventory: dict[str, int] = field(default_factory=lambda: {"jump": 0, "ice": 0})
    function: list[dict[str, Any]] = field(default_factory=list)
    keys: set[Cell] = field(default_factory=set)
    doors: set[Cell] = field(default_factory=set)
    switches: set[Cell] = field(default_factory=set)
    bridges: set[Cell] = field(default_factory=set)
    fox_path: list[Cell] = field(default_factory=list)

    def has_winter(self) -> bool:
        return bool(self.keys or self.doors or self.switches or self.bridges or self.fox_path)

    def has_specials(self) -> bool:
        return bool(self.water or self.ice or self.jump or self.inventory.get("jump") or self.inventory.get("ice") or self.has_winter())


# ------------------------------------------------------------ Normalisieren

def _as_int(value: Any, default: int = 1) -> int:
    try:
        return int(value)
    except (TypeError, ValueError):
        return default


def normalize_command(raw: Any) -> dict[str, Any] | None:
    if not isinstance(raw, dict):
        return None
    kind = str(raw.get("kind", "")).lower()
    if kind in LOOP_KINDS:
        times = max(1, min(9, _as_int(raw.get("times", MIN_TIMES), MIN_TIMES)))
        body: list[dict[str, Any]] = []
        raw_body = raw.get("body", [])
        if isinstance(raw_body, list):
            for inner in raw_body:
                command = normalize_command(inner)
                if command is None or command["kind"] in (*LOOP_KINDS, "call"):
                    continue
                body.append(command)
        if kind == "until_goal":
            return {"kind": "until_goal", "body": body}
        return {"kind": "repeat", "times": times, "body": body}
    if kind == "if":
        cond = str(raw.get("cond", "")).lower()
        if cond not in CONDITIONS:
            return None
        return {"kind": "if", "cond": cond, "then": _normalize_branch(raw.get("then")), "else": _normalize_branch(raw.get("else"))}
    if kind == "go":
        direction = str(raw.get("dir", "east")).lower()
        if direction not in FACING_NAMES:
            return None
        return _with_legacy_repeat({"kind": "go", "dir": direction}, raw)
    if kind in BASIC_KINDS or kind in PLACE_KINDS:
        return _with_legacy_repeat({"kind": kind}, raw)
    if kind == WAIT_KIND:
        return {"kind": WAIT_KIND}
    if kind == "call":
        return {"kind": "call"}
    return None


def _normalize_branch(raw: Any) -> list[dict[str, Any]]:
    """Zweig eines `if`: nur Einzelbefehle (keine Schleifen, kein Aufruf, kein `if`)."""
    branch: list[dict[str, Any]] = []
    if isinstance(raw, list):
        for inner in raw:
            command = normalize_command(inner)
            if command is None or command["kind"] in (*LOOP_KINDS, "call", "if"):
                continue
            branch.append(command)
    return branch


def _with_legacy_repeat(command: dict[str, Any], raw: dict[str, Any]) -> dict[str, Any]:
    repeat = max(1, min(9, _as_int(raw.get("repeat", 1), 1)))
    if repeat <= 1:
        return command
    return {"kind": "repeat", "times": repeat, "body": [command]}


def normalize_program(raw: Any) -> list[dict[str, Any]]:
    result: list[dict[str, Any]] = []
    if not isinstance(raw, list):
        return result
    for item in raw:
        command = normalize_command(item)
        if command is not None:
            result.append(command)
    return result


def count_commands(program: list[dict[str, Any]]) -> int:
    total = 0
    for command in program:
        kind = command.get("kind")
        if kind in LOOP_KINDS:
            total += count_commands(command.get("body", []))
        elif kind == "if":
            total += max(1, len(command.get("then", [])) + len(command.get("else", [])))
        else:
            total += 1
    return total


def has_empty_repeat(program: list[dict[str, Any]]) -> bool:
    return any(command.get("kind") in LOOP_KINDS and not command.get("body") for command in program)


def has_empty_if(program: list[dict[str, Any]]) -> bool:
    for command in program:
        if command.get("kind") == "if" and not command.get("then") and not command.get("else"):
            return True
        if command.get("kind") in LOOP_KINDS and has_empty_if(command.get("body", [])):
            return True
    return False


def contains_repeat(program: list[dict[str, Any]]) -> bool:
    return any(command.get("kind") == "repeat" for command in program)


def contains_condition(program: list[dict[str, Any]]) -> bool:
    """Enthält das Programm `until_goal` oder `if` (auch verschachtelt)?"""
    for command in program:
        kind = command.get("kind")
        if kind in ("until_goal", "if"):
            return True
        if kind == "repeat" and contains_condition(command.get("body", [])):
            return True
    return False


def canonical(program: list[dict[str, Any]]) -> str:
    """Stabile Textform (für Vergleiche von Programmen)."""
    parts: list[str] = []
    for command in program:
        kind = command.get("kind")
        if kind == "repeat":
            parts.append(f"repeat{command.get('times')}[{canonical(command.get('body', []))}]")
        elif kind == "until_goal":
            parts.append(f"until[{canonical(command.get('body', []))}]")
        elif kind == "if":
            parts.append(f"if:{command.get('cond')}[{canonical(command.get('then', []))}|{canonical(command.get('else', []))}]")
        elif kind == "go":
            parts.append(f"go:{command.get('dir')}")
        else:
            parts.append(str(kind))
    return ",".join(parts)


# ------------------------------------------------------------ Regeln

def in_bounds(cell: Cell) -> bool:
    return 0 <= cell[0] < GRID_SIZE and 0 <= cell[1] < GRID_SIZE


class _Runtime:
    def __init__(self, task: CodeTask) -> None:
        self.task = task
        self.water = set(task.water)
        self.ice = set(task.ice)
        self.jump = set(task.jump)
        self.remaining = set(task.collectibles)
        self.remaining.discard(task.start)
        self.remaining.discard(task.goal)
        self.inventory = dict(task.inventory)
        self.cell = task.start
        self.facing = task.facing
        self.crashed = False
        self.reason = ""
        self.steps = 0
        self.trail: list[Cell] = [task.start]
        self.has_key = False
        self.switched = False
        self.fox_index = 0
        self.remaining_keys = set(task.keys)

    def fox_cell(self) -> Cell | None:
        path = self.task.fox_path
        return path[self.fox_index % len(path)] if path else None

    def door_blocked(self, cell: Cell) -> bool:
        return cell in self.task.doors and not self.has_key

    def bridge_blocked(self, cell: Cell) -> bool:
        return cell in self.task.bridges and not self.switched

    def walkable(self, cell: Cell) -> bool:
        return (
            in_bounds(cell)
            and cell not in self.task.walls
            and not (cell in self.water and cell not in self.ice)
            and not self.door_blocked(cell)
            and not self.bridge_blocked(cell)
        )

    def placeable_jump(self, cell: Cell) -> bool:
        if not self.walkable(cell) or cell == self.cell or cell == self.task.goal:
            return False
        return not (cell in self.ice or cell in self.jump or cell in self.task.collectibles)

    def compute_move(self, direction: Cell) -> tuple[list[Cell] | None, str, str]:
        nxt = (self.cell[0] + direction[0], self.cell[1] + direction[1])
        if not in_bounds(nxt):
            return None, "rand", "walk"
        if nxt in self.task.walls:
            return None, "mauer", "walk"
        if self.door_blocked(nxt):
            return None, "tuer", "walk"
        if self.bridge_blocked(nxt):
            return None, "bruecke", "walk"
        if nxt in self.water and nxt not in self.ice:
            return None, "wasser", "walk"
        if nxt in self.jump:
            landing = (nxt[0] + 2 * direction[0], nxt[1] + 2 * direction[1])
            if not self.walkable(landing):
                return None, "kein_landeplatz", "jump"
            return [nxt, landing], "", "jump"
        if nxt in self.ice:
            path = [nxt]
            current = nxt
            guard = 0
            while current in self.ice and guard < 64:
                further = (current[0] + direction[0], current[1] + direction[1])
                if not self.walkable(further):
                    break
                current = further
                path.append(current)
                if current == self.task.goal or current not in self.ice:
                    break
                guard += 1
            return path, "", "slide"
        return [nxt], "", "walk"

    def crash(self, reason: str) -> None:
        self.crashed = True
        self.reason = reason

    def check(self, cond: str) -> bool:
        direction = VECTORS[self.facing]
        nxt = (self.cell[0] + direction[0], self.cell[1] + direction[1])
        if cond == "path_ahead":
            return self.walkable(nxt)
        if cond == "bush_ahead":
            return in_bounds(nxt) and nxt in self.task.walls
        if cond == "water_ahead":
            return in_bounds(nxt) and nxt in self.water and nxt not in self.ice
        if cond == "lemon_ahead":
            return nxt in self.remaining
        return False

    def forward(self) -> None:
        path, reason, _kind = self.compute_move(VECTORS[self.facing])
        if path is None:
            self.crash(reason)
            return
        for step in path:
            self.remaining.discard(step)
            self.trail.append(step)
            if step in self.remaining_keys:
                self.remaining_keys.discard(step)
                self.has_key = True
            if step in self.task.switches:
                self.switched = True
        self.cell = path[-1]

    def advance_fox(self, before: Cell) -> None:
        """Der Eisfuchs zieht ein Feld weiter; gleiches Feld oder Tausch ist ein Zusammenstoß."""
        path = self.task.fox_path
        if not path or self.crashed:
            return
        old = self.fox_cell()
        self.fox_index = (self.fox_index + 1) % len(path)
        new = self.fox_cell()
        if new == self.cell or (self.cell == old and new == before):
            self.crash("fuchs")

    def execute(self, program: list[dict[str, Any]], scope: str) -> None:
        for command in program:
            if self.crashed:
                return
            kind = command.get("kind")
            if kind == "repeat":
                for _ in range(max(1, min(9, int(command.get("times", MIN_TIMES))))):
                    if self.crashed:
                        return
                    self.execute(command.get("body", []), scope)
            elif kind == "until_goal":
                rounds = 0
                while self.cell != self.task.goal:
                    if self.crashed:
                        return
                    rounds += 1
                    if rounds > MAX_UNTIL:
                        self.crash("im_kreis")
                        return
                    self.execute(command.get("body", []), scope)
            elif kind == "if":
                taken = command.get("then", []) if self.check(str(command.get("cond", ""))) else command.get("else", [])
                self.execute(taken, scope)
            elif kind == "call":
                if scope != "main" or not self.task.function:
                    self.crash("kein_unterprogramm")
                    return
                self.execute(self.task.function, "fn")
            else:
                self.single(command)

    def single(self, command: dict[str, Any]) -> None:
        kind = command.get("kind")
        before = self.cell
        self.steps += 1
        self.single_inner(command, kind)
        if kind in ("forward", "go", WAIT_KIND):
            self.advance_fox(before)

    def single_inner(self, command: dict[str, Any], kind: Any) -> None:
        if kind == WAIT_KIND:
            if not self.task.fox_path:
                self.crash("kein_fuchs")
            return
        if kind == "left":
            self.facing = (self.facing + 3) % 4
        elif kind == "right":
            self.facing = (self.facing + 1) % 4
        elif kind == "go":
            self.facing = FACING_NAMES.index(str(command.get("dir", "east")))
            self.forward()
        elif kind == "forward":
            self.forward()
        elif kind == "place_jump":
            target = (self.cell[0] + VECTORS[self.facing][0], self.cell[1] + VECTORS[self.facing][1])
            if self.inventory.get("jump", 0) <= 0:
                self.crash("kein_sprungstein")
            elif not self.placeable_jump(target):
                self.crash("sprung_ungueltig")
            else:
                self.jump.add(target)
                self.inventory["jump"] -= 1
        elif kind == "place_ice":
            target = (self.cell[0] + VECTORS[self.facing][0], self.cell[1] + VECTORS[self.facing][1])
            if self.inventory.get("ice", 0) <= 0:
                self.crash("kein_eisstein")
            elif target not in self.water or target in self.ice:
                self.crash("kein_wasser")
            else:
                self.water.discard(target)
                self.ice.add(target)
                self.inventory["ice"] -= 1
        else:
            self.crash("unbekannt")


def run_program(task: CodeTask, program: list[dict[str, Any]]) -> dict[str, Any]:
    runtime = _Runtime(task)
    runtime.execute(normalize_program(program), "main")
    at_goal = not runtime.crashed and runtime.cell == task.goal
    missing = len(runtime.remaining)
    outcome = "Nicht am Ziel"
    if runtime.crashed:
        outcome = "Wand"
    elif at_goal and missing == 0:
        outcome = "Ziel"
    return {
        "outcome": outcome,
        "success": outcome == "Ziel",
        "crashed": runtime.crashed,
        "reason": runtime.reason,
        "cell": runtime.cell,
        "facing": runtime.facing,
        "missing": missing,
        "trail": runtime.trail,
    }


# ------------------------------------------------------------ Löser

def _solver_items(allow_loops: bool, absolute: bool, max_body: int = MAX_BODY) -> list[tuple[int, dict[str, Any]]]:
    singles: list[dict[str, Any]] = (
        [{"kind": "go", "dir": name} for name in FACING_NAMES] if absolute else [{"kind": kind} for kind in BASIC_KINDS]
    )
    items: list[tuple[int, dict[str, Any]]] = [(1, command) for command in singles]
    if allow_loops:
        bodies: list[list[dict[str, Any]]] = []
        for first in singles:
            bodies.append([first])
            if max_body < 2:
                continue
            for second in singles:
                bodies.append([first, second])
                if max_body < 3:
                    continue
                for third in singles:
                    bodies.append([first, second, third])
        for body in bodies:
            for times in range(MIN_TIMES, MAX_TIMES + 1):
                items.append((len(body), {"kind": "repeat", "times": times, "body": body}))
    return items


def _apply_item(task: CodeTask, item: dict[str, Any], cell: Cell, facing: int, mask: int, star_index: dict[Cell, int]):
    if item["kind"] == "repeat":
        commands = item["body"]
        repeats = int(item["times"])
    else:
        commands = [item]
        repeats = 1
    for _ in range(repeats):
        for command in commands:
            kind = command["kind"]
            if kind == "left":
                facing = (facing + 3) % 4
            elif kind == "right":
                facing = (facing + 1) % 4
            else:
                if kind == "go":
                    facing = FACING_NAMES.index(command["dir"])
                nxt = (cell[0] + VECTORS[facing][0], cell[1] + VECTORS[facing][1])
                if not in_bounds(nxt) or nxt in task.walls:
                    return None
                cell = nxt
                if cell in star_index:
                    mask |= 1 << star_index[cell]
    return cell, facing, mask


def solve(task: CodeTask, limit: int, allow_loops: bool = True, absolute: bool = False, max_body: int = MAX_BODY) -> list[dict[str, Any]] | None:
    """Kürzestes Programm (Dijkstra, ohne Spezialsteine). None wenn > limit."""
    if task.has_specials():
        return None
    stars = sorted(task.collectibles - {task.start, task.goal}, key=lambda c: c[1] * 10 + c[0])
    if len(stars) > 11:
        return None
    star_index = {cell: index for index, cell in enumerate(stars)}
    required = (1 << len(stars)) - 1
    items = _solver_items(allow_loops, absolute, max_body)
    # Die Wirkung eines Befehls hängt nur von Feld und Blickrichtung ab; welche
    # Zitronen er einsammelt, wird als Maske vorab berechnet.
    transitions: dict[tuple[Cell, int], list[tuple[int, Cell, int, int, dict[str, Any]]]] = {}
    for x in range(GRID_SIZE):
        for y in range(GRID_SIZE):
            if (x, y) in task.walls:
                continue
            for facing in range(4):
                options = []
                for item_cost, item in items:
                    outcome = _apply_item(task, item, (x, y), facing, 0, star_index)
                    if outcome is not None:
                        options.append((item_cost, outcome[0], outcome[1], outcome[2], item))
                transitions[((x, y), facing)] = options
    start_key = (task.start, task.facing, 0)
    best: dict[tuple, int] = {start_key: 0}
    previous: dict[tuple, tuple[tuple, dict[str, Any]]] = {}
    buckets: list[list[tuple]] = [[] for _ in range(limit + 1)]
    buckets[0].append(start_key)
    for cost in range(limit + 1):
        cursor = 0
        bucket = buckets[cost]
        while cursor < len(bucket):
            state = bucket[cursor]
            cursor += 1
            if best.get(state, 1 << 30) != cost:
                continue
            cell, facing, mask = state
            if cell == task.goal and mask == required:
                steps: list[dict[str, Any]] = []
                key = state
                while key in previous:
                    key, item = previous[key]
                    steps.insert(0, item)
                return steps
            for item_cost, new_cell, new_facing, add_mask, item in transitions.get((cell, facing), ()):
                next_cost = cost + item_cost
                if next_cost > limit:
                    continue
                next_key = (new_cell, new_facing, mask | add_mask)
                if next_cost < best.get(next_key, 1 << 30):
                    best[next_key] = next_cost
                    previous[next_key] = (state, item)
                    buckets[next_cost].append(next_key)
    return None


def solve_winter(task: CodeTask, limit: int) -> list[dict[str, Any]] | None:
    """Kürzestes flaches Programm (Vorwärts/Links/Rechts/Warten) für Winter-Aufgaben.

    Breitensuche über (Feld, Blick, Zitronenmaske, Schlüssel, Schalter, Fuchs-Schritt).
    None, wenn es innerhalb von `limit` Befehlen keines gibt.
    """
    lemons = sorted(task.collectibles - {task.start, task.goal}, key=lambda c: c[1] * 10 + c[0])
    index = {cell: number for number, cell in enumerate(lemons)}
    full = (1 << len(lemons)) - 1
    commands: list[dict[str, Any]] = [{"kind": kind} for kind in BASIC_KINDS]
    if task.fox_path:
        commands.append({"kind": WAIT_KIND})

    def make(state: tuple) -> _Runtime:
        cell, facing, mask, has_key, switched, fox = state
        runtime = _Runtime(task)
        runtime.cell = cell
        runtime.facing = facing
        runtime.remaining = {c for c in lemons if not mask & (1 << index[c])}
        runtime.has_key = bool(has_key)
        runtime.remaining_keys = set() if has_key else set(task.keys)
        runtime.switched = bool(switched)
        runtime.fox_index = fox
        return runtime

    def encode(runtime: _Runtime) -> tuple:
        mask = 0
        for cell, number in index.items():
            if cell not in runtime.remaining:
                mask |= 1 << number
        return (runtime.cell, runtime.facing, mask, int(runtime.has_key), int(runtime.switched), runtime.fox_index)

    start = (task.start, task.facing, 0, 0, 0, 0)
    frontier: list[tuple[tuple, list[dict[str, Any]]]] = [(start, [])]
    seen = {start}
    for _depth in range(limit + 1):
        next_frontier: list[tuple[tuple, list[dict[str, Any]]]] = []
        for state, steps in frontier:
            if state[0] == task.goal and state[2] == full:
                return steps
            if len(steps) >= limit:
                continue
            for command in commands:
                runtime = make(state)
                runtime.single(command)
                if runtime.crashed:
                    continue
                new_state = encode(runtime)
                if new_state in seen:
                    continue
                seen.add(new_state)
                next_frontier.append((new_state, steps + [command]))
        frontier = next_frontier
        if not frontier:
            break
    return None


# ------------------------------------------------------------ Hilfen für Aufgaben

def variant_jsons(raw: dict[str, Any]) -> list[dict[str, Any]]:
    """Aufgaben-JSON je Garten: ohne `starts` nur die Aufgabe selbst, sonst eine Variante je Eintrag."""
    starts = raw.get("starts")
    if not isinstance(starts, list) or not starts:
        return [raw]
    variants: list[dict[str, Any]] = []
    for entry in starts:
        merged = {key: value for key, value in raw.items() if key != "starts"}
        merged["start"] = {"x": int(entry["x"]), "y": int(entry["y"])}
        for key in VARIANT_KEYS:
            if key in entry:
                merged[key] = entry[key]
        variants.append(merged)
    return variants


def run_all(raw: dict[str, Any], program: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Führt das Programm in jedem Garten aus und liefert eine Ergebnisliste."""
    return [run_program(task_from_json(variant), program) for variant in variant_jsons(raw)]


def solve_all(raw: dict[str, Any], limit: int, allow_loops: bool = True, absolute: bool = False, max_body: int = MAX_BODY) -> list[dict[str, Any]] | None:
    """Kürzestes **bedingungsloses** Programm, das in allen Gärten gewinnt (None wenn > limit).

    Dient dem Validator: Aufgaben mit Bedingungen müssen ohne `if`/`until_goal`
    im Limit unlösbar sein, sonst wären die Bedingungen überflüssig.
    """
    tasks = [task_from_json(variant) for variant in variant_jsons(raw)]
    if any(task.has_specials() for task in tasks):
        return None
    star_lists = [sorted(task.collectibles - {task.start, task.goal}, key=lambda c: c[1] * 10 + c[0]) for task in tasks]
    indices = [{cell: index for index, cell in enumerate(stars)} for stars in star_lists]
    requireds = [(1 << len(stars)) - 1 for stars in star_lists]
    items = _solver_items(allow_loops, absolute, max_body)
    start_key = tuple((task.start, task.facing, 0) for task in tasks)
    best: dict[tuple, int] = {start_key: 0}
    previous: dict[tuple, tuple[tuple, dict[str, Any]]] = {}
    buckets: list[list[tuple]] = [[] for _ in range(limit + 1)]
    buckets[0].append(start_key)
    for cost in range(limit + 1):
        cursor = 0
        bucket = buckets[cost]
        while cursor < len(bucket):
            state = bucket[cursor]
            cursor += 1
            if best.get(state, 1 << 30) != cost:
                continue
            if all(entry[0] == task.goal and entry[2] == required for entry, task, required in zip(state, tasks, requireds)):
                steps: list[dict[str, Any]] = []
                key = state
                while key in previous:
                    key, item = previous[key]
                    steps.insert(0, item)
                return steps
            for item_cost, item in items:
                next_cost = cost + item_cost
                if next_cost > limit:
                    continue
                new_state = []
                for entry, task, star_index in zip(state, tasks, indices):
                    outcome = _apply_item(task, item, entry[0], entry[1], entry[2], star_index)
                    if outcome is None:
                        new_state = None
                        break
                    new_state.append(outcome)
                if new_state is None:
                    continue
                next_key = tuple(new_state)
                if next_cost < best.get(next_key, 1 << 30):
                    best[next_key] = next_cost
                    previous[next_key] = (state, item)
                    buckets[next_cost].append(next_key)
    return None


def task_from_json(raw: dict[str, Any]) -> CodeTask:
    """Baut eine CodeTask aus einer Aufgaben-JSON (Zellen als {x,y} oder [x,y])."""

    def cell(value: Any) -> Cell:
        if isinstance(value, dict):
            return int(value["x"]), int(value["y"])
        return int(value[0]), int(value[1])

    def cells(value: Any) -> set[Cell]:
        return {cell(entry) for entry in value} if isinstance(value, list) else set()

    inventory = {"jump": 0, "ice": 0}
    raw_inventory = raw.get("inventory")
    if isinstance(raw_inventory, dict):
        inventory["jump"] = max(0, min(9, _as_int(raw_inventory.get("jump", 0), 0)))
        inventory["ice"] = max(0, min(9, _as_int(raw_inventory.get("ice", 0), 0)))
    facing_name = str(raw.get("facing", "east")).lower()
    fox_path = [cell(entry) for entry in raw.get("fox_path", [])] if isinstance(raw.get("fox_path"), list) else []
    return CodeTask(
        start=cell(raw["start"]),
        goal=cell(raw["goal"]),
        facing=FACING_NAMES.index(facing_name) if facing_name in FACING_NAMES else 0,
        walls=cells(raw.get("walls", [])),
        water=cells(raw.get("water", [])),
        ice=cells(raw.get("ice", [])),
        jump=cells(raw.get("jump", [])),
        collectibles=cells(raw.get("collectibles", [])),
        inventory=inventory,
        function=normalize_program(raw.get("function", [])),
        keys=cells(raw.get("keys", [])),
        doors=cells(raw.get("doors", [])),
        switches=cells(raw.get("switches", [])),
        bridges=cells(raw.get("bridges", [])),
        fox_path=fox_path,
    )
