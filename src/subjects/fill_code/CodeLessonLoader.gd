class_name CodeLessonLoader
extends RefCounted

const GRID_SIZE := 5
const FACINGS := ["east", "south", "west", "north"]
const MODES := ["move", "collect", "debug", "loop", "parsons", "predict", "trace_path", "tap_path", "modify"]
const MAX_INITIAL_COMMANDS := 20
const TASKS_PER_SESSION := 10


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
		var tasks := _tasks_from_section(by_id[section_id] as Dictionary)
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


static func _tasks_from_section(section: Dictionary) -> Array[Dictionary]:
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
	tasks = _select_tasks(tasks, bool(section.get("ordered", false)))
	tasks.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("level", 1)) < int(b.get("level", 1))
	)
	return tasks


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


static func _normalize_task(raw: Dictionary, section: Dictionary) -> Dictionary:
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
	var solution: Array = []
	var raw_solution: Variant = raw.get("solution", [])
	if raw_solution is Array:
		solution = (raw_solution as Array).duplicate(true)
	var initial_commands: Array[Dictionary] = []
	var raw_initial: Variant = raw.get("initial_commands", [])
	if raw_initial is Array:
		for raw_command in raw_initial:
			if not (raw_command is Dictionary):
				continue
			if initial_commands.size() >= MAX_INITIAL_COMMANDS:
				break
			var kind := str((raw_command as Dictionary).get("kind", "")).to_lower()
			if kind != "forward" and kind != "left" and kind != "right":
				continue
			initial_commands.append({
				"kind": kind,
				"repeat": clampi(int((raw_command as Dictionary).get("repeat", 1)), 1, 4)
			})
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
	var chips: Array[Dictionary] = []
	var raw_chips: Variant = raw.get("chips", [])
	if raw_chips is Array:
		for raw_command in raw_chips:
			if not (raw_command is Dictionary):
				continue
			var kind := str((raw_command as Dictionary).get("kind", "")).to_lower()
			if kind != "forward" and kind != "left" and kind != "right":
				continue
			chips.append({
				"kind": kind,
				"repeat": clampi(int((raw_command as Dictionary).get("repeat", 1)), 1, 4)
			})
	var program: Array[Dictionary] = []
	var raw_program: Variant = raw.get("program", [])
	if raw_program is Array:
		for raw_command in raw_program:
			if not (raw_command is Dictionary):
				continue
			var kind := str((raw_command as Dictionary).get("kind", "")).to_lower()
			if kind != "forward" and kind != "left" and kind != "right":
				continue
			program.append({
				"kind": kind,
				"repeat": clampi(int((raw_command as Dictionary).get("repeat", 1)), 1, 4)
			})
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
		"solution": solution,
		"collectibles": collectibles,
		"initial_commands": initial_commands,
		"max_commands": maxi(1, int(raw.get("max_commands", 8))),
		"chips": chips,
		"program": program,
		"path": path,
		"choices": raw.get("choices", []),
		"answer": str(raw.get("answer", "")),
		"section_id": str(section.get("id", "")),
		"section_title": str(section.get("title", ""))
	}
	return task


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
