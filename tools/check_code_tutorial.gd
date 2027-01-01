extends SceneTree

# Prüft die Vorführungen neuer Konzepte in FillCode:
# - sie erscheinen genau einmal pro Kind und Konzept (erstes Auftreten),
# - nach der Vorführung sind Programm, Spielfeld und Eingabe wie vorher,
# - „Überspringen“ beendet sie sofort und zählt als gesehen,
# - „?“ spielt das fortgeschrittenste Konzept der Aufgabe erneut,
# - Prüfungen und abgeschaltete Vorführungen zeigen nichts,
# - ein anderes Kind sieht sie erneut.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_tutorial.gd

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
		"id": task_id, "type": "code", "mode": "loop", "level": 2,
		"prompt": "Bringe Fill zum Ziel.", "hint": "Test",
		"start": {"x": 0, "y": 0}, "goal": {"x": 4, "y": 0}, "facing": "east",
		"walls": [], "collectibles": [], "max_commands": 4, "par": 1
	}
	raw.merge(extra, true)
	return raw


func _prepare(raw_tasks: Array, grade: int = 2) -> void:
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var section := {"id": "tut_test", "title": "Test"}
	var tasks: Array[Dictionary] = []
	for raw in raw_tasks:
		tasks.append(loader._normalize_task(raw as Dictionary, section))
	_runner.set("_grade", grade)
	_runner.set("_tasks", tasks)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)


## Neuer Runner. Beim Start sind Vorführungen aus (sonst liefe schon für die echte
## erste Aufgabe eine); `enable` schaltet sie danach wieder ein.
func _fresh(scene: PackedScene, enable: bool = true) -> void:
	if is_instance_valid(_runner):
		_runner.queue_free()
		await process_frame
	_save.set_code_tutorials_enabled(false)
	_save.set_code_tutorial_auto(true)
	_runner = scene.instantiate()
	root.add_child(_runner)
	await process_frame
	await process_frame
	_save.set_code_tutorials_enabled(enable)


func _wait_until(callable: Callable, seconds: float = 20.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _tutorial() -> Control:
	return _runner.get("tutorial") as Control


func TTSManager_stop() -> void:
	var tts := root.get_node_or_null("TTSManager")
	if tts != null:
		tts.call("stop")


func _finish_tutorial() -> void:
	# Wartet bis zum „Los geht's!“-Knopf und drückt ihn.
	var t := _tutorial()
	var done_button: Button = t.get("_done_button")
	# Der Runner wartet zwei Frames auf das Layout, bevor die Vorführung wirklich läuft.
	await _wait_until(func() -> bool: return bool(t.call("is_running")), 3.0)
	_expect(await _wait_until(func() -> bool: return done_button.visible or not bool(t.call("is_running"))), "Vorführung erreicht das Ende nicht.")
	if bool(t.call("is_running")):
		done_button.pressed.emit()
	_expect(await _wait_until(func() -> bool: return not bool(_runner.get("_tutorial_active"))), "Vorführung räumt nicht auf.")


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_save.complete_profile_setup("Testkind", "neutral", 2)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(2)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene

	# 1) Abgeschaltet: nichts.
	await _fresh(scene, false)
	_prepare([_raw_task("tu_1"), _raw_task("tu_2")])
	await process_frame
	await process_frame
	_expect(not bool(_runner.get("_tutorial_active")), "Abgeschaltete Vorführung läuft.")
	_expect(not _save.has_seen_code_tutorial("program"), "Abgeschaltete Vorführung gilt als gesehen.")

	# 2) Erstes Auftreten: „program“, danach „repeat“ bei der nächsten Aufgabe.
	await _fresh(scene)
	_prepare([_raw_task("tu_1"), _raw_task("tu_2")])
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „program“ startet nicht.")
	_expect(bool(_runner.get("_input_locked")), "Eingabe ist während der Vorführung nicht gesperrt.")
	_expect(_save.has_seen_code_tutorial("program"), "„program“ gilt nicht als gesehen.")
	await _finish_tutorial()
	_expect(not bool(_runner.get("_input_locked")), "Eingabe bleibt nach der Vorführung gesperrt.")
	var bar: Control = _runner.get("program_bar")
	_expect(int(bar.call("count")) == 0 and (bar.call("get_program") as Array).is_empty(), "Demo-Befehle bleiben im Programm.")
	_expect((_runner.get("board") as Control).get("fill_cell") == Vector2i(0, 0), "Fill steht nicht am Start.")
	# Nächste Aufgabe: „repeat“ (loops erlaubt) noch ungesehen → zweite Vorführung.
	_runner.call("_load_task", 1)
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „repeat“ startet nicht.")
	_expect(_save.has_seen_code_tutorial("repeat") or _save.has_seen_code_tutorial("turn"), "Weder „turn“ noch „repeat“ gesehen.")
	await _finish_tutorial()
	# Weitere Aufgaben zeigen nichts, wenn alles gesehen ist.
	for _guard in 4:
		_runner.call("_load_task", 1)
		await create_timer(0.3).timeout
		if bool(_runner.get("_tutorial_active")):
			await _finish_tutorial()
		else:
			break
	_runner.call("_load_task", 1)
	await create_timer(0.4).timeout
	_expect(not bool(_runner.get("_tutorial_active")), "Gesehene Vorführung läuft erneut.")

	# 3) „?“ spielt erneut
	(_runner.get("help_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "„?“ startet keine Vorführung.")
	await _finish_tutorial()

	# 4) Überspringen
	_runner.call("_load_task", 1)
	(_runner.get("help_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "„?“ (2) startet keine Vorführung.")
	await _wait_until(func() -> bool: return bool(_tutorial().call("is_running")), 3.0)
	var skip: Button = _tutorial().get("_skip_button")
	skip.pressed.emit()
	_expect(await _wait_until(func() -> bool: return not bool(_runner.get("_tutorial_active")), 5.0), "Überspringen beendet die Vorführung nicht.")
	_expect(not bool(_runner.get("_input_locked")), "Eingabe bleibt nach Überspringen gesperrt.")

	# 5) Debug: Programm wird wiederhergestellt
	_save.reset_data()
	_save.complete_profile_setup("Testkind", "neutral", 2)
	_save.set_reduced_motion(true)
	for concept in ["program", "turn", "repeat"]:
		_save.mark_code_tutorial_seen(concept)
	await _fresh(scene)
	_prepare([_raw_task("tu_d", {
		"mode": "debug", "initial_commands": [{"kind": "forward"}, {"kind": "forward"}], "max_commands": 4, "par": 0
	}), _raw_task("tu_e")])
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „edit“ startet nicht.")
	await _finish_tutorial()
	bar = _runner.get("program_bar")
	_expect(int(bar.call("count")) == 2, "Debug-Programm wird nicht wiederhergestellt (%d)." % int(bar.call("count")))
	_expect((bar.call("selected_path") as Array).is_empty(), "Auswahl bleibt nach der Vorführung.")

	# 6) Prüfung: keine Vorführung
	_save.reset_data()
	_save.complete_profile_setup("Testkind", "neutral", 2)
	_save.set_reduced_motion(true)
	await _fresh(scene)
	_runner.set("_tasks", [])
	_prepare([_raw_task("ex_1"), _raw_task("ex_2")])
	await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active")), 2.0)
	if bool(_runner.get("_tutorial_active")):
		_tutorial().call("cancel")
		await _wait_until(func() -> bool: return not bool(_runner.get("_tutorial_active")), 3.0)
	_runner.set("_launch", {"mode": "exam", "scheme_id": "code", "grade": 2})
	_runner.call("_load_task", 0)
	await create_timer(0.4).timeout
	_expect(not bool(_runner.get("_tutorial_active")), "In der Prüfung läuft eine Vorführung.")

	# 7) Kindwechsel: getrennte Gesehen-Liste
	_save.reset_data()
	_save.complete_profile_setup("Erstes", "neutral", 2)
	_save.mark_code_tutorial_seen("program")
	var second_id: String = _save.add_child_profile("Zweites", "avatar_001", 2)
	_expect(not second_id.is_empty(), "Zweites Kind lässt sich nicht anlegen.")
	var first_id: String = ""
	for child in _save.get_child_profiles():
		if str(child.get("id", "")) != second_id:
			first_id = str(child.get("id", ""))
	_save.switch_child(second_id)
	_expect(not _save.has_seen_code_tutorial("program"), "Zweites Kind erbt die gesehenen Vorführungen.")
	_save.switch_child(first_id)
	_expect(_save.has_seen_code_tutorial("program"), "Erstes Kind verliert die gesehenen Vorführungen.")

	# 8) Bedingungen und Winter: eigene Vorführungen in der richtigen Reihenfolge.
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	_save.reset_data()
	_save.complete_profile_setup("Testkind", "neutral", 4)
	_save.set_reduced_motion(true)
	for concept in ["program", "turn", "repeat"]:
		_save.mark_code_tutorial_seen(concept)
	await _fresh(scene)
	var section_tasks: Array = loader.call("load_tasks", 4, 9)
	var typed: Array[Dictionary] = []
	for task in section_tasks:
		typed.append(task as Dictionary)
	_runner.set("_grade", 4)
	_runner.set("_tasks", typed)
	_runner.set("_session_active", true)
	_runner.set("_input_locked", false)
	_runner.set("_launch", {})
	_runner.call("_load_task", 0)
	_expect(str(_runner.call("_next_unseen_concept")) == "until_goal", "Wenn-Dann: erst „until_goal“, nicht „%s“." % _runner.call("_next_unseen_concept"))
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „until_goal“ startet nicht.")
	await _finish_tutorial()
	_expect(str(_runner.call("_next_unseen_concept")) == "if", "Danach kommt „if“, nicht „%s“." % _runner.call("_next_unseen_concept"))
	_runner.call("_load_task", 0)
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „if“ startet nicht.")
	await _finish_tutorial()
	_expect(((_runner.get("program_bar") as Control).call("get_program") as Array).is_empty(), "Programm ist nach der if-Vorführung nicht leer.")
	_expect(str(_runner.call("_next_unseen_concept")) == "", "Danach bleibt eine Vorführung offen (%s)." % _runner.call("_next_unseen_concept"))
	# Winter mit Fuchs: erst „winter“, dann „wait“.
	var winter_tasks: Array = loader.call("load_tasks", 3, 7)
	var fox_task: Dictionary = {}
	for task in winter_tasks:
		if not ((task as Dictionary).get("fox_path", []) as Array).is_empty():
			fox_task = task
			break
	_expect(not fox_task.is_empty(), "Kein Winter-Fuchs-Level gefunden.")
	var typed_winter: Array[Dictionary] = [fox_task]
	_runner.set("_grade", 3)
	_runner.set("_tasks", typed_winter)
	_runner.call("_load_task", 0)
	_expect(str(_runner.call("_next_unseen_concept")) == "winter", "Winter: erst „winter“, nicht „%s“." % _runner.call("_next_unseen_concept"))
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „winter“ startet nicht.")
	await _finish_tutorial()
	_expect(str(_runner.call("_next_unseen_concept")) == "wait", "Danach kommt „wait“, nicht „%s“." % _runner.call("_next_unseen_concept"))
	_runner.call("_load_task", 0)
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung „wait“ startet nicht.")
	await _finish_tutorial()
	_expect(str(_runner.call("_next_unseen_concept")) == "step", "Nach „wait“ kommt „step“, nicht „%s“." % _runner.call("_next_unseen_concept"))

	# 9) Tempo: „Selbst weiter“ wartet auf „Weiter“, „Vorlesen“ gibt es immer, „Automatisch“ merkt sich der Spielstand.
	_save.reset_data()
	_save.complete_profile_setup("Testkind", "neutral", 2)
	_save.set_reduced_motion(true)
	await _fresh(scene)
	_save.set_code_tutorial_auto(false)
	_expect(not _save.is_code_tutorial_auto(), "„Automatisch“ lässt sich nicht ausschalten.")
	_prepare([_raw_task("man_1"), _raw_task("man_2")])
	_expect(await _wait_until(func() -> bool: return bool(_runner.get("_tutorial_active"))), "Vorführung (manuell) startet nicht.")
	var tut := _tutorial()
	var next_button: Button = tut.get("_next_button")
	var read_button: Button = tut.get("_read_button")
	var auto_button: Button = tut.get("_auto_button")
	_expect(next_button.visible and read_button.visible and auto_button.visible, "Weiter/Vorlesen/Automatisch fehlen.")
	_expect(next_button.size.y >= 52.0 and read_button.size.y >= 52.0 and auto_button.size.y >= 52.0, "Knöpfe der Vorführung sind zu klein.")
	_expect(auto_button.text == "Automatisch: Aus", "Beschriftung „%s“ statt „Automatisch: Aus“." % auto_button.text)
	var first_text := str((tut.get("_say_label") as Label).text)
	await create_timer(3.0).timeout
	_expect(str((tut.get("_say_label") as Label).text) == first_text, "Im Modus „Selbst weiter“ geht die Vorführung von selbst weiter.")
	next_button.pressed.emit()
	_expect(await _wait_until(func() -> bool: return str((tut.get("_say_label") as Label).text) != first_text, 6.0), "„Weiter“ schaltet nicht zum nächsten Schritt.")
	# Vorlesen: bei ausgeschaltetem Vorlesen kommt eine sichtbare Meldung statt Stille.
	_save.set_tts_enabled(false)
	read_button.pressed.emit()
	var status: Label = tut.get("_status_label")
	_expect(status.visible and "ausgeschaltet" in status.text, "Vorlesen ohne Stimme meldet nichts (%s)." % status.text)
	_save.set_tts_enabled(true)
	read_button.pressed.emit()
	_expect(status.visible, "Vorlesen gibt keine Rückmeldung.")
	TTSManager_stop()
	# Die Blase wird nie riesig, auch wenn das Sprechfeld des Runners riesig gemeldet wird.
	tut.call("set_bubble_rect", Rect2(Vector2(142, 0), Vector2(450, 900)))
	tut.call("_layout_fixed")
	var bubble: Control = tut.get("_bubble")
	_expect(bubble.size.y < 260.0, "Die Sprechblase ist %.0f px hoch." % bubble.size.y)
	auto_button.pressed.emit()
	_expect(_save.is_code_tutorial_auto() and auto_button.text == "Automatisch: An", "Der Schalter „Automatisch“ funktioniert nicht.")
	var before_text := str((tut.get("_say_label") as Label).text)
	_expect(await _wait_until(func() -> bool: return str((tut.get("_say_label") as Label).text) != before_text, 8.0), "Mit „Automatisch: An“ geht die Vorführung nicht von selbst weiter.")
	await _finish_tutorial()

	if is_instance_valid(_runner):
		_runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_tutorial: OK (einmalig pro Kind, Wiederherstellung, Überspringen, „?“, Prüfung, Kindwechsel)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_tutorial: " + message)
	quit(1)
