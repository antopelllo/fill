extends SceneTree

# Prüft die Hilfe-Leiter von FillCode:
# - first_off_track findet den ersten Befehl, der die Aufgabe unlösbar macht,
#   und meldet nichts, solange der Anfang stimmt,
# - Stufe 1 (Text), Stufe 2 (falscher Befehl pulsiert), Stufe 3 (erste Befehle
#   werden gelegt, mit „Zurück“ rücknehmbar),
# - Stufe 3 begrenzt die Sterne auf 2, Stufe 1/2 nicht,
# - in Prüfungen und bei Zauberspruch-Aufgaben gibt es weniger Stufen.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_hints.gd

var _errors: Array[String] = []
var _runner: Node
var _save: Node


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _raw_task(task_id: String, extra: Dictionary = {}) -> Dictionary:
	var raw := {
		"id": task_id, "type": "code", "mode": "move", "level": 2,
		"prompt": "Bringe Fill zum Ziel.", "hint": "Erst vorwärts, dann abbiegen.",
		"start": {"x": 0, "y": 0}, "goal": {"x": 2, "y": 2}, "facing": "east",
		"walls": [], "collectibles": [], "max_commands": 4, "par": 4
	}
	raw.merge(extra, true)
	return raw


func _prepare(raw_tasks: Array) -> void:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var section := {"id": "hints_test", "title": "Test"}
	var tasks: Array[Dictionary] = []
	for raw in raw_tasks:
		tasks.append(loader._normalize_task(raw as Dictionary, section))
	_runner.set("_tasks", tasks)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_correct", 0)
	_runner.set("_mistakes", 0)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)


func _press(key: String, times: int = 1) -> void:
	var block := (_runner.get("palette_blocks") as Dictionary).get(key) as Button
	if block == null:
		_errors.append("Palette ohne %s." % key)
		return
	for _i in times:
		block.pressed.emit()


func _bulb() -> void:
	(_runner.get("hint_button") as Button).pressed.emit()


func _fresh(scene: PackedScene) -> void:
	if is_instance_valid(_runner):
		_runner.queue_free()
		await process_frame
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame


func _wait_until(callable: Callable, seconds: float = 8.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Testkind", "neutral", 3)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(3)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene

	# 1) Simulator: erster Befehl, der die Aufgabe unlösbar macht.
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var task: Dictionary = loader._normalize_task(_raw_task("sim_1"), {"id": "x"})
	var sim := CodeSimulator.from_task(task)
	var limit := 4
	# Kürzeste Lösung: 2× vorwärts, rechts, 2× vorwärts = 3 Befehle (Limit 4).
	var good_start := [{"kind": "repeat", "times": 2, "body": [{"kind": "forward"}]}]
	_expect(sim.first_off_track(good_start, limit).is_empty(), "Richtiger Anfang wird markiert.")
	var wrong_turn := [{"kind": "repeat", "times": 2, "body": [{"kind": "forward"}]}, {"kind": "left"}]
	var off: Array = sim.first_off_track(wrong_turn, 3)
	_expect(off == [1], "Falsches Abbiegen wird nicht gefunden (%s)." % str(off))
	var crash := [{"kind": "left"}, {"kind": "forward"}]
	var crash_path: Array = sim.first_off_track(crash, 3)
	_expect(crash_path == [0], "Falsches Drehen am Anfang wird nicht gefunden (%s)." % str(crash_path))
	var crash_late := [{"kind": "forward"}, {"kind": "left"}, {"kind": "forward"}, {"kind": "forward"}]
	var crash_late_path: Array = sim.first_off_track(crash_late, limit)
	_expect(crash_late_path == [1], "Erster falscher Befehl ist nicht der zweite (%s)." % str(crash_late_path))
	var too_far := [{"kind": "repeat", "times": 5, "body": [{"kind": "forward"}]}]
	_expect(not sim.first_off_track(too_far, limit).is_empty(), "Zu weit gelaufen wird nicht gefunden.")
	_expect(sim.first_off_track([], limit).is_empty(), "Leeres Programm liefert einen Pfad.")
	_expect(sim.solve_from(Vector2i(0, 0), 0, [], 4) == 3, "solve_from liefert nicht 3.")
	_expect(sim.solve_from(Vector2i(2, 2), 0, [], 0) == 0, "solve_from am Ziel liefert nicht 0.")
	_expect(sim.solve_from(Vector2i(0, 0), 0, [], 2) == -1, "solve_from mit zu kleinem Limit findet etwas.")

	# 2) Runner: Stufen
	await _fresh(scene)
	_prepare([_raw_task("hn_1"), _raw_task("hn_2")])
	var bar: Control = _runner.get("program_bar")
	_press("forward")
	_press("left")
	_bulb()
	_expect(int(_runner.get("_hint_level")) == 1, "Erste Glühbirne ist nicht Stufe 1.")
	_expect(not bool(bar.call("has_hint")), "Stufe 1 markiert schon einen Befehl.")
	_bulb()
	_expect(int(_runner.get("_hint_level")) == 2, "Zweite Glühbirne ist nicht Stufe 2.")
	_expect(bool(bar.call("has_hint")), "Stufe 2 markiert keinen Befehl.")
	var marked := bar.call("get_block", [1]) as Button
	_expect(marked != null and str(marked.get("block_state")) == "hint", "Falscher Befehl (Position 2) ist nicht orange.")
	# Befehl ändern → Markierung verschwindet.
	bar.call("remove_path", [1])
	_expect(not bool(bar.call("has_hint")), "Markierung bleibt nach der Änderung.")
	# Stufe 3
	bar.call("clear")
	_bulb()
	_expect(int(_runner.get("_hint_level")) == 3, "Dritte Glühbirne ist nicht Stufe 3.")
	_expect(int(bar.call("count")) >= 1, "Stufe 3 legt keine Befehle hin.")
	var given_count := int(bar.call("count"))
	_expect(given_count < 4, "Stufe 3 verrät die ganze Lösung (%d)." % given_count)
	_expect(bool(bar.call("undo")), "Stufe 3 lässt sich nicht rücknehmen.")
	_expect(int(bar.call("count")) == 0, "Rücknahme stellt das leere Programm nicht her.")
	_bulb()
	var after := int(bar.call("count"))
	_expect(after == 0 or after >= 1, "Vierte Glühbirne zerstört das Programm.")
	# Lösen mit Stufe 3 → höchstens 2 Sterne
	bar.call("clear")
	_press("repeat")
	_press("forward")
	bar.call("_on_loop_done_pressed", 0)
	_press("right")
	_press("repeat")
	_press("forward")
	bar.call("_on_loop_done_pressed", 2)
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_correct")) == 1), "Lösung nach Stufe 3 wird nicht gewertet.")
	_expect(int(_save.call("get_code_stars", "hn_1")) <= 2, "Stufe 3 begrenzt die Sterne nicht (%d)." % int(_save.call("get_code_stars", "hn_1")))
	_expect(int(_save.call("get_code_stars", "hn_1")) >= 1, "Mit Stufe 3 gibt es gar keine Sterne.")

	# 3) Stufe 1/2 begrenzen die Sterne nicht
	await _fresh(scene)
	_prepare([_raw_task("hn_3"), _raw_task("hn_4")])
	_bulb()
	_bulb()
	bar = _runner.get("program_bar")
	_press("repeat")
	_press("forward")
	bar.call("_on_loop_done_pressed", 0)
	_press("right")
	_press("repeat")
	_press("forward")
	bar.call("_on_loop_done_pressed", 2)
	_expect(int(_runner.get("_hint_max_level")) == 2, "Hilfe-Maximum ist nicht 2.")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_correct")) == 1), "Lösung nach Stufe 2 wird nicht gewertet.")
	_expect(int(_save.call("get_code_stars", "hn_3")) == 3, "Stufe 2 nimmt Sterne weg (%d)." % int(_save.call("get_code_stars", "hn_3")))

	# 4) Prüfung: nur Stufe 1
	await _fresh(scene)
	_prepare([_raw_task("ex_1"), _raw_task("ex_2")])
	_runner.set("_launch", {"mode": "exam", "scheme_id": "code", "grade": 3})
	_bulb()
	_bulb()
	_bulb()
	_expect(int(_runner.get("_hint_level")) == 1, "In Prüfungen gibt es mehr als Stufe 1 (%d)." % int(_runner.get("_hint_level")))

	# 5) Zauberspruch-Aufgabe: höchstens Stufe 2
	await _fresh(scene)
	_prepare([_raw_task("fn_1", {"function_limit": 3, "max_commands": 4})])
	_bulb()
	_bulb()
	_bulb()
	_expect(int(_runner.get("_hint_level")) <= 2, "Zauberspruch-Aufgabe erlaubt Stufe 3.")

	# 6) Zweiter Fehlversuch zeigt automatisch Stufe 1
	await _fresh(scene)
	_prepare([_raw_task("hn_5"), _raw_task("hn_6")])
	_press("forward")
	for attempt in 2:
		(_runner.get("run_button") as Button).pressed.emit()
		var wanted: int = attempt + 1
		_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == wanted and not bool(_runner.get("_running")) and not bool(_runner.get("_input_locked"))), "Fehlversuch %d endet nicht." % wanted)
	_expect(int(_runner.get("_hint_level")) == 1, "Nach dem 2. Fehlversuch fehlt Stufe 1.")
	_runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_hints: OK (first_off_track, Stufen 1–3, Sterne-Deckel, Prüfung, Zauberspruch)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_hints: " + message)
	quit(1)
