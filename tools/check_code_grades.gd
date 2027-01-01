extends SceneTree

# Regressionstest für die Programmier-Klassen 1–4:
# - jede Klasse lädt 10 Aufgaben,
# - Programmleiste, Palette (Vorwärts/Links/Rechts), Spielfeld und „Los!“ sind sichtbar,
# - die Leiste zeigt genau max_commands Felder,
# - Vorwärts füllt ein Feld, „Alles weg“ leert die Leiste (und „Zurück“ holt sie wieder),
# - Fill steht in der Mitte seines Startfelds, auch bei Blickrichtung West.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_grades.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var save_manager := root.get_node_or_null("SaveManager")
	if save_manager == null:
		_finish("SaveManager fehlt.")
		return
	save_manager.complete_profile_setup("Testkind", "neutral", 1)
	save_manager.set_code_tutorials_enabled(false)
	save_manager.set_reduced_motion(true)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	if scene == null:
		_finish("CodeRunner.tscn lädt nicht.")
		return

	for grade in [1, 2, 3, 4]:
		save_manager.set_selected_grade(grade)
		var runner := scene.instantiate()
		root.add_child(runner)
		await process_frame
		await process_frame
		await process_frame
		var tasks: Array = runner.get("_tasks")
		if tasks.size() != 10:
			_errors.append("Klasse %d lädt %d statt 10 Aufgaben." % [grade, tasks.size()])
		var bar: Control = runner.get("program_bar")
		var board: Control = runner.get("board")
		var palette: Dictionary = runner.get("palette_blocks")
		var run_button := runner.get("run_button") as Button
		if bar == null or not bar.visible:
			_errors.append("Klasse %d: Programmleiste ist nicht sichtbar." % grade)
		if board == null or not board.visible:
			_errors.append("Klasse %d: Spielfeld ist nicht sichtbar." % grade)
		if run_button == null or not run_button.visible:
			_errors.append("Klasse %d: „Los!“ fehlt." % grade)
		var first_task: Dictionary = tasks[0] if not tasks.is_empty() else {}
		var absolute := str(first_task.get("controls", "turn")) == "absolute"
		var keys: Array = ["go_north", "go_east", "go_south", "go_west"] if absolute else ["forward", "left", "right"]
		for key in keys:
			var block := palette.get(key) as Button
			if block == null or not block.visible:
				_errors.append("Klasse %d: Befehlsblock %s fehlt." % [grade, key])
			elif block.size.x < 80.0 or block.size.y < 80.0:
				_errors.append("Klasse %d: Befehlsblock %s ist zu klein (%s)." % [grade, key, block.size])
		var limit := int(bar.get("limit")) if bar != null else 0
		if limit != int(first_task.get("max_commands", 0)) and str(first_task.get("mode", "move")) != "debug":
			_errors.append("Klasse %d: Leiste zeigt %d Felder statt %d." % [grade, limit, int(first_task.get("max_commands", 0))])
		var forward := palette.get("go_east" if absolute else "forward") as Button
		if forward != null and str(first_task.get("mode", "move")) in ["move", "collect", "loop"]:
			forward.pressed.emit()
			await process_frame
			if int(bar.call("count")) != 1:
				_errors.append("Klasse %d: Vorwärts fügt keinen Befehl hinzu." % grade)
			runner.call("_on_clear_pressed")
			await process_frame
			if int(bar.call("count")) != 0:
				_errors.append("Klasse %d: Alles-weg leert das Programm nicht." % grade)
			runner.call("_on_undo_pressed")
			await process_frame
			if int(bar.call("count")) != 1:
				_errors.append("Klasse %d: Zurück holt das Programm nicht wieder." % grade)
		if grade == 3:
			# Regression: Fill sitzt auch bei Blickrichtung West in der Feldmitte.
			var west_index := -1
			for task_index in tasks.size():
				var candidate: Dictionary = tasks[task_index]
				if candidate.get("start") == Vector2i(4, 1) and str(candidate.get("facing", "")) == "west":
					west_index = task_index
					break
			if west_index >= 0:
				runner.call("_load_task", west_index)
				await process_frame
				await process_frame
				var cell: Vector2i = runner.get("_player_cell")
				if int(board.get("fill_facing")) != 2:
					_errors.append("Klasse 3: Fill schaut nicht nach Westen.")
				var cell_center: Vector2 = board.call("cell_global_center", cell)
				var fill_center: Vector2 = board.call("fill_global_center")
				if absf(fill_center.x - cell_center.x) > 2.0:
					_errors.append("Klasse 3: Fill sitzt nicht mittig im Startfeld (%s vs %s)." % [fill_center, cell_center])
		runner.queue_free()
		await process_frame
		await process_frame

	_finish("")


func _finish(fatal: String) -> void:
	if not fatal.is_empty():
		_errors.append(fatal)
	if _errors.is_empty():
		print("check_code_grades: OK (Klassen 1–4, Leiste, Palette, Spielfeld, Vorwärts/Alles weg/Zurück)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_grades: " + message)
	quit(1)
