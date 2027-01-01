extends SceneTree

# Prüft die feste Level-Karte der FillCode-Abschnitte:
# - jeder Abschnitt der Klassen 1–4 hat genau 10 Level (`map` 1–10, aufsteigend),
# - der Runner startet beim ersten ungelösten Level und zeigt „Level N von 10“,
# - ein gelöstes Level wird mit Sternen gespeichert und das nächste offene geladen,
# - die Karte zeigt Sterne, hebt das erste offene Level hervor und lässt alle Level zu,
# - ein gelöstes Level wiederholen führt danach zurück zur Karte,
# - ein neuer Runner macht beim ersten offenen Level weiter,
# - Aufgabenlisten ohne `map` (Prüfung, eigene Pakete) bekommen keine Karte.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_levelmap.gd

var _errors: Array[String] = []
var _save: Node
var _runner: Node


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _wait_until(callable: Callable, seconds: float = 8.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _new_runner(scene: PackedScene) -> void:
	if _runner != null and is_instance_valid(_runner):
		_runner.queue_free()
		await process_frame
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	await process_frame


## Trägt die Lösung des aktuellen Levels ein und startet den Lauf.
func _solve_current() -> bool:
	var program: Array = _runner.call("_solution_program")
	if program.is_empty():
		return false
	var bar: Control = _runner.get("program_bar")
	if not bool(bar.call("replace_program", program)):
		return false
	(_runner.get("run_button") as Button).pressed.emit()
	return await _wait_until(func() -> bool: return bool(_runner.get("_task_done")))


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	if _save == null:
		_finish("SaveManager fehlt.")
		return
	_save.complete_profile_setup("Testkind", "neutral", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)

	# 1) Alle eingebauten Abschnitte: genau 10 Level, aufsteigend nummeriert.
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	for grade in [1, 2, 3, 4]:
		var sections: int = int(loader.get_section_count(grade))
		_expect(sections > 0, "Klasse %d hat keine Abschnitte." % grade)
		for section_index in sections:
			var tasks: Array = loader.load_tasks(grade, section_index)
			_expect(tasks.size() == 10, "Klasse %d Abschnitt %d lädt %d statt 10 Level." % [grade, section_index, tasks.size()])
			var previous := 0
			for task in tasks:
				var number := int((task as Dictionary).get("map", 0))
				_expect(number > previous, "Klasse %d Abschnitt %d: map-Reihenfolge stimmt nicht (%d nach %d)." % [grade, section_index, number, previous])
				previous = number
			_expect(previous == 10, "Klasse %d Abschnitt %d endet nicht bei map 10." % [grade, section_index])

	# 2) Runner in Klasse 2: Start bei Level 1, Kartenknopf da.
	_save.set_selected_grade(2)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	await _new_runner(scene)
	_expect(bool(_runner.call("_has_map")), "Klasse 2 hat keine Level-Karte.")
	_expect(int(_runner.get("_index")) == 0, "Der Runner startet nicht bei Level 1.")
	_expect(bool((_runner.get("map_button") as Control).visible), "Der Kartenknopf fehlt.")
	var counter_text := str((_runner.get("task_counter") as Label).text)
	_expect(counter_text.begins_with("Level 1 von 10"), "Zähler zeigt „%s“ statt „Level 1 von 10“." % counter_text)
	var first_id := str((_runner.get("_tasks") as Array)[0].get("id", ""))
	var second_id := str((_runner.get("_tasks") as Array)[1].get("id", ""))

	# 3) Level 1 lösen → gespeichert, Level 2 wird geladen.
	_expect(await _solve_current(), "Level 1 lässt sich nicht lösen.")
	var state: Dictionary = _save.call("get_code_level", first_id)
	_expect(bool(state.get("solved", false)), "Level 1 gilt nicht als gelöst.")
	_expect(int(_save.call("get_code_stars", first_id)) >= 2, "Level 1 hat keine Sterne.")
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_index")) == 1), "Nach Level 1 wird Level 2 nicht geladen.")
	_expect(not bool((_save.call("get_code_level", second_id) as Dictionary).get("solved", false)), "Level 2 gilt ohne Lösung als gelöst.")

	# 4) Karte: hervorgehoben ist das erste offene Level, alle sind antippbar.
	_runner.call("_show_level_map", false)
	var level_map: Control = _runner.get("level_map")
	_expect(level_map.visible, "Die Karte öffnet nicht.")
	_expect(int(level_map.call("highlight_index")) == 1, "Hervorgehoben ist Level %d statt Level 2." % (int(level_map.call("highlight_index")) + 1))
	_expect(int(level_map.call("star_total")) == int(_save.call("get_code_stars", first_id)), "Kartensumme der Sterne stimmt nicht.")
	for index in 10:
		var node := level_map.call("node_button", index) as Button
		_expect(node != null and node.size.x >= 64.0 and node.size.y >= 64.0, "Level-Knoten %d fehlt oder ist zu klein." % (index + 1))
	_expect(level_map.call("node_button", 10) == null, "Es gibt mehr als 10 Knoten.")

	# 5) Gelöstes Level wiederholen → danach zurück zur Karte.
	(level_map.call("node_button", 0) as Button).pressed.emit()
	await process_frame
	_expect(not level_map.visible, "Die Karte schließt nach der Wahl nicht.")
	_expect(int(_runner.get("_index")) == 0, "Wiederholen lädt Level 1 nicht.")
	_expect(bool(_runner.get("_replay_level")), "Wiederholung wird nicht erkannt.")
	_expect(await _solve_current(), "Wiederholung lässt sich nicht lösen.")
	_expect(await _wait_until(func() -> bool: return level_map.visible), "Nach der Wiederholung kommt nicht die Karte.")
	var stars_after := int(_save.call("get_code_stars", first_id))
	_expect(stars_after >= 2, "Wiederholung senkt die Sterne.")
	var perfect_total := int((_save.call("get_code_perfect") as Dictionary).get("count", 0))
	_expect(perfect_total <= 1, "Wiederholung zählt als weiteres perfektes Level (%d)." % perfect_total)

	# 6) Neuer Runner macht beim ersten offenen Level weiter und zeigt gelöste Level gefüllt.
	await _new_runner(scene)
	_expect(int(_runner.get("_index")) == 1, "Neuer Runner startet bei Level %d statt Level 2." % (int(_runner.get("_index")) + 1))
	var tracker: Control = _runner.get("progress_tracker")
	var results: Array = tracker.get("_results")
	_expect(results.size() == 10 and int(results[0]) == 1, "Gelöstes Level 1 ist nach dem erneuten Öffnen nicht gefüllt.")
	_expect(int(results[1]) == 0, "Offenes Level 2 gilt fälschlich als gelöst.")
	_expect(int(tracker.get("_current")) == 1, "Fortschrittsbalken hebt nicht Level 2 hervor.")

	# 6b) Misslungene Wiederholung eines gelösten Levels färbt den Balken nicht rot.
	_runner.call("_show_level_map", false)
	var replay_map: Control = _runner.get("level_map")
	(replay_map.call("node_button", 0) as Button).pressed.emit()
	await process_frame
	_expect(int(_runner.get("_index")) == 0, "Wiederholen nach erneutem Öffnen lädt Level 1 nicht.")
	_runner.call("_finish_task", false, true)
	results = tracker.get("_results")
	_expect(int(results[0]) == 1, "Misslungene Wiederholung färbt gelöstes Level 1 rot (%d)." % int(results[0]))
	_expect(await _wait_until(func() -> bool: return replay_map.visible), "Nach der misslungenen Wiederholung kommt nicht die Karte.")
	_expect(bool((_save.call("get_code_level", first_id) as Dictionary).get("solved", false)), "Level 1 verliert nach misslungener Wiederholung den Gelöst-Status.")

	# 7) Ohne `map` keine Karte (z. B. Prüfung oder eigenes Paket).
	var few: Array[Dictionary] = []
	for index in 3:
		few.append((_runner.get("_tasks") as Array)[index])
	_runner.set("_tasks", few)
	_expect(not bool(_runner.call("_has_map")), "Weniger als 10 Aufgaben bekommen eine Karte.")
	_runner.call("_load_task", 0)
	_expect(not bool((_runner.get("map_button") as Control).visible), "Der Kartenknopf erscheint ohne Karte.")
	_expect(str((_runner.get("task_counter") as Label).text).begins_with("Stufe"), "Ohne Karte fehlt der alte Zähler.")

	# 8) Bei ausgeschalteten Mini-Spielen bleibt die Münzanzeige verborgen.
	var runner_coin_pill := _runner.get("coin_pill") as Control
	_save.call("set_minigames_enabled", false)
	_runner.call("_on_coins_changed", 5)
	_expect(not runner_coin_pill.visible, "Münzanzeige im Code-Runner bleibt bei ausgeschalteten Mini-Spielen sichtbar.")
	_save.call("set_minigames_enabled", true)
	_runner.call("_on_coins_changed", 5)
	_expect(runner_coin_pill.visible, "Münzanzeige im Code-Runner bleibt nach dem Einschalten verborgen.")

	_runner.queue_free()
	await process_frame
	_finish("")


func _finish(extra: String) -> void:
	if not extra.is_empty():
		_errors.append(extra)
	if _errors.is_empty():
		print("check_code_levelmap: OK (10 Level je Abschnitt, Karte, Sterne, Wiederholen, Weitermachen)")
		quit(0)
		return
	for message in _errors:
		push_error("check_code_levelmap: " + message)
		print("check_code_levelmap: " + message)
	quit(1)
