class_name CodeSimulator
extends RefCounted

## Reine Spiellogik für FillCode (ohne Nodes, ohne Animation).
##
## Ein Programm ist eine Liste von Befehlen:
##   {"kind": "forward"|"left"|"right"|"place_jump"|"place_ice"}
##   {"kind": "go", "dir": "east"|"south"|"west"|"north"}      (feste Pfeile)
##   {"kind": "call"}                                        (Unterprogramm)
##   {"kind": "repeat", "times": 2..5, "body": [Befehl, …]}  (Wiederhole-Block)
##   {"kind": "until_goal", "body": [Befehl, …]}             (wiederhole bis zum Ziel)
##   {"kind": "if", "cond": Bedingung, "then": [Befehl], "else": [Befehl]}
## Bedingungen: path_ahead, bush_ahead, water_ahead, lemon_ahead.
##   {"kind": "wait"}                                         (Warten, nur mit Eisfuchs)
## Winter-Welt: `keys`/`doors` (ein Schlüssel öffnet alle Türen), `switches`/`bridges`
## (ein Schalter lässt alle Brücken erscheinen) und der Eisfuchs `fox_path` (zyklische
## Liste benachbarter Felder; nach jedem Bewegungs- oder Warten-Befehl von Fill zieht
## er ein Feld weiter; gleiches Feld oder Tausch = Zusammenstoß). Ein `if` ist
## ein Blatt (Zweige nur mit Einzelbefehlen) und steht im Hauptprogramm oder in
## einer Schleife. Aufgaben können mit `starts` mehrere Gärten haben.
## Ältere Aufgaben nutzen zusätzlich `"repeat": n` an einem Einzelbefehl;
## `normalize_program()` wandelt das in einen Wiederhole-Block um.
##
## `run()` berechnet den kompletten Lauf vorab und liefert eine Liste von
## Ereignissen, die der Runner danach nur noch abspielt.

const GRID_SIZE := 5
const FACING_NAMES := ["east", "south", "west", "north"]
const FACING_VECTORS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const MIN_REPEAT_TIMES := 2
const MAX_REPEAT_TIMES := 5
const MAX_EVENTS := 800
const BASIC_KINDS := ["forward", "left", "right"]
const WAIT_KIND := "wait"
const PLACE_KINDS := ["place_jump", "place_ice"]
const CONDITIONS := ["path_ahead", "bush_ahead", "water_ahead", "lemon_ahead"]
const LOOP_KINDS := ["repeat", "until_goal"]
const MAX_UNTIL := 40
const VARIANT_KEYS := ["facing", "goal", "walls", "collectibles", "water", "ice", "jump", "inventory", "keys", "doors", "switches", "bridges", "fox_path"]

var start_cell := Vector2i.ZERO
var goal_cell := Vector2i.ZERO
var start_facing := 0
var walls: Dictionary = {}
var water: Dictionary = {}
var ice: Dictionary = {}
var jump_tiles: Dictionary = {}
var collectibles: Dictionary = {}
var inventory := {"jump": 0, "ice": 0}
var function_body: Array = []
var keys: Dictionary = {}
var doors: Dictionary = {}
var switches: Dictionary = {}
var bridges: Dictionary = {}
var fox_path: Array[Vector2i] = []

# Laufzeit-Zustand (wird in run() frisch aufgebaut).
var _water: Dictionary = {}
var _ice: Dictionary = {}
var _jump: Dictionary = {}
var _remaining: Dictionary = {}
var _inventory := {"jump": 0, "ice": 0}
var _cell := Vector2i.ZERO
var _facing := 0
var _events: Array = []
var _crashed := false
var _crash_reason := ""
var _has_key := false
var _switched := false
var _fox_index := 0
var _keys_left: Dictionary = {}


static func from_task(task: Dictionary) -> CodeSimulator:
	var sim := CodeSimulator.new()
	sim.configure(task)
	return sim


func configure(task: Dictionary) -> void:
	start_cell = parse_cell(task.get("start", null))
	goal_cell = parse_cell(task.get("goal", null))
	start_facing = maxi(0, FACING_NAMES.find(str(task.get("facing", "east")).to_lower()))
	walls = _cell_set(task.get("walls", []))
	water = _cell_set(task.get("water", []))
	ice = _cell_set(task.get("ice", []))
	jump_tiles = _cell_set(task.get("jump", []))
	collectibles = _cell_set(task.get("collectibles", []))
	collectibles.erase(start_cell)
	collectibles.erase(goal_cell)
	inventory = {"jump": 0, "ice": 0}
	var inventory_value: Variant = task.get("inventory", {})
	if inventory_value is Dictionary:
		inventory["jump"] = clampi(int((inventory_value as Dictionary).get("jump", 0)), 0, 9)
		inventory["ice"] = clampi(int((inventory_value as Dictionary).get("ice", 0)), 0, 9)
	keys = _cell_set(task.get("keys", []))
	doors = _cell_set(task.get("doors", []))
	switches = _cell_set(task.get("switches", []))
	bridges = _cell_set(task.get("bridges", []))
	fox_path = []
	var fox_value: Variant = task.get("fox_path", [])
	if fox_value is Array:
		for entry in (fox_value as Array):
			var fox_cell := parse_cell(entry)
			if fox_cell.x >= 0 and fox_cell.y >= 0 and fox_cell.x < GRID_SIZE and fox_cell.y < GRID_SIZE:
				fox_path.append(fox_cell)
	var function_value: Variant = task.get("function", [])
	function_body = normalize_program(function_value as Array) if function_value is Array else []


func has_winter() -> bool:
	return not keys.is_empty() or not doors.is_empty() or not switches.is_empty() \
		or not bridges.is_empty() or not fox_path.is_empty()


func has_specials() -> bool:
	return has_winter() or not water.is_empty() or not ice.is_empty() or not jump_tiles.is_empty() \
		or int(inventory.get("jump", 0)) > 0 or int(inventory.get("ice", 0)) > 0


# ---------------------------------------------------------------- Lauf

func run(program: Array) -> Dictionary:
	_water = water.duplicate()
	_ice = ice.duplicate()
	_jump = jump_tiles.duplicate()
	_remaining = collectibles.duplicate()
	_inventory = inventory.duplicate()
	_cell = start_cell
	_facing = start_facing
	_events = []
	_crashed = false
	_crash_reason = ""
	_reset_winter()
	var normalized := normalize_program(program)
	_exec_list(normalized, [], "main", [])
	var at_goal := not _crashed and _cell == goal_cell
	var stars_missing := _remaining.size()
	var outcome := "Nicht am Ziel"
	if _crashed:
		outcome = "Wand"
	elif at_goal and stars_missing == 0:
		outcome = "Ziel"
	var remaining_cells: Array[Vector2i] = []
	for cell in _remaining.keys():
		remaining_cells.append(cell)
	return {
		"events": _events,
		"outcome": outcome,
		"success": outcome == "Ziel",
		"crashed": _crashed,
		"reason": _crash_reason,
		"cell": _cell,
		"facing": _facing,
		"at_goal": at_goal,
		"remaining": remaining_cells,
		"event_count": _events.size()
	}


func _reset_winter() -> void:
	_has_key = false
	_switched = false
	_fox_index = 0
	_keys_left = keys.duplicate()


## Der Eisfuchs, falls es einen gibt, sonst (-1, -1).
func fox_cell() -> Vector2i:
	if fox_path.is_empty():
		return Vector2i(-1, -1)
	return fox_path[_fox_index % fox_path.size()]


func _exec_list(list: Array, prefix: Array, scope: String, call_path: Array) -> void:
	for index in list.size():
		if _crashed or _events.size() >= MAX_EVENTS:
			return
		var command: Dictionary = list[index]
		var path: Array = prefix.duplicate()
		path.append(index)
		var kind := str(command.get("kind", ""))
		if kind == "repeat":
			var times := clampi(int(command.get("times", MIN_REPEAT_TIMES)), 1, 9)
			var body_value: Variant = command.get("body", [])
			var body: Array = body_value if body_value is Array else []
			for _iteration in times:
				if _crashed:
					return
				_exec_list(body, path, scope, call_path)
				if _events.size() >= MAX_EVENTS:
					return
		elif kind == "until_goal":
			var until_body_value: Variant = command.get("body", [])
			var until_body: Array = until_body_value if until_body_value is Array else []
			var rounds := 0
			while _cell != goal_cell:
				if _crashed or _events.size() >= MAX_EVENTS:
					return
				rounds += 1
				if rounds > MAX_UNTIL:
					_crash("im_kreis", _cell + FACING_VECTORS[_facing], path, scope, call_path)
					return
				_exec_list(until_body, path, scope, call_path)
		elif kind == "if":
			_exec_if(command, path, scope, call_path)
		elif kind == "call":
			if scope != "main" or function_body.is_empty():
				_crash("kein_unterprogramm", _cell + FACING_VECTORS[_facing], path, scope, call_path)
				return
			_exec_list(function_body, [], "fn", path)
		else:
			_exec_single(command, path, scope, call_path)


## Prüft die Bedingung (Ereignis `check`) und führt den gewählten Zweig aus.
## Die Befehle im Zweig tragen denselben Pfad wie der `if`-Block.
func _exec_if(command: Dictionary, path: Array, scope: String, call_path: Array) -> void:
	var cond := str(command.get("cond", ""))
	var answer := check_condition(cond)
	_events.append({
		"type": "check", "cond": cond, "result": answer, "scope": scope, "path": path,
		"call_path": call_path, "from": _cell, "facing": _facing
	})
	var branch_value: Variant = command.get("then" if answer else "else", [])
	var branch: Array = branch_value if branch_value is Array else []
	for inner in branch:
		if _crashed or _events.size() >= MAX_EVENTS:
			return
		_exec_single(inner as Dictionary, path, scope, call_path)


## Wahr, wenn die Bedingung für das Feld vor Fill gilt.
func check_condition(cond: String) -> bool:
	var ahead: Vector2i = _cell + FACING_VECTORS[_facing]
	match cond:
		"path_ahead":
			return _is_walkable(ahead)
		"bush_ahead":
			return in_bounds(ahead) and walls.has(ahead)
		"water_ahead":
			return in_bounds(ahead) and _water.has(ahead) and not _ice.has(ahead)
		"lemon_ahead":
			return _remaining.has(ahead)
	return false


func _exec_single(command: Dictionary, path: Array, scope: String, call_path: Array) -> void:
	var kind := str(command.get("kind", ""))
	var before := _cell
	_exec_single_inner(command, path, scope, call_path)
	if not _crashed and (kind == "forward" or kind == "go" or kind == WAIT_KIND):
		_advance_fox(before, {"scope": scope, "path": path, "call_path": call_path, "cmd": kind})


## Der Eisfuchs zieht ein Feld weiter. Gleiches Feld oder Tausch ist ein Zusammenstoß.
func _advance_fox(before: Vector2i, base: Dictionary) -> void:
	if fox_path.is_empty():
		return
	var old := fox_cell()
	_fox_index = (_fox_index + 1) % fox_path.size()
	var target := fox_cell()
	var event := base.duplicate()
	event["type"] = "fox_move"
	event["from"] = old
	event["to"] = target
	_events.append(event)
	if target == _cell or (_cell == old and target == before):
		_crash("fuchs", target, base["path"], str(base["scope"]), base["call_path"])


func _exec_single_inner(command: Dictionary, path: Array, scope: String, call_path: Array) -> void:
	var kind := str(command.get("kind", ""))
	var base := {"scope": scope, "path": path, "call_path": call_path, "cmd": kind}
	match kind:
		WAIT_KIND:
			if fox_path.is_empty():
				_crash("kein_fuchs", _cell, path, scope, call_path)
				return
			var wait_event := base.duplicate()
			wait_event["type"] = "wait"
			wait_event["from"] = _cell
			_events.append(wait_event)
		"left":
			_turn((_facing + 3) % 4, base)
		"right":
			_turn((_facing + 1) % 4, base)
		"go":
			var target := maxi(0, FACING_NAMES.find(str(command.get("dir", "east")).to_lower()))
			if target != _facing:
				_turn(target, base)
			_forward(base)
		"forward":
			_forward(base)
		"place_jump":
			_place_jump(base)
		"place_ice":
			_place_ice(base)
		_:
			_crash("unbekannt", _cell, path, scope, call_path)


func _turn(new_facing: int, base: Dictionary) -> void:
	var event := base.duplicate()
	event["type"] = "turn"
	event["from"] = _cell
	event["from_facing"] = _facing
	event["facing"] = new_facing
	_facing = new_facing
	_events.append(event)


func _forward(base: Dictionary) -> void:
	var direction: Vector2i = FACING_VECTORS[_facing]
	var result := compute_move(_cell, direction)
	if not bool(result.get("ok", false)):
		_crash(str(result.get("reason", "")), _cell + direction, base["path"], str(base["scope"]), base["call_path"])
		return
	var path_cells: Array = result.get("path", [])
	var collected: Array[Vector2i] = []
	var key_taken := false
	var switch_pressed := false
	for step in path_cells:
		var cell: Vector2i = step
		if _remaining.has(cell):
			_remaining.erase(cell)
			collected.append(cell)
		if _keys_left.has(cell):
			_keys_left.erase(cell)
			_has_key = true
			key_taken = true
		if switches.has(cell) and not _switched:
			_switched = true
			switch_pressed = true
	var event := base.duplicate()
	event["type"] = "move"
	event["kind"] = str(result.get("kind", "walk"))
	event["from"] = _cell
	event["cells"] = path_cells
	event["facing"] = _facing
	event["collected"] = collected
	event["key"] = key_taken
	event["switch"] = switch_pressed
	_cell = path_cells[path_cells.size() - 1]
	_events.append(event)


func _place_jump(base: Dictionary) -> void:
	var target: Vector2i = _cell + FACING_VECTORS[_facing]
	if int(_inventory.get("jump", 0)) <= 0:
		_crash("kein_sprungstein", target, base["path"], str(base["scope"]), base["call_path"])
		return
	if not is_placeable_jump(target):
		_crash("sprung_ungueltig", target, base["path"], str(base["scope"]), base["call_path"])
		return
	_jump[target] = true
	_inventory["jump"] = int(_inventory.get("jump", 0)) - 1
	var event := base.duplicate()
	event["type"] = "place_jump"
	event["from"] = _cell
	event["target"] = target
	event["facing"] = _facing
	_events.append(event)


func _place_ice(base: Dictionary) -> void:
	var target: Vector2i = _cell + FACING_VECTORS[_facing]
	if int(_inventory.get("ice", 0)) <= 0:
		_crash("kein_eisstein", target, base["path"], str(base["scope"]), base["call_path"])
		return
	if not _water.has(target) or _ice.has(target):
		_crash("kein_wasser", target, base["path"], str(base["scope"]), base["call_path"])
		return
	_water.erase(target)
	_ice[target] = true
	_inventory["ice"] = int(_inventory.get("ice", 0)) - 1
	var event := base.duplicate()
	event["type"] = "place_ice"
	event["from"] = _cell
	event["target"] = target
	event["facing"] = _facing
	_events.append(event)


func _crash(reason: String, target: Vector2i, path: Array, scope: String, call_path: Array) -> void:
	_crashed = true
	_crash_reason = reason
	_events.append({
		"type": "crash",
		"reason": reason,
		"scope": scope,
		"path": path,
		"call_path": call_path,
		"from": _cell,
		"target": target,
		"facing": _facing
	})


# ------------------------------------------------------------ Live-Zustand
# Für den Tipp-Modus (Klasse 0) und Tests: Schritt für Schritt statt als Lauf.

func begin_live() -> void:
	_water = water.duplicate()
	_ice = ice.duplicate()
	_jump = jump_tiles.duplicate()
	_remaining = collectibles.duplicate()
	_inventory = inventory.duplicate()
	_cell = start_cell
	_facing = start_facing
	_events = []
	_crashed = false
	_reset_winter()


func live_cell() -> Vector2i:
	return _cell


func live_facing() -> int:
	return _facing


func live_set_cell(cell: Vector2i) -> void:
	_cell = cell


func is_walkable_now(cell: Vector2i) -> bool:
	return _is_walkable(cell)


func live_set_facing(facing: int) -> void:
	_facing = posmod(facing, 4)


func live_water() -> Dictionary:
	return _water


func live_ice() -> Dictionary:
	return _ice


func live_jump() -> Dictionary:
	return _jump


func live_remaining() -> Dictionary:
	return _remaining


func live_inventory() -> Dictionary:
	return _inventory


## Geht einen Schritt in `direction`. Liefert {ok, reason, path, kind, collected}.
func live_move(direction: Vector2i) -> Dictionary:
	var result := compute_move(_cell, direction)
	var collected: Array[Vector2i] = []
	if bool(result.get("ok", false)):
		var path_cells: Array = result.get("path", [])
		for step in path_cells:
			var cell: Vector2i = step
			if _remaining.has(cell):
				_remaining.erase(cell)
				collected.append(cell)
		if not path_cells.is_empty():
			_cell = path_cells[path_cells.size() - 1]
	result["collected"] = collected
	return result


func live_place_ice(cell: Vector2i) -> bool:
	if int(_inventory.get("ice", 0)) <= 0 or not _water.has(cell) or _ice.has(cell):
		return false
	_water.erase(cell)
	_ice[cell] = true
	_inventory["ice"] = int(_inventory.get("ice", 0)) - 1
	return true


func live_place_jump(cell: Vector2i) -> bool:
	if int(_inventory.get("jump", 0)) <= 0 or not is_placeable_jump(cell):
		return false
	_jump[cell] = true
	_inventory["jump"] = int(_inventory.get("jump", 0)) - 1
	return true


# ------------------------------------------------------------ Regeln

func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_SIZE and cell.y < GRID_SIZE


func _is_water_blocked(cell: Vector2i) -> bool:
	return _water.has(cell) and not _ice.has(cell)


func _is_door_blocked(cell: Vector2i) -> bool:
	return doors.has(cell) and not _has_key


func _is_bridge_blocked(cell: Vector2i) -> bool:
	return bridges.has(cell) and not _switched


func _is_walkable(cell: Vector2i) -> bool:
	return in_bounds(cell) and not walls.has(cell) and not _is_water_blocked(cell) \
		and not _is_door_blocked(cell) and not _is_bridge_blocked(cell)


func is_placeable_jump(cell: Vector2i) -> bool:
	if not _is_walkable(cell) or cell == _cell or cell == goal_cell:
		return false
	return not (_ice.has(cell) or _jump.has(cell) or collectibles.has(cell))


## Liefert {ok, reason, path, kind} für einen Schritt in `direction`.
func compute_move(from_cell: Vector2i, direction: Vector2i) -> Dictionary:
	var next_cell := from_cell + direction
	if not in_bounds(next_cell):
		return {"ok": false, "reason": "rand", "path": [], "kind": "walk"}
	if walls.has(next_cell):
		return {"ok": false, "reason": "mauer", "path": [], "kind": "walk"}
	if _is_door_blocked(next_cell):
		return {"ok": false, "reason": "tuer", "path": [], "kind": "walk"}
	if _is_bridge_blocked(next_cell):
		return {"ok": false, "reason": "bruecke", "path": [], "kind": "walk"}
	if _is_water_blocked(next_cell):
		return {"ok": false, "reason": "wasser", "path": [], "kind": "walk"}
	if _jump.has(next_cell):
		var landing := next_cell + direction + direction
		if not _is_walkable(landing):
			return {"ok": false, "reason": "kein_landeplatz", "path": [], "kind": "jump"}
		return {"ok": true, "reason": "", "path": [next_cell, landing], "kind": "jump"}
	if _ice.has(next_cell):
		var path: Array = [next_cell]
		var current := next_cell
		var guard := 0
		while _ice.has(current) and guard < 64:
			var further := current + direction
			if not _is_walkable(further):
				break
			current = further
			path.append(current)
			if current == goal_cell or not _ice.has(current):
				break
			guard += 1
		return {"ok": true, "reason": "", "path": path, "kind": "slide"}
	return {"ok": true, "reason": "", "path": [next_cell], "kind": "walk"}


# ------------------------------------------------------------ Programme

## Wandelt Altformat (`repeat` an Einzelbefehlen) in Wiederhole-Blöcke um und
## säubert Eingaben. Unbekannte Einträge werden verworfen.
static func normalize_program(raw: Array) -> Array:
	var result: Array = []
	for item in raw:
		if not (item is Dictionary):
			continue
		var command := normalize_command(item as Dictionary)
		if not command.is_empty():
			result.append(command)
	return result


static func normalize_command(raw: Dictionary) -> Dictionary:
	var kind := str(raw.get("kind", "")).to_lower()
	if kind == "if":
		var cond := str(raw.get("cond", "")).to_lower()
		if not CONDITIONS.has(cond):
			return {}
		return {"kind": "if", "cond": cond, "then": _normalize_branch(raw.get("then", [])), "else": _normalize_branch(raw.get("else", []))}
	if kind == "repeat" or kind == "until_goal":
		var times := clampi(int(raw.get("times", MIN_REPEAT_TIMES)), 1, 9)
		var body: Array = []
		var body_value: Variant = raw.get("body", [])
		if body_value is Array:
			for inner in (body_value as Array):
				if not (inner is Dictionary):
					continue
				var inner_command := normalize_command(inner as Dictionary)
				# Keine Schleife in der Schleife, kein Unterprogramm-Aufruf darin.
				if inner_command.is_empty() or str(inner_command.get("kind", "")) in ["repeat", "until_goal", "call"]:
					continue
				body.append(inner_command)
		if kind == "until_goal":
			return {"kind": "until_goal", "body": body}
		return {"kind": "repeat", "times": times, "body": body}
	if kind == "go":
		var dir := str(raw.get("dir", "east")).to_lower()
		if not FACING_NAMES.has(dir):
			return {}
		return _with_legacy_repeat({"kind": "go", "dir": dir}, raw)
	if kind in BASIC_KINDS or kind in PLACE_KINDS:
		return _with_legacy_repeat({"kind": kind}, raw)
	if kind == WAIT_KIND:
		return {"kind": WAIT_KIND}
	if kind == "call":
		return {"kind": "call"}
	return {}


## Zweig eines `if`: nur Einzelbefehle (keine Schleife, kein Aufruf, kein `if`).
static func _normalize_branch(raw: Variant) -> Array:
	var branch: Array = []
	if raw is Array:
		for inner in (raw as Array):
			if not (inner is Dictionary):
				continue
			var command := normalize_command(inner as Dictionary)
			if command.is_empty() or str(command.get("kind", "")) in ["repeat", "until_goal", "call", "if"]:
				continue
			branch.append(command)
	return branch


static func _with_legacy_repeat(command: Dictionary, raw: Dictionary) -> Dictionary:
	var repeat := clampi(int(raw.get("repeat", 1)), 1, 9)
	if repeat <= 1:
		return command
	return {"kind": "repeat", "times": repeat, "body": [command]}


## Anzahl der Befehle für das Befehlslimit: Wiederhole-Blöcke zählen selbst
## nicht, nur die Befehle darin.
static func count_commands(program: Array) -> int:
	var total := 0
	for item in program:
		if not (item is Dictionary):
			continue
		var command := item as Dictionary
		var kind := str(command.get("kind", ""))
		if kind in LOOP_KINDS:
			var body: Variant = command.get("body", [])
			if body is Array:
				total += count_commands(body as Array)
		elif kind == "if":
			total += maxi(1, (command.get("then", []) as Array).size() + (command.get("else", []) as Array).size())
		else:
			total += 1
	return total


## Stabile Textform eines Befehls (für Vergleiche).
static func canonical(command: Variant) -> String:
	if not (command is Dictionary):
		return ""
	var data := command as Dictionary
	var kind := str(data.get("kind", ""))
	if kind == "repeat":
		var parts: PackedStringArray = []
		for inner in data.get("body", []):
			parts.append(canonical(inner))
		return "repeat%d[%s]" % [int(data.get("times", 2)), ",".join(parts)]
	if kind == "until_goal":
		var until_parts: PackedStringArray = []
		for inner in data.get("body", []):
			until_parts.append(canonical(inner))
		return "until[%s]" % ",".join(until_parts)
	if kind == "if":
		var then_parts: PackedStringArray = []
		for inner in data.get("then", []):
			then_parts.append(canonical(inner))
		var else_parts: PackedStringArray = []
		for inner in data.get("else", []):
			else_parts.append(canonical(inner))
		return "if:%s[%s|%s]" % [str(data.get("cond", "")), ",".join(then_parts), ",".join(else_parts)]
	if kind == "go":
		return "go:%s" % str(data.get("dir", ""))
	return kind


static func has_empty_repeat(program: Array) -> bool:
	for item in program:
		if item is Dictionary and str((item as Dictionary).get("kind", "")) in LOOP_KINDS:
			var body: Variant = (item as Dictionary).get("body", [])
			if not (body is Array) or (body as Array).is_empty():
				return true
	return false


## Ein `if` ohne Befehl in „dann“ und „sonst“ (auch innerhalb einer Schleife).
static func has_empty_if(program: Array) -> bool:
	for item in program:
		if not (item is Dictionary):
			continue
		var command := item as Dictionary
		var kind := str(command.get("kind", ""))
		if kind == "if" and (command.get("then", []) as Array).is_empty() and (command.get("else", []) as Array).is_empty():
			return true
		if kind in LOOP_KINDS and has_empty_if(command.get("body", []) as Array):
			return true
	return false


## Enthält das Programm `until_goal` oder `if` (auch in einer Wiederhole-Schleife)?
static func contains_condition(program: Array) -> bool:
	for item in program:
		if not (item is Dictionary):
			continue
		var command := item as Dictionary
		var kind := str(command.get("kind", ""))
		if kind == "until_goal" or kind == "if":
			return true
		if kind == "repeat" and contains_condition(command.get("body", []) as Array):
			return true
	return false


## Aufgabe je Garten: ohne `starts` nur die Aufgabe selbst, sonst eine Aufgabe je Eintrag.
static func variant_tasks(task: Dictionary) -> Array:
	var starts: Variant = task.get("starts", null)
	if not (starts is Array) or (starts as Array).is_empty():
		return [task]
	var variants: Array = []
	for entry in (starts as Array):
		if not (entry is Dictionary):
			continue
		var merged := task.duplicate(true)
		merged.erase("starts")
		var entry_data := entry as Dictionary
		merged["start"] = {"x": int(entry_data.get("x", 0)), "y": int(entry_data.get("y", 0))}
		for key in VARIANT_KEYS:
			if entry_data.has(key):
				merged[key] = entry_data[key]
		variants.append(merged)
	return variants if not variants.is_empty() else [task]


static func contains_repeat(program: Array) -> bool:
	for item in program:
		if item is Dictionary and str((item as Dictionary).get("kind", "")) == "repeat":
			return true
	return false


# ------------------------------------------------------------ Löser

## Kürzestes Programm ohne Spezialsteine per Dijkstra über
## (Feld, Blickrichtung, Sternmaske). Kanten: Einzelbefehle (Kosten 1) und –
## mit `allow_loops` – Wiederhole-Blöcke mit 1–3 Befehlen im Block.
## Liefert [] wenn nichts innerhalb von `limit` Befehlen gefunden wird.
func solve(limit: int, allow_loops: bool = true, absolute: bool = false) -> Array:
	if has_specials():
		return []
	var result := _search(start_cell, start_facing, collectibles.keys(), limit, allow_loops, absolute)
	return result["steps"] if bool(result["found"]) else []


## Kosten (Anzahl Befehle) des kürzesten Programms von einem beliebigen Zustand
## aus, oder -1, wenn es innerhalb von `limit` keines gibt. `remaining` sind die
## noch einzusammelnden Zitronen.
func solve_from(cell: Vector2i, facing: int, remaining: Array, limit: int, allow_loops: bool = true, absolute: bool = false) -> int:
	if has_specials() or limit < 0:
		return -1
	var result := _search(cell, facing, remaining, limit, allow_loops, absolute)
	if not bool(result["found"]):
		return -1
	return count_commands(result["steps"])


func _search(from_cell: Vector2i, from_facing: int, stars: Array, limit: int, allow_loops: bool, absolute: bool) -> Dictionary:
	var star_cells: Array = stars.duplicate()
	star_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y * 10 + a.x < b.y * 10 + b.x)
	if star_cells.size() > 11:
		return {"found": false, "steps": []}
	var star_index := {}
	for index in star_cells.size():
		star_index[star_cells[index]] = index
	var required := (1 << star_cells.size()) - 1
	var items := _solver_items(allow_loops, absolute)
	var start_key := _state_key(from_cell, from_facing, 0)
	var best := {start_key: 0}
	var previous := {}
	var buckets: Array = []
	for _i in limit + 1:
		buckets.append([])
	buckets[0].append([from_cell, from_facing, 0])
	for cost in limit + 1:
		var bucket: Array = buckets[cost]
		var cursor := 0
		while cursor < bucket.size():
			var state: Array = bucket[cursor]
			cursor += 1
			var cell: Vector2i = state[0]
			var facing: int = state[1]
			var mask: int = state[2]
			if int(best.get(_state_key(cell, facing, mask), 1 << 30)) != cost:
				continue
			if cell == goal_cell and mask == required:
				return {"found": true, "steps": _rebuild_solution(previous, _state_key(cell, facing, mask))}
			for item in items:
				var item_cost: int = item["cost"]
				if cost + item_cost > limit:
					continue
				var outcome := _apply_item(item, cell, facing, mask, star_index)
				if outcome.is_empty():
					continue
				var next_key := _state_key(outcome["cell"], outcome["facing"], outcome["mask"])
				var next_cost := cost + item_cost
				if next_cost < int(best.get(next_key, 1 << 30)):
					best[next_key] = next_cost
					previous[next_key] = {"from": _state_key(cell, facing, mask), "item": item["program"]}
					buckets[next_cost].append([outcome["cell"], outcome["facing"], outcome["mask"]])
	return {"found": false, "steps": []}


# ------------------------------------------------------------ Hilfe-Leiter

## Pfad des ersten Befehls, nach dem das Programm das Befehlslimit nicht mehr
## einhalten kann (oder der abstürzt). [] wenn kein solcher Befehl existiert,
## das Programm also nur unvollständig ist. Nur für Aufgaben ohne Spezialsteine
## und ohne Zauberspruch; sonst liefert die Funktion [] (Aufrufer nutzt dann die
## gespeicherte Lösung).
func first_off_track(program: Array, limit: int, allow_loops: bool = true, absolute: bool = false) -> Array:
	if has_specials() or not function_body.is_empty():
		return []
	var normalized := normalize_program(program)
	var result := run(normalized)
	var events: Array = result.get("events", [])
	var remaining_cells: Dictionary = collectibles.duplicate()
	var cell: Vector2i = start_cell
	var facing := start_facing
	for index in events.size():
		var event: Dictionary = events[index]
		var path: Array = event.get("path", [])
		if path.is_empty():
			continue
		match str(event.get("type", "")):
			"crash":
				return path
			"turn":
				cell = event.get("from", start_cell)
				facing = int(event.get("facing", 0))
			"move":
				var cells: Array = event.get("cells", [])
				cell = cells[cells.size() - 1]
				facing = int(event.get("facing", 0))
				for collected_cell in event.get("collected", []):
					remaining_cells.erase(collected_cell)
		# Geprüft wird nur nach einem vollständigen Befehl der obersten Ebene
		# (bei einem Wiederhole-Block erst nach dem letzten Durchlauf).
		var next_top := -1
		if index + 1 < events.size():
			var next_path: Array = (events[index + 1] as Dictionary).get("path", [])
			next_top = int(next_path[0]) if not next_path.is_empty() else -1
		if next_top == int(path[0]):
			continue
		var used := count_commands(normalized.slice(0, int(path[0]) + 1))
		var needed := solve_from(cell, facing, remaining_cells.keys(), limit - used, allow_loops, absolute)
		if needed < 0:
			return [int(path[0])]
	return []


func _solver_items(allow_loops: bool, absolute: bool) -> Array:
	var singles: Array = []
	if absolute:
		for name in FACING_NAMES:
			singles.append({"kind": "go", "dir": name})
	else:
		for kind in BASIC_KINDS:
			singles.append({"kind": kind})
	var items: Array = []
	for command in singles:
		items.append({"cost": 1, "program": command})
	if allow_loops:
		var bodies: Array = []
		for first in singles:
			bodies.append([first])
			for second in singles:
				bodies.append([first, second])
				for third in singles:
					bodies.append([first, second, third])
		for body in bodies:
			for times in range(MIN_REPEAT_TIMES, MAX_REPEAT_TIMES + 1):
				items.append({
					"cost": (body as Array).size(),
					"program": {"kind": "repeat", "times": times, "body": body}
				})
	return items


func _apply_item(item: Dictionary, cell: Vector2i, facing: int, mask: int, star_index: Dictionary) -> Dictionary:
	var program: Dictionary = item["program"]
	var commands: Array = []
	var repeats := 1
	if str(program.get("kind", "")) == "repeat":
		commands = program["body"]
		repeats = int(program["times"])
	else:
		commands = [program]
	var current := cell
	var current_facing := facing
	var current_mask := mask
	for _iteration in repeats:
		for command in commands:
			var kind := str(command.get("kind", ""))
			if kind == "left":
				current_facing = (current_facing + 3) % 4
			elif kind == "right":
				current_facing = (current_facing + 1) % 4
			else:
				if kind == "go":
					current_facing = FACING_NAMES.find(str(command.get("dir", "east")))
				var next_cell: Vector2i = current + FACING_VECTORS[current_facing]
				if not in_bounds(next_cell) or walls.has(next_cell):
					return {}
				current = next_cell
				if star_index.has(current):
					current_mask |= 1 << int(star_index[current])
	return {"cell": current, "facing": current_facing, "mask": current_mask}


static func _state_key(cell: Vector2i, facing: int, mask: int) -> int:
	return ((cell.y * GRID_SIZE + cell.x) * 4 + facing) * 4096 + mask


func _rebuild_solution(previous: Dictionary, key: int) -> Array:
	var steps: Array = []
	var cursor := key
	while previous.has(cursor):
		var entry: Dictionary = previous[cursor]
		steps.push_front((entry["item"] as Dictionary).duplicate(true))
		cursor = int(entry["from"])
	return steps


# ------------------------------------------------------------ Hilfen

static func parse_cell(value: Variant) -> Vector2i:
	if value is Vector2i:
		return value
	if value is Dictionary:
		var data := value as Dictionary
		if data.has("x") and data.has("y"):
			return Vector2i(int(data.get("x", -1)), int(data.get("y", -1)))
	elif value is Array:
		var coords := value as Array
		if coords.size() >= 2:
			return Vector2i(int(coords[0]), int(coords[1]))
	return Vector2i(-1, -1)


static func _cell_set(value: Variant) -> Dictionary:
	var result := {}
	if value is Array:
		for entry in (value as Array):
			var cell := parse_cell(entry)
			if cell.x >= 0 and cell.y >= 0 and cell.x < GRID_SIZE and cell.y < GRID_SIZE:
				result[cell] = true
	return result
