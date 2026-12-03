extends SceneTree

# Regressionstest für die bestehenden Programmier-Klassen 1–4:
# - jede Klasse lädt 10 Aufgaben,
# - der normale Programm-Bildschirm bleibt sichtbar (Queue + Befehlsknöpfe),
# - die Rasterfelder zeigen weiterhin Ziel, Mauern und den Pfeil,
# - die unsichtbaren Raster-Buttons überdecken die Felder nicht (leerer
#   Disabled-Stil),
# - Vorwärts und Alles-löschen funktionieren.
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
		var queue_card := runner.get_node_or_null("RootMargin/VBox/Content/TaskColumn/QueueCard") as Control
		if queue_card == null or not queue_card.visible:
			_errors.append("Klasse %d: Befehlsspeicher ist nicht sichtbar." % grade)
		for path in [
			"RootMargin/VBox/Content/SideColumn/ForwardButton",
			"RootMargin/VBox/Content/SideColumn/TurnRow/LeftButton",
			"RootMargin/VBox/Content/SideColumn/TurnRow/RightButton",
			"RootMargin/VBox/Content/SideColumn/LoopButton",
			"RootMargin/VBox/Content/SideColumn/EditRow/UndoButton",
			"RootMargin/VBox/Content/SideColumn/EditRow/ClearButton",
			"RootMargin/VBox/Content/SideColumn/RunButton",
		]:
			var button := runner.get_node_or_null(path) as Button
			if button == null or not button.visible:
				_errors.append("Klasse %d: Befehlsknopf fehlt oder ist unsichtbar: %s" % [grade, path])
		var labels: Array = runner.get("_grid_labels")
		var visible_labels := 0
		for label in labels:
			if label is Label and not (label as Label).text.is_empty():
				visible_labels += 1
		if visible_labels == 0:
			_errors.append("Klasse %d: Keine Rasterbeschriftung sichtbar." % grade)
		var grid_buttons: Array = runner.get("_grid_buttons")
		if grid_buttons.size() != 25:
			_errors.append("Klasse %d: %d statt 25 Rasterflächen." % [grade, grid_buttons.size()])
		for button in grid_buttons:
			if not (button is Button):
				continue
			var grid_button := button as Button
			if not (grid_button.get_theme_stylebox("disabled") is StyleBoxEmpty):
				_errors.append("Klasse %d: Rasterfläche überdeckt das Feld im Disabled-Stil." % grade)
			if grid_button.size.x < 52.0 or grid_button.size.y < 52.0:
				_errors.append("Klasse %d: Rasterfläche ist zu klein." % grade)
		var forward := runner.get_node_or_null("RootMargin/VBox/Content/SideColumn/ForwardButton") as Button
		if forward != null:
			forward.pressed.emit()
			await process_frame
			var commands: Array = runner.get("_commands")
			if commands.size() != 1:
				_errors.append("Klasse %d: Vorwärts fügt keinen Befehl hinzu." % grade)
			runner.call("_on_clear_pressed")
			await process_frame
			commands = runner.get("_commands")
			if not commands.is_empty():
				_errors.append("Klasse %d: Alles-löschen leert das Programm nicht." % grade)
		if grade == 3:
			# Regression: Der Startpfeil muss auch bei Blickrichtung West
			# exakt in der Feldmitte sitzen (Klasse-3-Aufgabe mit Start 4,1).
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
				var player: Vector2i = runner.get("_player_cell")
				var west_labels: Array = runner.get("_grid_labels")
				var west_cells: Array = runner.get("_grid_cells")
				var west_label := west_labels[player.y * 5 + player.x] as Label
				var west_cell := west_cells[player.y * 5 + player.x] as Control
				if absf(west_label.rotation - PI) > 0.02:
					_errors.append("Klasse 3: West-Startpfeil ist nicht nach links gedreht.")
				var label_center := west_label.get_global_transform() * west_label.pivot_offset
				var cell_center := west_cell.get_global_rect().get_center()
				if label_center.distance_to(cell_center) > 2.0:
					_errors.append("Klasse 3: Startpfeil sitzt nicht in der Feldmitte (%s vs %s)." % [label_center, cell_center])
		runner.queue_free()
		await process_frame
		await process_frame

	_finish("")


func _finish(fatal: String) -> void:
	if not fatal.is_empty():
		_errors.append(fatal)
	if _errors.is_empty():
		print("check_code_grades: OK (Klassen 1–4, Raster, Befehlsspeicher, Vorwärts/Löschen)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_grades: " + message)
	quit(1)
