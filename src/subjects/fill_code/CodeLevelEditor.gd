class_name CodeLevelEditor
extends Control

## „Bau dein Level“: Kinder setzen Fill, Limonadenglas, Büsche, Zitronen und Teiche
## auf das 5×5-Feld. Gespeichert wird nur, was der Löser schafft. Der Name besteht
## aus vorgegebenen Wörtern (keine Freitexte, keine Moderation nötig).

signal closed
signal play_requested(level: Dictionary)

const TOOLS := [
	{"id": "fill", "label": "Fill"},
	{"id": "goal", "label": "Glas"},
	{"id": "bush", "label": "Busch"},
	{"id": "lemon", "label": "Zitrone"},
	{"id": "water", "label": "Teich"},
	{"id": "erase", "label": "Weg damit"},
]
const NAME_ADJECTIVES := ["Bunter", "Schneller", "Kleiner", "Lustiger", "Geheimer", "Sonniger", "Fröhlicher", "Wilder"]
const NAME_NOUNS := ["Garten", "Weg", "Pfad", "Hof", "Park", "Trick", "Zauber", "Irrgarten"]
const MAX_OBSTACLES := 12
const MAX_LEMONS := 4
const SOLVER_LIMIT := 12
const PAPER := Color("#FFFBEF")

var start_cell := Vector2i(0, 0)
var goal_cell := Vector2i(4, 4)
var facing := 0
var walls: Dictionary = {}
var water: Dictionary = {}
var lemons: Dictionary = {}
var tool_id := "fill"
var adjective_index := 0
var noun_index := 0

var board: CodeBoard
var message_label: Label
var name_button: Button
var save_button: Button
var tool_buttons: Dictionary = {}
var list_button: Button
var _tools_panel: Control
var _list_panel: Control
var _list_box: VBoxContainer
var _export_label: Label


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 120
	visible = false
	var dim := ColorRect.new()
	dim.color = Color(0.17, 0.12, 0.07, 0.48)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1120, 640)
	card.add_theme_stylebox_override("panel", CodeProgramBar.paper_style(32, 22, 16, PAPER))
	CodeStyle.tape(card, CodeStyle.TAPE_TEAL, 51)
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var title := Label.new()
	title.text = "Bau dein Level!"
	FillTheme.style_title(title, 32, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(row)
	board = CodeBoard.new()
	board.interactive = true
	board.custom_minimum_size = Vector2(470, 470)
	board.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	board.cell_pressed.connect(_on_cell_pressed)
	row.add_child(board)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	_tools_panel = _build_tools_panel()
	right.add_child(_tools_panel)
	_list_panel = _build_list_panel()
	_list_panel.visible = false
	right.add_child(_list_panel)
	message_label = Label.new()
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.custom_minimum_size = Vector2(0, 52)
	FillTheme.style_label(message_label, 18, FillTheme.TEAL_DEEP, true)
	box.add_child(message_label)
	_refresh_board()
	_refresh_tools()


func _make_button(text: String, color: Color, text_color: Color, size: Vector2, font_size: int = 20) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(button, color, text_color, 18)
	FillTheme.style_button_text(button, font_size, text_color)
	return button


func _build_tools_panel() -> Control:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 8)
	var hint := Label.new()
	hint.text = "Wähle ein Werkzeug und tippe auf ein Feld."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 18, FillTheme.MUTED, false)
	panel.add_child(hint)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	panel.add_child(grid)
	for tool in TOOLS:
		var button := _make_button(str(tool["label"]), FillTheme.WHITE, FillTheme.TEAL_DEEP, Vector2(150, 72))
		button.pressed.connect(_on_tool_pressed.bind(str(tool["id"])))
		grid.add_child(button)
		tool_buttons[str(tool["id"])] = button
	var name_row := HBoxContainer.new()
	name_row.add_theme_constant_override("separation", 8)
	panel.add_child(name_row)
	var name_label := Label.new()
	name_label.text = "Name:"
	FillTheme.style_label(name_label, 18, FillTheme.INK, true)
	name_row.add_child(name_label)
	name_button = _make_button("", FillTheme.WHITE, FillTheme.TEAL_DEEP, Vector2(300, 64))
	name_button.pressed.connect(_on_name_pressed)
	name_row.add_child(name_button)
	save_button = _make_button("Prüfen und speichern", FillTheme.SUCCESS, FillTheme.WHITE, Vector2(0, 70), 22)
	save_button.pressed.connect(_on_save_pressed)
	panel.add_child(save_button)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	panel.add_child(bottom)
	list_button = _make_button("Meine Level", Color("#E4E9EC"), FillTheme.INK, Vector2(210, 64))
	list_button.pressed.connect(_on_list_pressed)
	bottom.add_child(list_button)
	var back := _make_button("Zurück", Color("#E4E9EC"), FillTheme.INK, Vector2(150, 64))
	back.name = "BackButton"
	back.pressed.connect(_on_back_pressed)
	bottom.add_child(back)
	return panel


func _build_list_panel() -> Control:
	var panel := VBoxContainer.new()
	panel.add_theme_constant_override("separation", 8)
	var title := Label.new()
	title.text = "Meine Level"
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	panel.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 300)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(scroll)
	_list_box = VBoxContainer.new()
	_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_list_box)
	_export_label = Label.new()
	_export_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_export_label, 16, FillTheme.MUTED, false)
	panel.add_child(_export_label)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 8)
	panel.add_child(bottom)
	var export_button := _make_button("Für Mama/Papa", FillTheme.WHITE, FillTheme.TEAL_DEEP, Vector2(210, 64))
	export_button.name = "ExportButton"
	export_button.pressed.connect(_on_export_pressed)
	bottom.add_child(export_button)
	var back := _make_button("Zurück zum Bauen", Color("#E4E9EC"), FillTheme.INK, Vector2(240, 64), 19)
	back.pressed.connect(_on_list_back_pressed)
	bottom.add_child(back)
	return panel


# ------------------------------------------------------------ Öffentliche API

func open_editor() -> void:
	reset_level()
	_show_list(false)
	visible = true
	message_label.text = "Setze Fill und das Glas. Dann prüfe, ob dein Level lösbar ist."
	save_button.grab_focus()


func close_editor() -> void:
	visible = false


func reset_level() -> void:
	start_cell = Vector2i(0, 0)
	goal_cell = Vector2i(4, 4)
	facing = 0
	walls.clear()
	water.clear()
	lemons.clear()
	tool_id = "fill"
	_refresh_board()
	_refresh_tools()


## Wendet das aktuelle Werkzeug auf ein Feld an (auch für Tests).
func apply_tool(cell: Vector2i) -> void:
	if cell.x < 0 or cell.y < 0 or cell.x >= CodeSimulator.GRID_SIZE or cell.y >= CodeSimulator.GRID_SIZE:
		return
	match tool_id:
		"fill":
			if cell == start_cell:
				facing = (facing + 1) % 4
			elif cell != goal_cell:
				start_cell = cell
				_clear_cell(cell)
		"goal":
			if cell != start_cell:
				goal_cell = cell
				_clear_cell(cell)
		"bush":
			if cell == start_cell or cell == goal_cell:
				message_label.text = "Dort stehen Fill und das Glas."
			elif walls.has(cell):
				walls.erase(cell)
			elif walls.size() + water.size() >= MAX_OBSTACLES:
				message_label.text = "Mehr Hindernisse passen nicht ins Feld."
			else:
				_clear_cell(cell)
				walls[cell] = true
		"water":
			if cell == start_cell or cell == goal_cell:
				message_label.text = "Dort stehen Fill und das Glas."
			elif water.has(cell):
				water.erase(cell)
			elif walls.size() + water.size() >= MAX_OBSTACLES:
				message_label.text = "Mehr Hindernisse passen nicht ins Feld."
			else:
				_clear_cell(cell)
				water[cell] = true
		"lemon":
			if cell == start_cell or cell == goal_cell:
				message_label.text = "Dort stehen Fill und das Glas."
			elif lemons.has(cell):
				lemons.erase(cell)
			elif lemons.size() >= MAX_LEMONS:
				message_label.text = "Mehr als %d Zitronen sind zu viel." % MAX_LEMONS
			else:
				_clear_cell(cell)
				lemons[cell] = true
		"erase":
			_clear_cell(cell)
	_refresh_board()


## Löst das Level und liefert {"ok": bool, "solution": Array, "message": String}.
func check_level() -> Dictionary:
	var sim := CodeSimulator.from_task(_task_for_solver())
	var solution := sim.solve(SOLVER_LIMIT, true, false)
	if solution.is_empty():
		return {"ok": false, "solution": [], "message": "Fill kommt so nicht ans Ziel. Mach den Weg frei oder setze das Glas anders."}
	return {"ok": true, "solution": solution, "message": ""}


## Prüft und speichert das Level. Liefert das gespeicherte Level oder {}.
func save_level() -> Dictionary:
	var result := check_level()
	if not bool(result.get("ok", false)):
		message_label.text = str(result.get("message", ""))
		SFXManager.play_error()
		return {}
	if SaveManager.get_code_my_levels().size() >= SaveManager.CODE_MY_LEVEL_LIMIT:
		message_label.text = "Du hast schon %d Level. Lösche in „Meine Level“ eines, dann ist wieder Platz." % SaveManager.CODE_MY_LEVEL_LIMIT
		SFXManager.play_error()
		return {}
	var solution: Array = result["solution"]
	var par := CodeSimulator.count_commands(solution)
	var level := {
		"id": "my_%d_%d" % [int(Time.get_unix_time_from_system()), randi() % 100000],
		"name": current_name(),
		"start": _cell_json(start_cell),
		"goal": _cell_json(goal_cell),
		"facing": CodeSimulator.FACING_NAMES[facing],
		"walls": _cells_json(walls),
		"water": _cells_json(water),
		"collectibles": _cells_json(lemons),
		"solution": solution,
		"par": par,
		"max_commands": clampi(par + 2, 3, 20)
	}
	if not SaveManager.add_code_my_level(level):
		message_label.text = "Das Level konnte nicht gespeichert werden."
		return {}
	message_label.text = "Super! „%s“ ist gespeichert. Das kürzeste Programm braucht %d Befehle." % [level["name"], par]
	SFXManager.play_code("code_goal", "success")
	_refresh_list()
	return level


func current_name() -> String:
	return "%s %s" % [NAME_ADJECTIVES[adjective_index % NAME_ADJECTIVES.size()], NAME_NOUNS[noun_index % NAME_NOUNS.size()]]


func export_pack(target_dir: String = "user://exports") -> Dictionary:
	var levels := SaveManager.get_code_my_levels()
	if levels.is_empty():
		return {"ok": false, "message": "Baue zuerst ein Level."}
	var tasks: Array = []
	for level in levels:
		var data: Dictionary = level
		tasks.append({
			"id": str(data.get("id", "")),
			"type": "code",
			"mode": "collect" if not (data.get("collectibles", []) as Array).is_empty() else "move",
			"level": 2,
			"prompt": "Bring Fill zum Ziel: %s." % str(data.get("name", "")),
			"spoken": "Bring Fill zum Ziel.",
			"hint": "Plane den Weg und starte das Programm.",
			"start": data.get("start", {}),
			"goal": data.get("goal", {}),
			"facing": str(data.get("facing", "east")),
			"walls": data.get("walls", []),
			"water": data.get("water", []),
			"collectibles": data.get("collectibles", []),
			"solution": data.get("solution", []),
			"par": int(data.get("par", 1)),
			"max_commands": int(data.get("max_commands", 8))
		})
	var section := {
		"id": "code_my_levels_pack",
		"title": "Meine Level",
		"type": "code",
		"instruction": "Von einem Kind gebaute Level.",
		"level": 2,
		"mode": "move",
		"tasks": tasks
	}
	var profile: Variant = SaveManager.get_root("profile", {})
	var author := str((profile as Dictionary).get("name", "")) if profile is Dictionary else ""
	var payload := ContentPacks.build_pack_from_section("fill_code", clampi(SaveManager.get_selected_grade(), 1, 4), section, "Meine Level", author)
	if payload.is_empty():
		return {"ok": false, "message": "Das Paket ist ungültig."}
	DirAccess.make_dir_recursive_absolute(target_dir)
	return ContentPacks.save_pack_to(payload, "%s/meine_level.fillpack.json" % target_dir)


# ------------------------------------------------------------ Intern

func _task_for_solver() -> Dictionary:
	# Teiche sind ohne Eissteine wie Hindernisse; so findet der Löser denselben Weg wie im Spiel.
	var blocked := walls.duplicate()
	for cell in water:
		blocked[cell] = true
	return {
		"start": start_cell, "goal": goal_cell, "facing": CodeSimulator.FACING_NAMES[facing],
		"walls": blocked.keys(), "collectibles": lemons.keys()
	}


func _clear_cell(cell: Vector2i) -> void:
	walls.erase(cell)
	water.erase(cell)
	lemons.erase(cell)


func _cell_json(cell: Vector2i) -> Dictionary:
	return {"x": cell.x, "y": cell.y}


func _cells_json(cells: Dictionary) -> Array:
	var result: Array = []
	var sorted_cells: Array = cells.keys()
	sorted_cells.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.y * 10 + a.x < b.y * 10 + b.x)
	for cell in sorted_cells:
		result.append(_cell_json(cell))
	return result


func _refresh_board() -> void:
	if board == null:
		return
	board.motion_enabled = false
	board.setup({
		"start": start_cell, "goal": goal_cell, "facing": CodeSimulator.FACING_NAMES[facing],
		"walls": walls.keys(), "water": water.keys(), "collectibles": lemons.keys()
	})
	board.queue_redraw()


func _refresh_tools() -> void:
	for id in tool_buttons:
		var button: Button = tool_buttons[id]
		var active: bool = str(id) == tool_id
		CodeStyle.button(button, FillTheme.TEAL_DEEP if active else FillTheme.WHITE, FillTheme.WHITE if active else FillTheme.TEAL_DEEP, 18)
		FillTheme.style_button_text(button, 20, FillTheme.WHITE if active else FillTheme.TEAL_DEEP)
	if name_button != null:
		name_button.text = current_name()
	if list_button != null:
		list_button.text = "Meine Level (%d)" % SaveManager.get_code_my_levels().size()


func _show_list(show: bool) -> void:
	_tools_panel.visible = not show
	_list_panel.visible = show
	if show:
		_refresh_list()


func _refresh_list() -> void:
	_refresh_tools()
	if _list_box == null:
		return
	for child in _list_box.get_children():
		_list_box.remove_child(child)
		child.queue_free()
	var levels := SaveManager.get_code_my_levels()
	if levels.is_empty():
		var empty := Label.new()
		empty.text = "Noch kein Level gebaut."
		FillTheme.style_label(empty, 18, FillTheme.MUTED, false)
		_list_box.add_child(empty)
	for level in levels:
		var data: Dictionary = level
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		_list_box.add_child(row)
		var label := Label.new()
		label.text = str(data.get("name", "Level"))
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		FillTheme.style_label(label, 20, FillTheme.INK, true)
		row.add_child(label)
		var play := _make_button("Spielen", FillTheme.SUCCESS, FillTheme.WHITE, Vector2(130, 64))
		play.pressed.connect(_on_play_pressed.bind(data))
		row.add_child(play)
		var remove := _make_button("Weg", FillTheme.WHITE, FillTheme.ERROR, Vector2(90, 64))
		remove.pressed.connect(_on_remove_pressed.bind(str(data.get("id", ""))))
		row.add_child(remove)


func _on_cell_pressed(cell: Vector2i) -> void:
	if not visible or _list_panel.visible:
		return
	SFXManager.play_code("code_block_place", "click")
	message_label.text = ""
	apply_tool(cell)


func _on_tool_pressed(id: String) -> void:
	SFXManager.play_click()
	tool_id = id
	message_label.text = ""
	_refresh_tools()


func _on_name_pressed() -> void:
	SFXManager.play_click()
	adjective_index = (adjective_index + 1) % NAME_ADJECTIVES.size()
	if adjective_index == 0:
		noun_index = (noun_index + 1) % NAME_NOUNS.size()
	_refresh_tools()


func _on_save_pressed() -> void:
	SFXManager.play_click()
	save_level()


func _on_list_pressed() -> void:
	SFXManager.play_click()
	_show_list(true)


func _on_list_back_pressed() -> void:
	SFXManager.play_click()
	_show_list(false)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	close_editor()
	closed.emit()


func _on_play_pressed(level: Dictionary) -> void:
	SFXManager.play_click()
	close_editor()
	play_requested.emit(level)


func _on_remove_pressed(level_id: String) -> void:
	SFXManager.play_click()
	SaveManager.remove_code_my_level(level_id)
	_refresh_list()


func _on_export_pressed() -> void:
	SFXManager.play_click()
	var result := export_pack()
	_export_label.text = str(result.get("message", ""))
