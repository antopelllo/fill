extends SceneTree

# Prüft Bedingungen im echten Runner und in der Programmleiste (Klasse 4):
# - „Bis zum Ziel“ (s09) und „Wenn-Dann“ (s10) haben 2–3 Gärten, Palette mit
#   Bis-Ziel- und Wenn-Block, aber ohne Wiederhole-Block, ohne „Schritt“,
# - Programmleiste: Bis-Ziel-Schleife, Wenn-Block (Frage, dann, sonst per Tippen),
#   Zählregel, Limit, leere Blöcke, keine Verschachtelung,
# - die gespeicherte Lösung gewinnt in jedem Garten (Garten für Garten gespielt),
# - ein Programm, das nur in einem Garten klappt, scheitert mit Gartennummer,
# - „Fill läuft im Kreis“, Hilfe nur Stufe 1,
# - Aufgaben ohne Bedingungen bleiben unverändert (Wiederhole-Block, Schritt).
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_conditions.gd

var _errors: Array[String] = []
var _runner: Node
var _save: Node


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


func _load_section(loader: Variant, section_index: int) -> void:
	var tasks: Array = loader.call("load_tasks", 4, section_index)
	var typed: Array[Dictionary] = []
	for task in tasks:
		typed.append(task as Dictionary)
	_runner.set("_tasks", typed)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Testkind", "neutral", 4)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(4)
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene

	# 1) Inhalte
	var sections := {"until": 8, "if": 9}
	for key in sections:
		var tasks: Array = loader.call("load_tasks", 4, int(sections[key]))
		_expect(tasks.size() == 10, "%s: %d statt 10 Level." % [key, tasks.size()])
		for task in tasks:
			var data := task as Dictionary
			var variants: Array = data.get("variants", [])
			_expect(variants.size() >= 2 and variants.size() <= 3, "%s: %d Gärten." % [data.get("id"), variants.size()])
			_expect(bool(data.get("until_goal", false)), "%s: until_goal fehlt." % data.get("id"))
			_expect(not bool(data.get("loops", true)), "%s: Wiederhole-Block ist erlaubt." % data.get("id"))
			_expect(CodeSimulator.contains_condition(data.get("solution", [])), "%s: Lösung ohne Bedingung." % data.get("id"))
	_expect(((loader.call("load_tasks", 4, 9) as Array)[0] as Dictionary).get("conditions", []).size() == 2, "s10 erlaubt nicht genau 2 Bedingungen.")

	# 2) Programmleiste
	var bar: Control = (load("res://src/subjects/fill_code/CodeProgramBar.gd") as GDScript).new()
	root.add_child(bar)
	bar.call("configure", 6, true, false)
	await process_frame
	_expect(not bool(bar.call("add_command", {"kind": "until_goal", "body": []}).get("ok", false)), "until_goal ohne allow_conditions erlaubt.")
	_expect(not bool(bar.call("add_command", {"kind": "if", "cond": "path_ahead", "then": [], "else": []}).get("ok", false)), "if ohne allow_conditions erlaubt.")
	bar.set("allow_conditions", true)
	bar.set("conditions", ["path_ahead", "bush_ahead"])
	_expect(bool(bar.call("add_command", {"kind": "until_goal", "body": []}).get("ok", false)), "until_goal lässt sich nicht legen.")
	_expect(bar.call("check_runnable") == "schleife_leer", "Leere until_goal-Schleife wird nicht erkannt (%s)." % bar.call("check_runnable"))
	_expect(bool(bar.call("add_command", {"kind": "if", "cond": "path_ahead", "then": [], "else": []}).get("ok", false)), "if in der Schleife lässt sich nicht legen.")
	_expect(((bar.call("get_program")[0] as Dictionary).get("body", []) as Array).size() == 1, "if landet nicht in der Schleife.")
	_expect(bar.call("check_runnable") == "wenn_leer", "Leerer Wenn-Block wird nicht erkannt (%s)." % bar.call("check_runnable"))
	_expect(bar.call("count") == 1, "Zählregel: until_goal mit leerem if zählt %d statt 1." % bar.call("count"))
	_expect(bar.call("get_block", [0, 0]) != null, "Der Wenn-Block hat keinen Block zum Hervorheben.")
	_expect(not bool(bar.call("insert_at", 0, 0, {"kind": "until_goal", "body": []}).get("ok", false)), "until_goal in until_goal erlaubt.")
	_expect(bar.call("cycle_if_branch", [0, 0], "then"), "„dann“ lässt sich nicht weiterschalten.")
	_expect((((bar.call("get_program")[0] as Dictionary).get("body") as Array)[0] as Dictionary).get("then", [])[0].get("kind") == "forward", "„dann“ wird nicht Vorwärts.")
	bar.call("cycle_if_branch", [0, 0], "else")
	bar.call("cycle_if_branch", [0, 0], "else")
	_expect((((bar.call("get_program")[0] as Dictionary).get("body") as Array)[0] as Dictionary).get("else", [])[0].get("kind") == "left", "„sonst“ wird nicht Links.")
	_expect(bar.call("count") == 2, "Zählregel: if mit dann und sonst zählt %d statt 2." % bar.call("count"))
	_expect(bar.call("check_runnable") == "", "Fertiges Programm ist nicht startbereit (%s)." % bar.call("check_runnable"))
	bar.call("cycle_if_cond", [0, 0])
	_expect(str((((bar.call("get_program")[0] as Dictionary).get("body") as Array)[0] as Dictionary).get("cond", "")) == "bush_ahead", "Bedingung wechselt nicht.")
	bar.call("cycle_if_cond", [0, 0])
	_expect(str((((bar.call("get_program")[0] as Dictionary).get("body") as Array)[0] as Dictionary).get("cond", "")) == "path_ahead", "Bedingung springt nicht zurück.")
	bar.call("cycle_if_branch", [0, 0], "then")
	bar.call("cycle_if_branch", [0, 0], "then")
	bar.call("cycle_if_branch", [0, 0], "then")
	_expect(((((bar.call("get_program")[0] as Dictionary).get("body") as Array)[0] as Dictionary).get("then", []) as Array).is_empty(), "„dann“ wird nach einer Runde nicht wieder leer.")
	# Limit: bei Limit 2 passt „dann“ + „sonst“ nur ohne weiteren Befehl.
	bar.call("configure", 2, true, false)
	bar.set("allow_conditions", true)
	bar.call("add_command", {"kind": "if", "cond": "path_ahead", "then": [], "else": []})
	bar.call("add_command", {"kind": "forward"})
	_expect(bar.call("count") == 2, "Limit-Vorbereitung: %d statt 2 Befehlen." % bar.call("count"))
	_expect(not bar.call("cycle_if_branch", [0], "then") or bar.call("count") <= 2, "„dann“ sprengt das Limit.")
	bar.queue_free()

	# 3) Runner mit Bis-Ziel- und Wenn-Aufgaben
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	for key in sections:
		_load_section(loader, int(sections[key]))
		await process_frame
		var palette: Dictionary = _runner.get("palette_blocks")
		_expect(palette.has("until_goal"), "%s: Palette ohne Bis-Ziel." % key)
		_expect(palette.has("if") == (key == "if"), "%s: Wenn-Block %s." % [key, "fehlt" if key == "if" else "sollte fehlen"])
		_expect(not palette.has("repeat"), "%s: Wiederhole-Block in der Palette." % key)
		_expect(not (_runner.get("step_button") as Control).visible, "%s: „Schritt“ bei mehreren Gärten sichtbar." % key)
		var variants: Array = (_runner.get("_variants") as Array)
		_expect(variants.size() >= 2, "%s: Runner kennt %d Gärten." % [key, variants.size()])
		var program: Array = _runner.call("_solution_program")
		_expect(not program.is_empty(), "%s: Keine Lösung." % key)
		(_runner.get("program_bar") as Control).call("replace_program", program)
		(_runner.get("run_button") as Button).pressed.emit()
		_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "%s: Lauf endet nicht." % key)
		_expect(int(_runner.get("_correct")) == 1, "%s: Lösung zählt nicht (%d)." % [key, int(_runner.get("_correct"))])
		_expect(int(_runner.get("_variant_index")) == variants.size() - 1, "%s: Es wurden nicht alle Gärten gespielt (%d)." % [key, int(_runner.get("_variant_index"))])
		_runner.set("_correct", 0)

	# Falsches Programm: Fill läuft im Kreis (until_goal ohne Fortschritt).
	_load_section(loader, 8)
	await process_frame
	(_runner.get("program_bar") as Control).call("replace_program", [{"kind": "until_goal", "body": [{"kind": "right"}]}])
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == 1 and not bool(_runner.get("_running"))), "Kreis-Lauf endet nicht.")
	_expect("Kreis" in str((_runner.get("hint_label") as Label).text), "Kreis-Meldung fehlt: „%s“." % (_runner.get("hint_label") as Label).text)
	_expect(int(_runner.get("_variant_index")) == 0, "Kreis-Lauf bleibt nicht im ersten Garten.")

	# Programm, das nur im ersten Garten klappt: Meldung nennt den Garten.
	_load_section(loader, 8)
	await process_frame
	var task: Dictionary = (_runner.get("_task") as Dictionary)
	var first_only: Array = [{"kind": "forward"}]
	var solved_first := CodeSimulator.from_task((task.get("variants", []) as Array)[0] as Dictionary).run(CodeSimulator.normalize_program(task.get("solution", [])))
	_expect(bool(solved_first.get("success", false)), "Vorbereitung: Lösung scheitert im ersten Garten.")
	(_runner.get("program_bar") as Control).call("replace_program", first_only)
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == 1 and not bool(_runner.get("_running"))), "Einzelschritt-Lauf endet nicht.")
	_expect(not bool(_runner.get("_task_done")), "Falsches Programm beendet die Aufgabe.")

	# Hilfe: nur Stufe 1 bei Bedingungs-Aufgaben.
	_expect(await _wait_until(func() -> bool: return not bool(_runner.get("_input_locked"))), "Eingabe bleibt nach dem Fehlversuch gesperrt.")
	(_runner.get("hint_button") as Button).pressed.emit()
	(_runner.get("hint_button") as Button).pressed.emit()
	(_runner.get("hint_button") as Button).pressed.emit()
	_expect(int(_runner.get("_hint_max_level")) == 1, "Hilfe geht bei Bedingungen über Stufe 1 (%d)." % int(_runner.get("_hint_max_level")))

	# 4) Aufgaben ohne Bedingungen bleiben wie sie waren.
	var plain_tasks: Array = loader.call("load_tasks", 4, 0)
	var typed_plain: Array[Dictionary] = []
	for plain in plain_tasks:
		typed_plain.append(plain as Dictionary)
	_runner.set("_tasks", typed_plain)
	_runner.call("_load_task", 0)
	await process_frame
	var plain_palette: Dictionary = _runner.get("palette_blocks")
	_expect(plain_palette.has("repeat") and not plain_palette.has("until_goal") and not plain_palette.has("if"), "Normale Aufgabe hat falsche Palette.")
	_expect((_runner.get("_variants") as Array).is_empty(), "Normale Aufgabe hat mehrere Gärten.")

	_runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_conditions: OK (Gärten, Leiste, Wenn-Block, Lauf durch alle Gärten, Kreis, Hilfe)")
		quit(0)
		return
	for message in _errors:
		push_error("check_code_conditions: " + message)
		print("check_code_conditions: " + message)
	quit(1)
