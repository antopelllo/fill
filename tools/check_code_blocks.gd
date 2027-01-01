extends SceneTree

# Prüft Wiederhole-Blöcke und Zaubersprüche im echten Runner:
# - Schleife per Palette bauen, leere Schleife wird nicht gestartet,
# - Zahl am Block ändern, Programm läuft und wird gelöst,
# - die Befehlsgrenze zählt nur die Befehle IM Block,
# - Zauberspruch-Aufgabe: zwei Leisten, grüner Block „Zauber“, Lösung bauen und lösen,
# - leerer Zauberspruch meldet einen Fehler, „Lösung zeigen“ füllt beide Leisten,
# - Sterne zählen Hauptprogramm + Zauberspruch.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_blocks.gd

var _errors: Array[String] = []
var _runner: Node
var _save: Node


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


func _prepare(raw_tasks: Array, grade: int = 4) -> void:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var section := {"id": "blocks_test", "title": "Test"}
	var tasks: Array[Dictionary] = []
	for raw in raw_tasks:
		tasks.append(loader._normalize_task(raw as Dictionary, section))
	_runner.set("_grade", grade)
	_runner.set("_tasks", tasks)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_correct", 0)
	_runner.set("_mistakes", 0)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)


func _press(key: String) -> void:
	var block := (_runner.get("palette_blocks") as Dictionary).get(key) as Button
	if block == null:
		_errors.append("Palette ohne %s." % key)
		return
	block.pressed.emit()


func _fresh_runner(scene: PackedScene) -> void:
	if is_instance_valid(_runner):
		_runner.queue_free()
		await process_frame
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Testkind", "neutral", 4)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(4)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene

	# 1) Schleife per Palette
	await _fresh_runner(scene)
	_prepare([{
		"id": "bl_1", "type": "code", "mode": "loop", "level": 3, "prompt": "Test", "hint": "Test",
		"start": {"x": 0, "y": 0}, "goal": {"x": 4, "y": 0}, "facing": "east", "walls": [],
		"collectibles": [], "max_commands": 1, "par": 1
	}])
	var bar: Control = _runner.get("program_bar")
	_press("repeat")
	_expect(int(bar.call("count")) == 0, "Leerer Block zählt als Befehl.")
	_expect(str(bar.call("check_runnable")) == "schleife_leer", "Leere Schleife ist laufbar.")
	(_runner.get("run_button") as Button).pressed.emit()
	await process_frame
	_expect(not bool(_runner.get("_running")), "Leere Schleife wurde gestartet.")
	_expect(str((_runner.get("hint_label") as Label).text).contains("Schleife"), "Kein Hinweis zur leeren Schleife.")
	_press("forward")
	_expect(int(bar.call("count")) == 1, "Befehl im Block zählt nicht (%d)." % int(bar.call("count")))
	# Limit 1: ein zweiter Befehl passt nicht, auch nicht im Block.
	_press("right")
	_expect(int(bar.call("count")) == 1, "Limit wird im Block nicht durchgesetzt.")
	bar.call("_on_header_pressed", 0)
	bar.call("_on_header_pressed", 0)
	_expect(int((bar.call("get_program")[0] as Dictionary).get("times")) == 4, "Zahl am Block ist nicht 4.")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_correct")) == 1), "Schleife wird nicht gelöst.")
	_expect(int(_save.call("get_code_stars", "bl_1")) == 3, "Sterne für par=1 fehlen.")

	# 2) Zauberspruch-Aufgabe aus dem Lehrplan
	await _fresh_runner(scene)
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var file := FileAccess.open("res://data/lessons/code_k4.json", FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	var spell_section: Dictionary = {}
	for raw_section in (parsed as Dictionary).get("sections", []):
		if str((raw_section as Dictionary).get("id", "")) == "code_k4_s08":
			spell_section = raw_section
	_expect(not spell_section.is_empty(), "Abschnitt code_k4_s08 fehlt.")
	var raw_task: Dictionary = (spell_section.get("tasks", []) as Array)[0]
	_prepare([raw_task, (spell_section.get("tasks", []) as Array)[1]])
	var function_bar: Control = _runner.get("function_bar")
	bar = _runner.get("program_bar")
	_expect(function_bar.visible, "Zauberspruch-Leiste fehlt.")
	_expect((_runner.get("palette_blocks") as Dictionary).has("call"), "Block „Zauber“ fehlt in der Palette.")
	_expect(int(function_bar.get("limit")) == int(raw_task.get("function_limit")), "Zauberspruch-Limit stimmt nicht.")
	_expect(int(bar.get("limit")) == int(raw_task.get("max_commands")), "Programm-Limit stimmt nicht.")
	# Leerer Zauberspruch: Aufruf stürzt ab.
	_runner.call("_on_bar_activated", bar)
	_press("call")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == 1 and not bool(_runner.get("_running"))), "Lauf mit leerem Zauberspruch endet nicht.")
	_expect(str((_runner.get("hint_label") as Label).text).contains("Zauberspruch"), "Kein Hinweis zum leeren Zauberspruch.")
	# Lösung bauen: erst den Zauberspruch, dann das Hauptprogramm.
	await _wait_until(func() -> bool: return not bool(_runner.get("_input_locked")))
	bar.call("clear")
	_runner.call("_on_bar_activated", function_bar)
	for command in raw_task.get("solution_function", []):
		_press(str((command as Dictionary).get("kind")))
	_runner.call("_on_bar_activated", bar)
	for command in raw_task.get("solution", []):
		_press(str((command as Dictionary).get("kind")))
	_expect(int(function_bar.call("count")) == (raw_task.get("solution_function", []) as Array).size(), "Zauberspruch hat %d Befehle." % int(function_bar.call("count")))
	_expect(int(bar.call("count")) == (raw_task.get("solution", []) as Array).size(), "Hauptprogramm hat %d Befehle." % int(bar.call("count")))
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_correct")) == 1), "Zauberspruch-Aufgabe wird nicht gelöst.")
	_expect(int(_save.call("get_code_stars", str(raw_task.get("id")))) == 3, "Sterne für Hauptprogramm + Zauberspruch fehlen.")

	# 3) „Lösung zeigen“ füllt beide Leisten
	await _fresh_runner(scene)
	var second: Dictionary = (spell_section.get("tasks", []) as Array)[1]
	_prepare([second, second])
	_runner.set("_attempts", 3)
	_runner.call("_offer_help")
	_expect(bool((_runner.get("help_row") as Control).visible), "Hilfe fehlt.")
	(_runner.get("solution_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Lösungsdemo endet nicht.")
	function_bar = _runner.get("function_bar")
	bar = _runner.get("program_bar")
	_expect(int(function_bar.call("count")) == (second.get("solution_function", []) as Array).size(), "Lösungsdemo füllt den Zauberspruch nicht.")
	_expect(int(bar.call("count")) == (second.get("solution", []) as Array).size(), "Lösungsdemo füllt das Programm nicht.")
	_runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_blocks: OK (Wiederhole-Block, Zählregel, Zauberspruch, Lösung zeigen, Sterne)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_blocks: " + message)
	quit(1)
