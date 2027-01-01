class_name CodeLessonLoader
extends RefCounted

const GRID_SIZE := 5
const FACINGS := ["east", "south", "west", "north"]
const MODES := ["move", "collect", "debug", "loop", "parsons", "predict", "trace_path", "tap_path", "modify"]
const MAX_INITIAL_COMMANDS := 20
const CONTROLS := ["turn", "absolute"]
const TASKS_PER_SESSION := 10
const MAP_LEVELS := 10


static func get_lesson_path(grade: int) -> String:
	return "res://data/lessons/code_k%d.json" % clampi(grade, 0, 4)


static func get_section_count(grade: int) -> int:
	return _load_sections(clampi(grade, 0, 4)).size()


static func load_tasks(grade: int, preferred_section: int = 0) -> Array[Dictionary]:
	var sections := _load_sections(clampi(grade, 0, 4))
	if sections.is_empty():
		return []
	var section_index := posmod(preferred_section, sections.size())
	return _tasks_from_section(sections[section_index] as Dictionary)


static func get_section_index_by_id(grade: int, section_id: String) -> int:
	var sections := _load_sections(clampi(grade, 0, 4))
	for index in sections.size():
		if str((sections[index] as Dictionary).get("id", "")) == section_id:
			return index
	return -1


static func load_tasks_by_id(grade: int, section_id: String) -> Array[Dictionary]:
	var sections := _load_sections(clampi(grade, 0, 4))
	for section in sections:
		if str(section.get("id", "")) == section_id:
			return _tasks_from_section(section)
	return []


static func load_tasks_from_section(section: Dictionary) -> Array[Dictionary]:
	return _tasks_from_section(section)


static func load_exam_tasks(grade: int, section_ids: Array[String], count: int) -> Array[Dictionary]:
	var sections := _load_sections(clampi(grade, 0, 4))
	var by_id: Dictionary = {}
	for section in sections:
		by_id[str(section.get("id", ""))] = section
	var pools: Array = []
	for section_id in section_ids:
		if not by_id.has(section_id):
			continue
		var tasks := _tasks_from_section(by_id[section_id] as Dictionary, false)
		if not tasks.is_empty():
			tasks.shuffle()
			pools.append(tasks)
	var selected: Array[Dictionary] = []
	var leftovers: Array[Dictionary] = []
	for pool_value in pools:
		var pool: Array = pool_value as Array
		if selected.size() < count and not pool.is_empty():
			selected.append(pool.pop_front() as Dictionary)
		for task_value in pool:
			leftovers.append(task_value as Dictionary)
	leftovers.shuffle()
	while selected.size() < count and not leftovers.is_empty():
		selected.append(leftovers.pop_front())
	selected.shuffle()
	return selected


## `use_map`: Abschnitte mit nummerierten Leveln (`map` 1–10) liefern genau diese
## 10 Aufgaben in fester Reihenfolge; Prüfungen nutzen alle Aufgaben (`false`).
static func _tasks_from_section(section: Dictionary, use_map: bool = true) -> Array[Dictionary]:
	var tasks: Array[Dictionary] = []
	var raw_tasks: Variant = section.get("tasks", [])
	if not (raw_tasks is Array):
		return tasks
	for raw_task in raw_tasks:
		if not (raw_task is Dictionary):
			continue
		var task := _normalize_task(raw_task as Dictionary, section)
		if not task.is_empty():
			tasks.append(task)
	if use_map:
		var mapped := _mapped_tasks(tasks)
		if not mapped.is_empty():
			return mapped
	tasks = _select_tasks(tasks, bool(section.get("ordered", false)))
	tasks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("level", 1)) < int(b.get("level", 1))
	)
	return tasks


## Die Level 1–10 in fester Reihenfolge, oder [] wenn der Abschnitt keine vollständige Karte hat.
static func _mapped_tasks(tasks: Array[Dictionary]) -> Array[Dictionary]:
	var by_number: Dictionary = {}
	for task in tasks:
		var number := int(task.get("map", 0))
		if number >= 1 and number <= MAP_LEVELS:
			by_number[number] = task
	var result: Array[Dictionary] = []
	if by_number.size() != MAP_LEVELS:
		return result
	for number in range(1, MAP_LEVELS + 1):
		result.append(by_number[number])
	return result


## Hat dieser Abschnitt eine feste Level-Karte?
static func section_has_map(section: Dictionary) -> bool:
	var tasks: Array[Dictionary] = []
	var raw_tasks: Variant = section.get("tasks", [])
	if raw_tasks is Array:
		for raw_task in raw_tasks:
			if raw_task is Dictionary:
				var task := _normalize_task(raw_task as Dictionary, section)
				if not task.is_empty():
					tasks.append(task)
	return not _mapped_tasks(tasks).is_empty()


static func _select_tasks(tasks: Array[Dictionary], ordered: bool) -> Array[Dictionary]:
	if tasks.size() > TASKS_PER_SESSION:
		if not ordered:
			tasks.shuffle()
		var selected: Array[Dictionary] = []
		for index in TASKS_PER_SESSION:
			selected.append(tasks[index])
		return selected
	if not ordered:
		tasks.shuffle()
	return tasks


static func _load_sections(grade: int) -> Array[Dictionary]:
	var sections: Array[Dictionary] = []
	var resolved_grade := grade
	while resolved_grade >= 0:
		var path := get_lesson_path(resolved_grade)
		if FileAccess.file_exists(path):
			var file := FileAccess.open(path, FileAccess.READ)
			if file == null:
				break
			var text := file.get_as_text()
			file.close()
			var parsed: Variant = JSON.parse_string(text)
			if not (parsed is Dictionary):
				push_warning("CodeLessonLoader: Ungültiges JSON in " + path)
				break
			var raw_sections: Variant = (parsed as Dictionary).get("sections", [])
			if raw_sections is Array:
				for raw_section in raw_sections:
					if raw_section is Dictionary:
						sections.append((raw_section as Dictionary).duplicate(true))
			break
		resolved_grade -= 1
	if TaskLibrary.is_enabled():
		sections.append_array(TaskLibrary.get_sections("fill_code", clampi(grade, 0, 4)))
	if is_instance_valid(ContentPacks):
		sections = ContentPacks.merge_sections(sections, "fill_code", clampi(grade, 0, 4))
	return sections


## Macht aus einem gebauten Level (`SaveManager.get_code_my_levels`) eine spielbare Aufgabe.
static func task_from_my_level(level: Dictionary) -> Dictionary:
	var collectibles: Array = level.get("collectibles", [])
	var raw := {
		"id": str(level.get("id", "my_level")),
		"type": "code",
		"mode": "collect" if not collectibles.is_empty() else "move",
		"level": 2,
		"prompt": "Dein Level „%s“: Bring Fill zum Ziel." % str(level.get("name", "Mein Level")),
		"spoken": "Dein Level %s. Bring Fill zum Ziel." % str(level.get("name", "Mein Level")),
		"hint": "Das hast du selbst gebaut. Plane den Weg und starte das Programm.",
		"start": level.get("start", {}),
		"goal": level.get("goal", {}),
		"facing": str(level.get("facing", "east")),
		"walls": level.get("walls", []),
		"water": level.get("water", []),
		"collectibles": collectibles,
		"solution": level.get("solution", []),
		"par": int(level.get("par", 0)),
		"max_commands": int(level.get("max_commands", 8))
	}
	var section := {"id": "code_my_levels", "title": "Meine Level"}
	return _normalize_single(raw, section)


static func _normalize_task(raw: Dictionary, section: Dictionary) -> Dictionary:
	# Mehrere Gärten (`starts`): jede Variante wird einzeln normalisiert; die Aufgabe
	# selbst ist der erste Garten und trägt alle unter `variants`.
	var starts: Variant = raw.get("starts", null)
	if starts is Array and (starts as Array).size() > 1:
		var variants: Array = []
		for merged in CodeSimulator.variant_tasks(raw):
			var variant := _normalize_single(merged as Dictionary, section)
			if variant.is_empty():
				return {}
			variants.append(variant)
		if variants.size() < 2:
			return {}
		var base: Dictionary = (variants[0] as Dictionary).duplicate(true)
		base["variants"] = variants
		return base
	return _normalize_single(raw, section)


static func _normalize_single(raw: Dictionary, section: Dictionary) -> Dictionary:
	var start := _parse_cell(raw.get("start", null))
	var goal := _parse_cell(raw.get("goal", null))
	if start.x < 0 or goal.x < 0 or start == goal:
		return {}
	if start.x >= GRID_SIZE or start.y >= GRID_SIZE or goal.x >= GRID_SIZE or goal.y >= GRID_SIZE:
		return {}
	var facing := str(raw.get("facing", "east")).to_lower()
	if not FACINGS.has(facing):
		facing = "east"
	var walls: Array[Vector2i] = []
	var raw_walls: Variant = raw.get("walls", [])
	if raw_walls is Array:
		for raw_wall in raw_walls:
			var wall := _parse_cell(raw_wall)
			if wall.x < 0 or wall.x >= GRID_SIZE or wall.y < 0 or wall.y >= GRID_SIZE:
				continue
			if wall == start or wall == goal or walls.has(wall):
				continue
			walls.append(wall)
	var level := clampi(int(raw.get("level", section.get("level", 1))), 1, 5)
	var mode := str(raw.get("mode", section.get("mode", "move"))).to_lower()
	if not MODES.has(mode):
		mode = "move"
	var hint := str(raw.get("hint", section.get("hint", ""))).strip_edges()
	if hint.is_empty():
		hint = "Baue dein Programm Schritt für Schritt."
	var collectibles: Array[Vector2i] = []
	var raw_collectibles: Variant = raw.get("collectibles", [])
	if raw_collectibles is Array:
		for raw_collectible in raw_collectibles:
			var collectible := _parse_cell(raw_collectible)
			if collectible.x < 0 or collectible.x >= GRID_SIZE or collectible.y < 0 or collectible.y >= GRID_SIZE:
				continue
			if collectible == start or collectible == goal or walls.has(collectible) or collectibles.has(collectible):
				continue
			collectibles.append(collectible)
	if mode == "collect" and collectibles.is_empty():
		mode = "move"
	var special_used := {}
	for cell in walls:
		special_used[cell] = true
	special_used[start] = true
	special_used[goal] = true
	for cell in collectibles:
		special_used[cell] = true
	var water := _parse_special_cells(raw.get("water", []), special_used)
	var ice := _parse_special_cells(raw.get("ice", []), special_used)
	var jump_tiles := _parse_special_cells(raw.get("jump", []), special_used)
	var inventory_value: Variant = raw.get("inventory", {})
	var inventory := {"jump": 0, "ice": 0}
	if inventory_value is Dictionary:
		inventory["jump"] = clampi(int((inventory_value as Dictionary).get("jump", 0)), 0, 9)
		inventory["ice"] = clampi(int((inventory_value as Dictionary).get("ice", 0)), 0, 9)
	var keys := _parse_special_cells(raw.get("keys", []), special_used)
	var doors := _parse_special_cells(raw.get("doors", []), special_used)
	var switches := _parse_special_cells(raw.get("switches", []), special_used)
	var bridges := _parse_special_cells(raw.get("bridges", []), special_used)
	var fox_path: Array[Vector2i] = []
	var raw_fox: Variant = raw.get("fox_path", [])
	if raw_fox is Array:
		for raw_fox_cell in (raw_fox as Array):
			var fox_cell := _parse_cell(raw_fox_cell)
			if fox_cell.x >= 0 and fox_cell.x < GRID_SIZE and fox_cell.y >= 0 and fox_cell.y < GRID_SIZE:
				fox_path.append(fox_cell)
	var world := "winter" if str(raw.get("world", section.get("world", "garden"))) == "winter" else "garden"
	var wait_allowed := bool(raw.get("wait", section.get("wait", false))) and not fox_path.is_empty()
	var solution: Array = []
	var raw_solution: Variant = raw.get("solution", [])
	if raw_solution is Array:
		solution = (raw_solution as Array).duplicate(true)
	var initial_commands: Array = _parse_program(raw.get("initial_commands", []))
	if mode == "debug" and initial_commands.is_empty():
		mode = "move"
	var prompt := str(raw.get("prompt", section.get("instruction", "Bringe Fill zum Ziel."))).strip_edges()
	if prompt.is_empty():
		prompt = "Bringe Fill zum Ziel."
	var spoken := str(raw.get("spoken", prompt)).strip_edges()
	if spoken.is_empty():
		spoken = prompt
	if mode == "modify":
		mode = "debug"
	var chips: Array = _parse_program(raw.get("chips", []))
	var program: Array = _parse_program(raw.get("program", []))
	var controls := str(raw.get("controls", section.get("controls", "turn"))).to_lower()
	if not CONTROLS.has(controls):
		controls = "turn"
	var loops := bool(raw.get("loops", section.get("loops", true)))
	var until_goal := bool(raw.get("until_goal", section.get("until_goal", false)))
	var conditions: Array = []
	var raw_conditions: Variant = raw.get("conditions", section.get("conditions", []))
	if raw_conditions is Array:
		for cond in (raw_conditions as Array):
			if str(cond) in CodeSimulator.CONDITIONS and not conditions.has(str(cond)):
				conditions.append(str(cond))
	var function_body: Array = _parse_program(raw.get("function", section.get("function", [])))
	var path: Array[Vector2i] = []
	var raw_path: Variant = raw.get("path", [])
	if raw_path is Array:
		for raw_cell in raw_path:
			var parsed := _parse_cell(raw_cell)
			if parsed.x >= 0 and parsed.x < GRID_SIZE and parsed.y >= 0 and parsed.y < GRID_SIZE:
				path.append(parsed)
	var task := {
		"id": str(raw.get("id", "")),
		"type": "code",
		"mode": mode,
		"level": level,
		"prompt": prompt,
		"spoken": spoken,
		"hint": hint,
		"start": start,
		"goal": goal,
		"facing": facing,
		"walls": walls,
		"water": water,
		"ice": ice,
		"jump": jump_tiles,
		"inventory": inventory,
		"keys": keys,
		"doors": doors,
		"switches": switches,
		"bridges": bridges,
		"fox_path": fox_path,
		"world": world,
		"wait": wait_allowed,
		"solution": solution,
		"controls": controls,
		"loops": loops,
		"until_goal": until_goal,
		"conditions": conditions,
		"variants": [],
		"function": function_body,
		"solution_function": _parse_program(raw.get("solution_function", [])),
		"function_limit": clampi(int(raw.get("function_limit", section.get("function_limit", 0))), 0, 6),
		"par": maxi(0, int(raw.get("par", 0))),
		"map": clampi(int(raw.get("map", 0)), 0, 99),
		"collectibles": collectibles,
		"initial_commands": initial_commands,
		"max_commands": maxi(1, int(raw.get("max_commands", 8))),
		"chips": chips,
		"program": program,
		"path": path,
		"choices": raw.get("choices", []),
		"answer": str(raw.get("answer", "")),
		"section_id": str(section.get("id", "")),
		"section_title": str(section.get("title", "")),
		"section_story": str(section.get("story", "")).strip_edges(),
		"section_story_done": str(section.get("story_done", "")).strip_edges()
	}
	return task


## Liest eine Befehlsliste (Altformat oder Blöcke) und begrenzt sie.
static func _parse_program(raw_value: Variant) -> Array:
	if not (raw_value is Array):
		return []
	var program := CodeSimulator.normalize_program(raw_value as Array)
	var limited: Array = []
	var used := 0
	for command in program:
		var cost := CodeSimulator.count_commands([command])
		if used + cost > MAX_INITIAL_COMMANDS:
			break
		used += cost
		limited.append(command)
	return limited


static func _parse_special_cells(raw_value: Variant, used: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	if not (raw_value is Array):
		return cells
	for raw_cell in (raw_value as Array):
		var cell := _parse_cell(raw_cell)
		if cell.x < 0 or cell.x >= GRID_SIZE or cell.y < 0 or cell.y >= GRID_SIZE:
			continue
		if used.has(cell) or cells.has(cell):
			continue
		cells.append(cell)
		used[cell] = true
	return cells


static func _parse_cell(value: Variant) -> Vector2i:
	if value is Dictionary:
		var data := value as Dictionary
		if data.has("x") and data.has("y"):
			return Vector2i(int(data.get("x", -1)), int(data.get("y", -1)))
		return Vector2i(-1, -1)
	if value is Array:
		var coords := value as Array
		if coords.size() >= 2:
			return Vector2i(int(coords[0]), int(coords[1]))
	return Vector2i(-1, -1)
