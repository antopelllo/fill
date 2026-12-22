extends SceneTree

# Prüft den Elternbericht „Programmieren genauer“:
# - Konzept je Aufgabe (Bedingung, Winter, Zauberspruch, Steine, Sammeln …),
# - Ampel aus Erstversuch, Tipps und gezeigter Lösung (erst ab 3 Aufgaben),
# - AnalyticsManager.record_code_task speichert pro Kind und Klasse,
# - der Runner meldet jede Aufgabe genau einmal (nicht in Wiederholungen/Prüfungen),
# - Bericht-Karte, Satz in Alltagssprache, Übungstipp, CSV- und Markdown-Export,
# - Wochenplan schlägt das schwächste Konzept samt Abschnitt vor.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_concepts.gd

var _errors: Array[String] = []
var _save: Node
var _analytics: Node


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _wait_until(callable: Callable, seconds: float = 10.0) -> bool:
	var waited := 0.0
	while waited < seconds:
		if callable.call():
			return true
		await create_timer(0.1).timeout
		waited += 0.1
	return bool(callable.call())


func _concepts() -> GDScript:
	return load("res://src/subjects/fill_code/CodeConcepts.gd") as GDScript


func _task_of(grade: int, section_id: String) -> Dictionary:
	var loader := load("res://src/subjects/fill_code/CodeLessonLoader.gd") as GDScript
	var tasks: Array = loader.call("load_tasks_by_id", grade, section_id)
	return tasks[0] if not tasks.is_empty() else {}


func _run() -> void:
	root.size = Vector2i(1280, 720)
	_save = root.get_node_or_null("SaveManager")
	_analytics = root.get_node_or_null("AnalyticsManager")
	_save.complete_profile_setup("Lena", "girl", 2)
	_save.set_code_tutorials_enabled(false)
	_save.set_reduced_motion(true)
	_save.set_selected_grade(2)

	# 1) Konzept je Aufgabe
	var expectations := {
		"code_k1_s01": "sequence", "code_k1_s02": "turn", "code_k1_s05": "debug", "code_k4_s08": "function",
		"code_k1_s07": "stones", "code_k4_s09": "condition", "code_k4_s10": "condition", "code_k2_s08": "winter", "code_k3_s08": "winter",
	}
	for section_id in expectations:
		var grade := int(str(section_id)[6])
		var task := _task_of(grade, str(section_id))
		_expect(not task.is_empty(), "%s: keine Aufgaben." % section_id)
		if not task.is_empty():
			var got := str(_concepts().call("concept_for_task", task))
			_expect(got == str(expectations[section_id]), "%s: Konzept %s statt %s." % [section_id, got, expectations[section_id]])

	# 2) Ampel
	var concepts := _concepts()
	_expect(str(concepts.call("rating", {"tasks": 2, "first_try": 2}).get("state")) == "none", "Unter 3 Aufgaben gibt es keine Ampel.")
	_expect(str(concepts.call("rating", {"tasks": 5, "first_try": 5}).get("state")) == "sitzt", "5 von 5 im ersten Versuch sitzt nicht.")
	_expect(str(concepts.call("rating", {"tasks": 5, "first_try": 3, "hint_tasks": 1}).get("state")) == "uebt", "3 von 5 mit einem Tipp übt nicht noch.")
	_expect(str(concepts.call("rating", {"tasks": 5, "first_try": 1, "shown": 2}).get("state")) == "hakt", "1 von 5 mit gezeigter Lösung hakt nicht.")
	_expect(str(concepts.call("rating", {"tasks": 5, "first_try": 5, "shown": 5}).get("state")) != "sitzt", "Gezeigte Lösungen werden nicht abgezogen.")

	# 3) Speichern pro Kind und Klasse
	for index in 5:
		_analytics.call("record_code_task", 2, "loop", index < 4, 1 if index < 4 else 2, 0, false, 3)
	for index in 4:
		_analytics.call("record_code_task", 2, "debug", false, 3, 3, index < 2, 0)
	var stored: Dictionary = (_save.call("get_grade_stats", "fill_code", 2) as Dictionary).get("concepts", {})
	_expect(int((stored.get("loop", {}) as Dictionary).get("tasks", 0)) == 5, "loop: %d statt 5 Aufgaben gespeichert." % int((stored.get("loop", {}) as Dictionary).get("tasks", 0)))
	_expect(int((stored.get("debug", {}) as Dictionary).get("shown", 0)) == 2, "debug: Lösung-gezeigt-Zähler stimmt nicht.")
	_expect(int((stored.get("debug", {}) as Dictionary).get("hint_tasks", 0)) == 4, "debug: Tipp-Zähler stimmt nicht.")
	var rows: Array = concepts.call("report_rows")
	_expect(rows.size() == 2 and str((rows[0] as Dictionary).get("id")) == "loop", "Zeilen in falscher Reihenfolge oder Anzahl (%d)." % rows.size())
	_expect(str((rows[0] as Dictionary).get("state")) == "sitzt" and str((rows[1] as Dictionary).get("state")) == "hakt", "Ampel loop/debug ist %s/%s." % [(rows[0] as Dictionary).get("state"), (rows[1] as Dictionary).get("state")])
	var sentence := str(concepts.call("sentence", "Lena", rows))
	_expect("Lena" in sentence and "Wiederhole-Blöcke" in sentence and "Fehlersuche" in sentence and sentence.ends_with("."), "Satz unpassend: %s" % sentence)
	var weakest: Dictionary = concepts.call("weakest", rows)
	_expect(str(weakest.get("id", "")) == "debug", "Schwächstes Konzept ist %s statt debug." % weakest.get("id", ""))

	# 4) Wochenplan
	var planner := root.get_node_or_null("WeeklyPlanManager")
	var focus: Dictionary = planner.call("get_code_focus")
	_expect(str(focus.get("concept", "")) == "debug" and not str(focus.get("section_title", "")).is_empty(), "Wochenplan: Fokus %s." % focus)
	_expect(((planner.call("build_weekly_plan") as Dictionary).get("code_focus", {}) as Dictionary).get("concept", "") == "debug", "build_weekly_plan enthält den Fokus nicht.")

	# 5) Zweites Kind sieht nichts
	var first_child := str(_save.call("get_active_child_id"))
	var second_child := str(_save.call("add_child_profile", "Max", "avatar_002", 2))
	_save.call("switch_child", second_child)
	_expect((concepts.call("report_rows") as Array).is_empty(), "Zweites Kind erbt Konzept-Daten.")
	_save.call("switch_child", first_child)
	_expect((concepts.call("report_rows") as Array).size() == 2, "Erstes Kind verliert Konzept-Daten.")

	# 6) Bericht und Export
	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var dashboard: Node = load("res://src/parent_zone/ParentDashboard.tscn").instantiate()
	viewport.add_child(dashboard)
	for _frame in 20:
		await process_frame
	var report := dashboard.get_node_or_null("RootMargin/VBox/Pages/Report")
	_expect(report != null, "Bericht fehlt.")
	if report != null:
		_expect(report.find_child("CodeConceptsCard", true, false) != null, "Karte „Programmieren genauer“ fehlt.")
		_expect(report.find_child("Concept_loop", true, false) != null and report.find_child("Concept_debug", true, false) != null, "Konzept-Zeilen fehlen.")
		_expect(report.find_child("CodeFocusTip", true, false) != null, "Übungstipp fehlt.")
		var export_data: Dictionary = report.call("_build_export_data")
		_expect("Programmier-Konzept;Aufgaben" in str(export_data.get("csv", "")) and "Fehlersuche" in str(export_data.get("csv", "")), "CSV ohne Konzept-Tabelle.")
		_expect("## Programmieren genauer" in str(export_data.get("markdown", "")) and "| Fehlersuche |" in str(export_data.get("markdown", "")), "Markdown ohne Konzept-Tabelle.")
	dashboard.queue_free()
	viewport.queue_free()
	await process_frame

	# 7) Runner meldet genau einmal; Wiederholung zählt nicht
	_save.set_root("grade_analytics", {}, true)
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	var runner := scene.instantiate()
	root.add_child(runner)
	await process_frame
	await process_frame
	var task_one: Dictionary = (runner.get("_task") as Dictionary)
	var first_concept := str(concepts.call("concept_for_task", task_one))
	(runner.get("program_bar") as Control).call("replace_program", runner.call("_solution_program"))
	(runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(runner.get("_task_done"))), "Aufgabe im Runner endet nicht.")
	var entry: Dictionary = ((_save.call("get_grade_stats", "fill_code", 2) as Dictionary).get("concepts", {}) as Dictionary).get(first_concept, {})
	_expect(int(entry.get("tasks", 0)) == 1 and int(entry.get("first_try", 0)) == 1, "Runner meldet %s statt 1 Aufgabe im ersten Versuch." % entry)
	runner.set("_replay_level", true)
	runner.call("_load_task", 0)
	runner.set("_replay_level", true)
	(runner.get("program_bar") as Control).call("replace_program", runner.call("_solution_program"))
	(runner.get("run_button") as Button).pressed.emit()
	_expect(await _wait_until(func() -> bool: return bool(runner.get("_task_done"))), "Wiederholung endet nicht.")
	entry = ((_save.call("get_grade_stats", "fill_code", 2) as Dictionary).get("concepts", {}) as Dictionary).get(first_concept, {})
	_expect(int(entry.get("tasks", 0)) == 1, "Wiederholung zählt im Bericht mit (%d)." % int(entry.get("tasks", 0)))
	runner.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_concepts: OK (Konzepte, Ampel, Speicher, Runner, Bericht, Export, Wochenplan)")
		quit(0)
		return
	for message in _errors:
		push_error("check_code_concepts: " + message)
		print("check_code_concepts: " + message)
	quit(1)
