extends SceneTree

# Prüft die Lernschleife von FillCode im echten Runner:
# - ein Fehlversuch behält das Programm und lädt NICHT die nächste Aufgabe,
# - Analytics zählt nur den ersten Versuch (genau ein Eintrag pro Aufgabe),
# - nach 3 Fehlversuchen erscheinen „Lösung zeigen“ und „Weiter“,
# - „Lösung zeigen“ spielt die Lösung, zählt aber nicht als geschafft,
# - Prüfungen und Vorhersagen haben nur einen Versuch,
# - Stopp bricht ab und zählt nicht als Versuch,
# - Sterne für kurze Programme werden gespeichert (nur der beste Wert),
# - Spurmodus: falsches Feld setzt zurück, nach 3 Fehlern Hilfe.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_retry.gd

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
		"id": task_id, "type": "code", "mode": "move", "level": 1,
		"prompt": "Bringe Fill zum Ziel.", "hint": "Gehe geradeaus.",
		"start": {"x": 0, "y": 0}, "goal": {"x": 4, "y": 0},
		"facing": "east", "walls": [], "collectibles": [], "max_commands": 6
	}
	raw.merge(extra, true)
	return raw


func _prepare(raw_tasks: Array) -> void:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var section := {"id": "retry_test", "title": "Test"}
	var tasks: Array[Dictionary] = []
	for raw in raw_tasks:
		tasks.append(loader._normalize_task(raw as Dictionary, section))
	_runner.set("_tasks", tasks)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_correct", 0)
	_runner.set("_mistakes", 0)
	_runner.set("_stars_total", 0)
	_runner.set("_stars_possible", 0)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)


func _press(key: String, times: int = 1) -> void:
	var block := (_runner.get("palette_blocks") as Dictionary).get(key) as Button
	if block == null:
		_errors.append("Palette ohne %s." % key)
		return
	for _i in times:
		block.pressed.emit()


func _bar() -> Control:
	return _runner.get("program_bar")


func _wait_until(callable: Callable, seconds: float = 6.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _stats() -> Dictionary:
	return _save.call("get_subject_stats", "fill_code")


func _idle() -> bool:
	return not bool(_runner.get("_running")) and not bool(_runner.get("_input_locked"))


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Testkind", "neutral", 1)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(1)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	var base_questions := int(_stats().get("total_questions", 0))
	var base_correct := int(_stats().get("correct_answers", 0))

	# 1) Fehlversuch → Programm bleibt, nächste Aufgabe wird NICHT geladen.
	_prepare([_raw_task("rt_1"), _raw_task("rt_2"), _raw_task("rt_3", {"par": 4})])
	_press("forward")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == 1 and _idle()), "Fehlversuch wird nicht abgeschlossen.")
	_expect(int(_runner.get("_index")) == 0, "Fehlversuch lädt die nächste Aufgabe.")
	_expect(int(_bar().call("count")) == 1, "Programm bleibt nach dem Fehlversuch nicht stehen.")
	_expect(int(_runner.get("_correct")) == 0 and int(_runner.get("_mistakes")) == 0, "Fehlversuch wird endgültig gezählt.")
	_expect(not bool(_runner.get("_task_done")), "Aufgabe gilt nach einem Fehlversuch als beendet.")
	_expect(int(_stats().get("total_questions", 0)) == base_questions + 1, "Analytics zählt den ersten Versuch nicht.")
	_expect(int(_stats().get("correct_answers", 0)) == base_correct, "Falscher erster Versuch zählt als richtig.")
	var board: Control = _runner.get("board")
	_expect(board.get("fill_cell") == Vector2i(0, 0), "Fill läuft nach dem Fehlversuch nicht zum Start zurück.")
	# Korrigieren und lösen.
	_press("forward", 3)
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_correct")) == 1), "Zweiter Versuch wird nicht als gelöst gewertet.")
	_expect(int(_stats().get("total_questions", 0)) == base_questions + 1, "Analytics zählt den zweiten Versuch doppelt.")
	_expect(int(_stats().get("correct_answers", 0)) == base_correct, "Zweiter Versuch zählt als richtig im Report.")
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_index")) == 1, 6.0), "Nach dem Lösen lädt die nächste Aufgabe nicht.")

	# 2) Drei Fehlversuche → Hilfe → „Lösung zeigen“.
	for _round in 3:
		_press("forward")
		(_runner.get("run_button") as Button).pressed.emit()
		var wanted: int = _round + 1
		_expect(await _wait_until(func() -> bool: return int(_runner.get("_attempts")) == wanted and (bool((_runner.get("help_row") as Control).visible) or _idle())), "Fehlversuch %d wird nicht beendet." % wanted)
		if _round < 2:
			_expect(not bool((_runner.get("help_row") as Control).visible), "Hilfe erscheint zu früh (Versuch %d)." % wanted)
	_expect(bool((_runner.get("help_row") as Control).visible), "Nach 3 Fehlversuchen fehlt die Hilfe.")
	_expect(bool((_runner.get("solution_button") as Control).visible), "„Lösung zeigen“ fehlt.")
	(_runner.get("solution_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Lösungsdemo endet nicht.")
	_expect(int(_runner.get("_correct")) == 1 and int(_runner.get("_mistakes")) == 1, "Lösung zeigen zählt falsch (%d/%d)." % [int(_runner.get("_correct")), int(_runner.get("_mistakes"))])
	_expect(int(_stats().get("total_questions", 0)) == base_questions + 2, "Analytics hat nicht genau einen Eintrag je Aufgabe.")
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_index")) == 2, 6.0), "Nach der Lösung lädt die nächste Aufgabe nicht.")

	# 3) Stopp bricht ab und zählt nicht als Versuch.
	_press("forward", 4)
	(_runner.get("run_button") as Button).pressed.emit()
	await create_timer(0.15).timeout
	_expect(bool(_runner.get("_running")), "Lauf startet nicht.")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return _idle()), "Stopp beendet den Lauf nicht.")
	_expect(int(_runner.get("_attempts")) == 0, "Stopp zählt als Versuch.")
	_expect(board.get("fill_cell") == Vector2i(0, 0), "Fill steht nach Stopp nicht am Start.")
	_expect(int(_bar().call("count")) == 4, "Stopp löscht das Programm.")

	# 4) Sterne: Aufgabe mit par=4.
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Aufgabe mit par wird nicht gelöst.")
	_expect(int(_save.call("get_code_stars", "rt_3")) == 3, "Drei Sterne für par werden nicht gespeichert.")
	# rt_1 wurde im 2. Versuch gelöst (2 Sterne), rt_3 mit par im Limit (3 Sterne).
	_expect(int(_save.call("get_code_stars", "rt_1")) == 2, "Lösung im 2. Versuch gibt nicht 2 Sterne (%d)." % int(_save.call("get_code_stars", "rt_1")))
	_expect(int(_runner.get("_stars_total")) == 5 and int(_runner.get("_stars_possible")) == 6, "Sternsumme stimmt nicht (%d/%d)." % [int(_runner.get("_stars_total")), int(_runner.get("_stars_possible"))])
	_expect(bool((_runner.get("star_row") as Control).visible), "Sternreihe wird nicht gezeigt.")
	_expect(not bool(_save.call("submit_code_stars", "rt_3", 2)), "Schlechterer Sternwert überschreibt den besten.")
	_expect(bool(_save.call("submit_code_stars", "rt_3", 3)) == false, "Gleicher Sternwert gilt als neu.")
	_runner.queue_free()
	await process_frame
	await process_frame

	# 5) Prüfung: nur ein Versuch.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_prepare([_raw_task("ex_1"), _raw_task("ex_2")])
	_runner.set("_launch", {"mode": "exam", "scheme_id": "code", "grade": 1})
	_press("forward")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Prüfung: Fehlversuch beendet die Aufgabe nicht.")
	_expect(int(_runner.get("_mistakes")) == 1 and not bool((_runner.get("help_row") as Control).visible), "Prüfung: zweiter Versuch oder Hilfe angeboten.")
	_runner.queue_free()
	await process_frame
	await process_frame

	# 6) Vorhersage: ein Versuch, Antwort wird geprüft.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_prepare([_raw_task("pr_1", {
		"mode": "predict", "initial_commands": [{"kind": "forward"}, {"kind": "forward"}],
		"choices": ["Ziel", "Wand", "Nicht am Ziel"], "answer": "Nicht am Ziel"
	})])
	var run_button := _runner.get("run_button") as Button
	_expect(run_button.disabled, "Vorhersage: „Los!“ ist ohne Auswahl aktiv.")
	var buttons: Array = _runner.get("_prediction_buttons")
	_expect(buttons.size() == 3, "Vorhersage: %d statt 3 Auswahlknöpfe." % buttons.size())
	(buttons[2] as Button).pressed.emit()
	_expect(not run_button.disabled, "Vorhersage: „Los!“ bleibt nach der Auswahl gesperrt.")
	run_button.pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Vorhersage endet nicht.")
	_expect(int(_runner.get("_correct")) == 1, "Richtige Vorhersage zählt nicht.")
	_runner.queue_free()
	await process_frame
	await process_frame

	# 7) Teile-Bauen: Chips setzen das Programm, Zurück gibt sie frei.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_prepare([_raw_task("pa_1", {
		"mode": "parsons", "max_commands": 3,
		"chips": [{"kind": "forward", "repeat": 4}], "program": [{"kind": "forward", "repeat": 4}]
	})])
	var tray := _runner.get("palette_blocks") as Dictionary
	_expect(tray.has("chip_0"), "Teile-Bauen: Chip fehlt in der Ablage.")
	(tray["chip_0"] as Button).pressed.emit()
	await process_frame
	_expect(int(_bar().call("count")) == 1, "Teile-Bauen: Chip landet nicht im Programm.")
	_runner.call("_on_undo_pressed")
	await process_frame
	_expect(int(_bar().call("count")) == 0, "Teile-Bauen: Zurück nimmt den Chip nicht heraus.")
	tray = _runner.get("palette_blocks")
	(tray["chip_0"] as Button).pressed.emit()
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Teile-Bauen: Programm wird nicht gelöst.")
	_expect(int(_runner.get("_correct")) == 1, "Teile-Bauen: Lösung zählt nicht.")
	_runner.queue_free()
	await process_frame
	await process_frame

	# 8) Spurmodus: falsches Feld → zurück, nach 3 Fehlern Hilfe.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_prepare([_raw_task("tr_1", {
		"mode": "trace_path", "goal": {"x": 2, "y": 0},
		"path": [{"x": 0, "y": 0}, {"x": 1, "y": 0}, {"x": 2, "y": 0}]
	})])
	for _wrong in 3:
		_runner.call("_on_grid_cell_pressed", 24)
		await create_timer(0.1).timeout
	_expect(int(_runner.get("_attempts")) == 3, "Spurmodus zählt %d statt 3 Fehlversuche." % int(_runner.get("_attempts")))
	_expect(bool((_runner.get("help_row") as Control).visible), "Spurmodus: Hilfe fehlt nach 3 Fehlern.")
	(_runner.get("skip_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Spurmodus: Weiter beendet die Aufgabe nicht.")
	_expect(int(_runner.get("_mistakes")) == 1, "Spurmodus: Weiter zählt keinen Fehler.")
	_runner.queue_free()
	await process_frame

	# Spurmodus: Das Startfeld zählt als getippt, das Nachbarfeld ist der erste Tipp.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_prepare([_raw_task("tr_2", {
		"mode": "trace_path", "goal": {"x": 2, "y": 0},
		"path": [{"x": 0, "y": 0}, {"x": 1, "y": 0}, {"x": 2, "y": 0}]
	})])
	_runner.call("_on_grid_cell_pressed", 0)
	await create_timer(0.1).timeout
	_expect(int(_runner.get("_attempts")) == 0, "Spurmodus: Tipp auf das Startfeld zählt als Fehler.")
	_runner.call("_on_grid_cell_pressed", 1)
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_trace_index")) == 2 and not bool(_runner.get("_input_locked"))), "Spurmodus: erstes Nachbarfeld wird nicht angenommen.")
	_runner.call("_on_grid_cell_pressed", 2)
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Spurmodus: Weg wird nicht abgeschlossen.")
	_expect(int(_runner.get("_correct")) == 1 and int(_runner.get("_attempts")) == 0, "Spurmodus: Lösung zählt falsch.")
	_runner.queue_free()
	await process_frame

	# 9) Einzelschritt (Klasse 3/4): jedes Tippen spielt genau ein Ereignis ab.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_runner.set("_grade", 3)
	_prepare([_raw_task("st_1", {"max_commands": 4})])
	var step_button := _runner.get("step_button") as Button
	_expect(step_button.visible, "Einzelschritt: Knopf fehlt in Klasse 3.")
	_press("forward", 4)
	step_button.pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_step_index")) == 1 and not bool(_runner.get("_step_busy"))), "Einzelschritt: erster Schritt endet nicht.")
	_expect(bool(_runner.get("_running")) and bool(_runner.get("_stepping")), "Einzelschritt: Lauf ist nach einem Schritt nicht pausiert.")
	var step_board: Control = _runner.get("board")
	_expect(step_board.get("fill_cell") == Vector2i(1, 0), "Einzelschritt: Fill steht nicht auf Feld 1 (%s)." % str(step_board.get("fill_cell")))
	_expect(int(_runner.get("_attempts")) == 0, "Einzelschritt zählt vor dem Ende als Versuch.")
	for step_number in 3:
		step_button.pressed.emit()
		var wanted_index: int = step_number + 2
		_expect(await _wait_until(func() -> bool: return int(_runner.get("_step_index")) == wanted_index and not bool(_runner.get("_step_busy"))), "Einzelschritt %d endet nicht." % wanted_index)
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_task_done"))), "Einzelschritt: Programm wird nach dem letzten Schritt nicht ausgewertet.")
	_expect(int(_runner.get("_correct")) == 1 and int(_runner.get("_attempts")) == 1, "Einzelschritt zählt falsch.")
	_runner.queue_free()
	await process_frame
	# Stopp während des Einzelschritts bricht ab.
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_runner.set("_grade", 4)
	_prepare([_raw_task("st_2", {"max_commands": 4})])
	_press("forward", 3)
	(_runner.get("step_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return int(_runner.get("_step_index")) == 1 and not bool(_runner.get("_step_busy"))), "Einzelschritt (Stopp): erster Schritt endet nicht.")
	(_runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return _idle()), "Stopp beendet den Einzelschritt nicht.")
	_expect(not bool(_runner.get("_stepping")) and int(_runner.get("_attempts")) == 0, "Stopp lässt den Einzelschritt hängen.")
	_expect((_runner.get("board") as Control).get("fill_cell") == Vector2i(0, 0), "Fill steht nach Stopp nicht am Start.")
	_runner.queue_free()
	await process_frame

	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_retry: OK (mehrere Versuche, Analytics, Hilfe, Stopp, Einzelschritt, Sterne, Prüfung, Vorhersage, Teile, Spur)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_retry: " + message)
	quit(1)
