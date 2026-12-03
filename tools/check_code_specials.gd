extends SceneTree

# Prüft die neuen Spezialsteine:
# - Wasser, Eis und Sprungstein werden geladen und gezeichnet,
# - Eisstein friert Wasser, Fill rutscht über Eis,
# - Sprungstein lässt Fill über ein Feld springen,
# - die Spezialsteine-Leiste ist im Tipp- und im Programmmodus sichtbar,
# - die hinterlegten Lösungen funktionieren in der echten CodeRunner-UI.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_specials.gd

const GRID := 5
const DIRECTIONS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var save_manager := root.get_node_or_null("SaveManager")
	if save_manager == null:
		_finish("SaveManager fehlt.")
		return
	save_manager.complete_profile_setup("Testkind", "neutral", 0)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	if scene == null or loader == null:
		_finish("CodeRunner oder CodeLessonLoader lädt nicht.")
		return
	var runner := scene.instantiate()
	root.add_child(runner)
	await process_frame
	await process_frame
	await process_frame

	await _check_tap_section(runner, loader, 1, "Der Fluss")
	await _check_tap_section(runner, loader, 2, "Der breite Fluss")
	await _check_tap_section(runner, loader, 3, "Sprung über den Fluss")
	await _check_code_section(runner, loader)
	_check_all_solutions(runner, loader)

	runner.queue_free()
	_finish("")


func _load_section(runner: Node, loader: Variant, grade: int, section_index: int) -> Array:
	var tasks: Array = loader.load_tasks(grade, section_index)
	if tasks.size() != 10:
		_errors.append("Abschnitt %d/%d hat %d statt 10 Aufgaben." % [grade, section_index, tasks.size()])
		return tasks
	runner.set("_tasks", tasks)
	runner.set("_session_active", true)
	runner.set("_input_locked", false)
	runner.set("_correct", 0)
	runner.set("_mistakes", 0)
	runner.set("_running", false)
	runner.call("_load_task", 0)
	return tasks


func _check_tap_section(runner: Node, loader: Variant, section_index: int, label: String) -> void:
	var tasks := _load_section(runner, loader, 0, section_index)
	if tasks.is_empty():
		return
	await process_frame
	await process_frame
	var task: Dictionary = tasks[0]
	if str(task.get("mode", "")) != "tap_path":
		_errors.append("%s: Modus ist nicht tap_path." % label)
	if not bool(runner.get("_special_row").visible):
		_errors.append("%s: Spezialstein-Leiste ist nicht sichtbar." % label)
	if not (runner.get("_reset_button") as Button).visible:
		_errors.append("%s: Neu-Button fehlt." % label)
	var queue_card := runner.get_node_or_null("RootMargin/VBox/Content/TaskColumn/QueueCard") as Control
	if queue_card != null and queue_card.visible:
		_errors.append("%s: Programmkarte sollte im Tipp-Modus ausgeblendet sein." % label)
	var panel := runner.get("_special_panel") as Control
	if panel == null or not panel.visible:
		_errors.append("%s: Spezialstein-Panel ist nicht sichtbar." % label)
	var water: Dictionary = runner.get("_water")
	var ice: Dictionary = runner.get("_ice")
	var jump: Dictionary = runner.get("_jump_tiles")
	if water.is_empty() and ice.is_empty() and jump.is_empty():
		_errors.append("%s: Keine Spezialfelder geladen." % label)
	if not water.is_empty() or not ice.is_empty() or not jump.is_empty():
		var labels: Array = runner.get("_grid_labels")
		var has_symbol := false
		for grid_label in labels:
			if grid_label is Label and (grid_label as Label).text in ["≈", "❄", "⇧"]:
				has_symbol = true
				break
		if not has_symbol:
			_errors.append("%s: Keine Spezialfeld-Symbole gezeichnet." % label)

	# Falsches Eisstein-Ziel darf nichts verändern.
	var ice_button := (runner.get("_special_buttons") as Dictionary).get("ice") as Button
	var jump_button := (runner.get("_special_buttons") as Dictionary).get("jump") as Button
	if int(task.get("inventory", {}).get("ice", 0)) > 0:
		ice_button.pressed.emit()
		await process_frame
		var player: Vector2i = runner.get("_player_cell")
		var wrong_target := player + Vector2i(0, 1)
		if wrong_target != player and not (runner.get("_water") as Dictionary).has(wrong_target):
			var before := (runner.get("_ice") as Dictionary).size()
			runner.call("_on_tap_path_cell", _index(wrong_target))
			await process_frame
			if (runner.get("_ice") as Dictionary).size() != before:
				_errors.append("%s: Eisstein friert ein Nicht-Wasserfeld ein." % label)
		# Auswahl wieder aufheben.
		ice_button.pressed.emit()
		await process_frame

	# Erster gültiger Stein + Neu-Start setzt Wasser, Eis und Anzahl zurück.
	var solution: Array = task.get("solution", [])
	var first_place: Dictionary = {}
	for raw_action in solution:
		var action: Dictionary = raw_action
		if str(action.get("action", "")) in ["place_ice", "place_jump"]:
			first_place = action
			break
	if not first_place.is_empty():
		# Erst die Schritte bis zur Bank gehen, dann platzieren.
		for raw_action in solution:
			var action: Dictionary = raw_action
			if action == first_place:
				break
			if str(action.get("action", "")) == "move":
				runner.call("_on_tap_path_cell", _index(_cell(action.get("to"))))
				await create_timer(0.35).timeout
		var place_kind := "ice" if str(first_place.get("action", "")) == "place_ice" else "jump"
		var place_button := (runner.get("_special_buttons") as Dictionary).get(place_kind) as Button
		var target := _cell(first_place.get("at"))
		place_button.pressed.emit()
		await process_frame
		runner.call("_on_tap_path_cell", _index(target))
		await process_frame
		var placed := (runner.get("_ice") if place_kind == "ice" else runner.get("_jump_tiles")) as Dictionary
		if not placed.has(target):
			_errors.append("%s: Erster Stein wurde nicht platziert." % label)
		var reset := runner.get("_reset_button") as Button
		reset.pressed.emit()
		await process_frame
		await process_frame
		var restored := (runner.get("_ice") if place_kind == "ice" else runner.get("_jump_tiles")) as Dictionary
		if restored.has(target):
			_errors.append("%s: Neu starten entfernt den platzierten Stein nicht." % label)

	# Hinterlegte Lösung Schritt für Schritt spielen.
	for action in solution:
		if not _session_active(runner):
			break
		var kind := str((action as Dictionary).get("action", ""))
		if kind == "move":
			var target := _cell((action as Dictionary).get("to"))
			var player: Vector2i = runner.get("_player_cell")
			if absi(target.x - player.x) + absi(target.y - player.y) != 1:
				_errors.append("%s: Lösungsschritt ist nicht benachbart." % label)
				break
			runner.call("_on_tap_path_cell", _index(target))
			await create_timer(0.5).timeout
		elif kind == "place_ice":
			var button := (runner.get("_special_buttons") as Dictionary).get("ice") as Button
			if not button.disabled:
				button.pressed.emit()
				await process_frame
			runner.call("_on_tap_path_cell", _index(_cell((action as Dictionary).get("at"))))
			await create_timer(0.1).timeout
		elif kind == "place_jump":
			var button := (runner.get("_special_buttons") as Dictionary).get("jump") as Button
			if not button.disabled:
				button.pressed.emit()
				await process_frame
			runner.call("_on_tap_path_cell", _index(_cell((action as Dictionary).get("at"))))
			await create_timer(0.1).timeout
		else:
			_errors.append("%s: Unbekannte Lösungsaktion %s." % [label, kind])
			break
	await create_timer(1.5).timeout
	if int(runner.get("_correct")) < 1:
		_errors.append("%s: Lösung wurde nicht als richtig gewertet." % label)


func _check_code_section(runner: Node, loader: Variant) -> void:
	var tasks := _load_section(runner, loader, 1, 6)
	if tasks.is_empty():
		return
	await process_frame
	await process_frame
	var task: Dictionary = tasks[0]
	if str(task.get("mode", "")) != "move":
		_errors.append("Code-Fluss: Modus ist nicht move.")
	var queue_card := runner.get_node_or_null("RootMargin/VBox/Content/TaskColumn/QueueCard") as Control
	if queue_card == null or not queue_card.visible:
		_errors.append("Code-Fluss: Programmkarte ist nicht sichtbar.")
	if not bool(runner.get("_special_row").visible):
		_errors.append("Code-Fluss: Spezialstein-Leiste ist nicht sichtbar.")
	var panel := runner.get("_special_panel") as Control
	if panel == null or not panel.visible:
		_errors.append("Code-Fluss: Spezialstein-Panel ist nicht sichtbar.")
	var forward_button := runner.get_node_or_null("RootMargin/VBox/Content/SideColumn/ForwardButton") as Button
	if forward_button == null or not forward_button.visible:
		_errors.append("Code-Fluss: Vorwärts-Knopf fehlt.")
	var solution: Array = task.get("solution", [])
	for raw_command in solution:
		var command: Dictionary = raw_command
		var kind := str(command.get("kind", ""))
		if kind == "forward":
			forward_button.pressed.emit()
		elif kind == "left":
			(runner.get_node("RootMargin/VBox/Content/SideColumn/TurnRow/LeftButton") as Button).pressed.emit()
		elif kind == "right":
			(runner.get_node("RootMargin/VBox/Content/SideColumn/TurnRow/RightButton") as Button).pressed.emit()
		elif kind == "place_ice":
			var ice_button := (runner.get("_special_buttons") as Dictionary).get("ice") as Button
			if ice_button.disabled:
				_errors.append("Code-Fluss: Eisstein-Karte ist deaktiviert.")
				break
			ice_button.pressed.emit()
		elif kind == "place_jump":
			var jump_button := (runner.get("_special_buttons") as Dictionary).get("jump") as Button
			if jump_button.disabled:
				_errors.append("Code-Fluss: Sprungstein-Karte ist deaktiviert.")
				break
			jump_button.pressed.emit()
		await process_frame
	var commands: Array = runner.get("_commands")
	if commands.size() != solution.size():
		_errors.append("Code-Fluss: %d statt %d Befehle gebaut." % [commands.size(), solution.size()])
	(runner.get_node("RootMargin/VBox/Content/SideColumn/RunButton") as Button).pressed.emit()
	await create_timer(2.6).timeout
	if int(runner.get("_correct")) < 1:
		_errors.append("Code-Fluss: Programm wurde nicht als richtig gewertet.")


func _check_all_solutions(runner: Node, loader: Variant) -> void:
	for spec in [[0, 1], [0, 2], [0, 3], [1, 6]]:
		var grade := int(spec[0])
		var section := int(spec[1])
		var tasks: Array = loader.load_tasks(grade, section)
		for index in tasks.size():
			var task: Dictionary = tasks[index]
			runner.set("_tasks", tasks)
			runner.set("_session_active", true)
			runner.set("_input_locked", false)
			runner.call("_load_task", index)
			if str(task.get("mode", "")) == "tap_path":
				_check_tap_solution(runner, task)
			else:
				_check_code_solution(runner, task)


func _check_tap_solution(runner: Node, task: Dictionary) -> void:
	var pos: Vector2i = task.get("start")
	var goal: Vector2i = task.get("goal")
	var water: Dictionary = runner.get("_water")
	var ice: Dictionary = runner.get("_ice")
	var jump: Dictionary = runner.get("_jump_tiles")
	var inventory: Dictionary = task.get("inventory", {})
	var water_left := int(inventory.get("ice", 0))
	var jump_left := int(inventory.get("jump", 0))
	var solution: Array = task.get("solution", [])
	for raw_action in solution:
		var action: Dictionary = raw_action
		var kind := str(action.get("action", ""))
		if kind == "move":
			var target := _cell(action.get("to"))
			var direction := target - pos
			if absi(direction.x) + absi(direction.y) != 1:
				_errors.append("%s: Lösungszug ist nicht benachbart." % task.get("id", "?"))
				return
			runner.set("_player_cell", pos)
			var result: Dictionary = runner.call("_compute_move", pos, direction)
			if not bool(result.get("ok", false)):
				_errors.append("%s: Lösungszug blockiert (%s)." % [task.get("id", "?"), result.get("reason", "")])
				return
			var path: Array = result.get("path", [])
			if path.is_empty():
				_errors.append("%s: Leerer Lösungsweg." % task.get("id", "?"))
				return
			pos = path[path.size() - 1]
		elif kind == "place_ice":
			var target := _cell(action.get("at"))
			if absi(target.x - pos.x) + absi(target.y - pos.y) != 1:
				_errors.append("%s: Eisstein nicht benachbart." % task.get("id", "?"))
				return
			if not water.has(target) or ice.has(target) or water_left <= 0:
				_errors.append("%s: Eisstein-Ziel ungültig." % task.get("id", "?"))
				return
			water.erase(target)
			ice[target] = true
			water_left -= 1
		elif kind == "place_jump":
			var target := _cell(action.get("at"))
			if absi(target.x - pos.x) + absi(target.y - pos.y) != 1:
				_errors.append("%s: Sprungstein nicht benachbart." % task.get("id", "?"))
				return
			runner.set("_player_cell", pos)
			if not bool(runner.call("_is_placeable_jump", target)) or jump_left <= 0:
				_errors.append("%s: Sprungstein-Ziel ungültig." % task.get("id", "?"))
				return
			jump[target] = true
			jump_left -= 1
		else:
			_errors.append("%s: Unbekannte Lösungsaktion." % task.get("id", "?"))
			return
	if pos != goal:
		_errors.append("%s: Tipp-Lösung endet nicht am Ziel (%s)." % [task.get("id", "?"), pos])


func _check_code_solution(runner: Node, task: Dictionary) -> void:
	var pos: Vector2i = task.get("start")
	var goal: Vector2i = task.get("goal")
	var facings := ["east", "south", "west", "north"]
	var facing := facings.find(str(task.get("facing", "east")))
	var water: Dictionary = runner.get("_water")
	var ice: Dictionary = runner.get("_ice")
	var jump: Dictionary = runner.get("_jump_tiles")
	var inventory: Dictionary = task.get("inventory", {})
	var water_left := int(inventory.get("ice", 0))
	var jump_left := int(inventory.get("jump", 0))
	var solution: Array = task.get("solution", [])
	for raw_command in solution:
		var command: Dictionary = raw_command
		var kind := str(command.get("kind", ""))
		var repeat := clampi(int(command.get("repeat", 1)), 1, 4)
		for _step in repeat:
			if kind == "forward":
				runner.set("_player_cell", pos)
				var result: Dictionary = runner.call("_compute_move", pos, DIRECTIONS[facing])
				if not bool(result.get("ok", false)):
					_errors.append("%s: Vorwärts blockiert (%s)." % [task.get("id", "?"), result.get("reason", "")])
					return
				var path: Array = result.get("path", [])
				if path.is_empty():
					_errors.append("%s: Leerer Weg." % task.get("id", "?"))
					return
				pos = path[path.size() - 1]
			elif kind == "left":
				facing = posmod(facing - 1, 4)
			elif kind == "right":
				facing = posmod(facing + 1, 4)
			elif kind == "place_ice":
				var target: Vector2i = pos + DIRECTIONS[facing]
				if not water.has(target) or ice.has(target) or water_left <= 0:
					_errors.append("%s: Eisstein-Ziel ungültig." % task.get("id", "?"))
					return
				water.erase(target)
				ice[target] = true
				water_left -= 1
			elif kind == "place_jump":
				var target: Vector2i = pos + DIRECTIONS[facing]
				runner.set("_player_cell", pos)
				if not bool(runner.call("_is_placeable_jump", target)) or jump_left <= 0:
					_errors.append("%s: Sprungstein-Ziel ungültig." % task.get("id", "?"))
					return
				jump[target] = true
				jump_left -= 1
			else:
				_errors.append("%s: Unbekannter Befehl." % task.get("id", "?"))
				return
	if pos != goal:
		_errors.append("%s: Programm-Lösung endet nicht am Ziel (%s)." % [task.get("id", "?"), pos])


func _session_active(runner: Node) -> bool:
	return bool(runner.get("_session_active")) and not bool(runner.get("_input_locked")) or int(runner.get("_correct")) > 0


func _cell(value: Variant) -> Vector2i:
	if value is Array and (value as Array).size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return Vector2i(-1, -1)


func _index(cell: Vector2i) -> int:
	return cell.y * GRID + cell.x


func _finish(fatal: String) -> void:
	if not fatal.is_empty():
		_errors.append(fatal)
	if _errors.is_empty():
		print("check_code_specials: OK (Wasser, Eis, Rutschen, Sprung, Leisten und Lösungen)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_specials: " + message)
	quit(1)
