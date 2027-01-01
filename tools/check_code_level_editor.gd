extends SceneTree

# Prüft „Bau dein Level“ (CodeLevelEditor):
# - Werkzeuge setzen, drehen, verschieben und radieren Felder, Grenzen greifen,
# - unlösbare Level werden abgelehnt und nicht gespeichert,
# - lösbare Level werden mit Namen aus Wörtern, par und max_commands gespeichert,
# - jedes Kind hat seine eigenen Level, es gibt höchstens 12, Löschen funktioniert,
# - Eltern-Paket (ContentPacks) ist gültig,
# - die Level-Karte hat den Knopf „Level bauen“, der den Editor öffnet,
# - ein gebautes Level lässt sich im Runner lösen, ohne Sterne/Bonus/Fortschritt.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_level_editor.gd

var _errors: Array[String] = []
var _save: Node
var _editor: Control


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _wait_until(callable: Callable, seconds: float = 12.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _tap(tool_id: String, x: int, y: int) -> void:
	_editor.set("tool_id", tool_id)
	_editor.call("apply_tool", Vector2i(x, y))


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Erstes", "neutral", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(2)
	_editor = (load("res://src/subjects/fill_code/CodeLevelEditor.gd") as GDScript).new()
	root.add_child(_editor)
	await process_frame
	_editor.call("open_editor")
	await process_frame

	# 1) Werkzeuge
	_tap("fill", 0, 0)
	_expect(int(_editor.get("facing")) == 1, "Fill drehen: Blickrichtung %d statt 1." % int(_editor.get("facing")))
	_tap("fill", 2, 1)
	_expect(_editor.get("start_cell") == Vector2i(2, 1), "Fill lässt sich nicht verschieben.")
	_tap("goal", 4, 4)
	_tap("goal", 2, 1)
	_expect(_editor.get("goal_cell") == Vector2i(4, 4), "Das Glas steht auf Fill.")
	_tap("bush", 1, 1)
	_expect((_editor.get("walls") as Dictionary).has(Vector2i(1, 1)), "Busch wird nicht gesetzt.")
	_tap("bush", 1, 1)
	_expect(not (_editor.get("walls") as Dictionary).has(Vector2i(1, 1)), "Busch lässt sich nicht wegtippen.")
	_tap("bush", 2, 1)
	_expect(not (_editor.get("walls") as Dictionary).has(Vector2i(2, 1)), "Busch steht auf Fill.")
	_tap("lemon", 3, 3)
	_tap("water", 3, 3)
	_expect((_editor.get("water") as Dictionary).has(Vector2i(3, 3)) and not (_editor.get("lemons") as Dictionary).has(Vector2i(3, 3)), "Teich ersetzt die Zitrone nicht.")
	_tap("erase", 3, 3)
	_expect((_editor.get("water") as Dictionary).is_empty(), "Radierer entfernt den Teich nicht.")
	for x in 5:
		_tap("lemon", x, 0)
	_expect((_editor.get("lemons") as Dictionary).size() == 4, "Zitronen sind nicht auf 4 begrenzt (%d)." % (_editor.get("lemons") as Dictionary).size())
	_editor.call("reset_level")
	var obstacles := 0
	for y in 5:
		for x in 5:
			if Vector2i(x, y) in [Vector2i(0, 0), Vector2i(4, 4)]:
				continue
			_tap("bush", x, y)
			obstacles = (_editor.get("walls") as Dictionary).size()
	_expect(obstacles == 12, "Hindernisse sind nicht auf 12 begrenzt (%d)." % obstacles)

	# 2) Unlösbar wird abgelehnt
	_editor.call("reset_level")
	for cell in [Vector2i(3, 4), Vector2i(4, 3)]:
		_tap("bush", cell.x, cell.y)
	var rejected: Dictionary = _editor.call("save_level")
	_expect(rejected.is_empty(), "Unlösbares Level wird gespeichert.")
	_expect((_save.call("get_code_my_levels") as Array).is_empty(), "Unlösbares Level steht in der Liste.")
	_expect(not bool((_editor.call("check_level") as Dictionary).get("ok", true)), "check_level hält das Level für lösbar.")

	# 3) Lösbar wird gespeichert
	_editor.call("reset_level")
	_tap("fill", 0, 0)
	_tap("fill", 0, 0)
	_tap("fill", 0, 0)
	_tap("fill", 0, 0)
	_tap("bush", 2, 0)
	_tap("bush", 2, 1)
	_tap("lemon", 1, 3)
	_tap("water", 3, 3)
	_editor.call("_on_name_pressed")
	var level: Dictionary = _editor.call("save_level")
	_expect(not level.is_empty(), "Lösbares Level wird nicht gespeichert (%s)." % (_editor.get("message_label") as Label).text)
	var stored: Array = _save.call("get_code_my_levels")
	_expect(stored.size() == 1, "%d Level gespeichert statt 1." % stored.size())
	if not level.is_empty():
		var words := str(level.get("name", "")).split(" ")
		_expect(words.size() == 2 and (_editor.NAME_ADJECTIVES as Array).has(words[0]) and (_editor.NAME_NOUNS as Array).has(words[1]), "Levelname „%s“ stammt nicht aus den vorgegebenen Wörtern." % level.get("name"))
		var solution: Array = level.get("solution", [])
		_expect(int(level.get("par", 0)) == CodeSimulator.count_commands(solution), "par stimmt nicht zur Lösung.")
		_expect(int(level.get("max_commands", 0)) == int(level.get("par", 0)) + 2, "max_commands ist nicht par + 2.")
		var water_task := CodeSimulator.from_task((load("res://src/subjects/fill_code/CodeLessonLoader.gd") as GDScript).call("task_from_my_level", level))
		_expect(bool(water_task.run(CodeSimulator.normalize_program(solution)).get("success", false)), "Die gespeicherte Lösung löst das gespielte Level nicht (Teich).")

	# 4) Pro Kind getrennt, Limit, Löschen
	var first_child := str(_save.call("get_active_child_id"))
	var second_child := str(_save.call("add_child_profile", "Zweites", "avatar_001", 2))
	_save.call("switch_child", second_child)
	_expect((_save.call("get_code_my_levels") as Array).is_empty(), "Zweites Kind sieht die Level des ersten.")
	_save.call("switch_child", first_child)
	_expect((_save.call("get_code_my_levels") as Array).size() == 1, "Erstes Kind verliert sein Level.")
	for index in 20:
		_save.call("add_code_my_level", {"id": "fill_%d" % index, "name": "X"})
	_expect((_save.call("get_code_my_levels") as Array).size() == 12, "Mehr als 12 Level gespeichert (%d)." % (_save.call("get_code_my_levels") as Array).size())
	_editor.call("reset_level")
	_expect((_editor.call("save_level") as Dictionary).is_empty(), "Bei vollem Speicher wird ein weiteres Level gespeichert.")
	_expect(bool(_save.call("remove_code_my_level", "fill_3")) and (_save.call("get_code_my_levels") as Array).size() == 11, "Löschen funktioniert nicht.")
	for index in 20:
		_save.call("remove_code_my_level", "fill_%d" % index)

	# 5) Eltern-Paket
	var export_dir := OS.get_environment("FILL_SAVE_DIR") + "/exports"
	var exported: Dictionary = _editor.call("export_pack", export_dir)
	_expect(bool(exported.get("ok", false)), "Eltern-Paket: %s" % exported.get("message", ""))
	_expect(FileAccess.file_exists(str(exported.get("path", ""))), "Eltern-Paket-Datei fehlt.")

	# 6) Karte → Editor → Spielen im Runner
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	var runner := scene.instantiate()
	root.add_child(runner)
	await process_frame
	await process_frame
	runner.call("_show_level_map", false)
	var level_map: Control = runner.get("level_map")
	var build_button: Button = level_map.call("build_button")
	_expect(build_button != null and build_button.size.y >= 52.0, "„Level bauen“ fehlt oder ist zu klein.")
	build_button.pressed.emit()
	var runner_editor: Control = runner.get("level_editor")
	_expect(runner_editor.visible and not level_map.visible, "„Level bauen“ öffnet den Editor nicht.")
	(runner_editor.find_child("BackButton", true, false) as Button).pressed.emit()
	_expect(not runner_editor.visible and level_map.visible, "Zurück aus dem Editor führt nicht zur Karte.")
	var perfect_before := int((_save.call("get_code_perfect") as Dictionary).get("count", 0))
	runner.call("_on_my_level_play", stored[0])
	await process_frame
	await process_frame
	_expect(not level_map.visible and not runner_editor.visible, "Karte oder Editor bleiben beim Spielen offen.")
	_expect(not bool(runner.call("_has_map")), "Eigenes Level zeigt die Level-Karte.")
	_expect((runner.get("_tasks") as Array).size() == 1, "Eigene Level-Sitzung hat %d Aufgaben." % (runner.get("_tasks") as Array).size())
	var program: Array = runner.call("_solution_program")
	_expect(not program.is_empty(), "Eigenes Level hat keine Lösung im Runner.")
	(runner.get("program_bar") as Control).call("replace_program", program)
	(runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(runner.get("_task_done"))), "Eigenes Level wird im Runner nicht gelöst.")
	_expect(int(runner.get("_correct")) == 1, "Eigenes Level zählt nicht als gelöst.")
	_expect(not bool((_save.call("get_code_level", str((runner.get("_task") as Dictionary).get("id", ""))) as Dictionary).get("solved", false)), "Eigenes Level taucht im Level-Stand auf.")
	_expect(int((_save.call("get_code_perfect") as Dictionary).get("count", 0)) == perfect_before, "Eigenes Level zählt für den Münz-Bonus.")
	runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_level_editor: OK (Werkzeuge, Prüfung, Speichern, pro Kind, Paket, Karte, Spielen)")
		quit(0)
		return
	for message in _errors:
		push_error("check_code_level_editor: " + message)
		print("check_code_level_editor: " + message)
	quit(1)
