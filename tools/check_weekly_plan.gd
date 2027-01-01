extends SceneTree

## Prüft den adaptiven Wochenplan und die konkrete Aufgabenliste („was hakt“).
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-week FILL_LESSONS_DIR=/tmp/fill-week/lessons \
##     godot --headless --path . --script res://tools/check_weekly_plan.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	var reviews: Variant = root.get_node_or_null("/root/ReviewManager")
	var planner: Variant = root.get_node_or_null("/root/WeeklyPlanManager")
	if sm == null or reviews == null or planner == null:
		printerr("check_weekly_plan: Autoloads fehlen")
		quit(1)
		return
	sm.complete_profile_setup("Lena", "girl", 2)
	sm.set_root("section_progress", {
		"fill_math": {"2": 2},
		"fill_deutsch": {"2": 1},
	}, true)
	sm.set_daily_learning_minutes(15)

	# Eine echte Aufgabe aus dem Index (ohne gespeicherten Prompt) muss
	# nachträglich aufgelöst werden.
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/deutsch_k2.json"))
	var real_id := ""
	var real_prompt := ""
	if data is Dictionary:
		var sections: Variant = (data as Dictionary).get("sections", [])
		if sections is Array and not (sections as Array).is_empty():
			var first_section := (sections as Array)[0] as Dictionary
			var tasks: Variant = first_section.get("tasks", [])
			if tasks is Array and not (tasks as Array).is_empty():
				var first_task := (tasks as Array)[0] as Dictionary
				real_id = str(first_task.get("id", ""))
				real_prompt = str(first_task.get("prompt", ""))
	var now := int(Time.get_unix_time_from_system())
	var queue := {}
	if not real_id.is_empty():
		queue[real_id] = {"subject": "fill_deutsch", "grade": 2, "due": now - 60, "interval": 1, "lapses": 2}
	queue["test_math_1"] = {
		"subject": "fill_math", "grade": 2, "due": now - 30, "interval": 1, "lapses": 3,
		"prompt": "Wie viel ist 7 + 5?", "section_id": "ma_k2_plus", "section_title": "Plus und Minus"
	}
	queue["test_math_2"] = {
		"subject": "fill_math", "grade": 2, "due": now + 2 * 86400, "interval": 3, "lapses": 1,
		"prompt": "Wie viel ist 9 - 4?", "section_id": "ma_k2_minus", "section_title": "Plus und Minus"
	}
	queue["test_later"] = {
		"subject": "fill_math", "grade": 2, "due": now + 20 * 86400, "interval": 14, "lapses": 1,
		"prompt": "Spätere Aufgabe", "section_id": "ma_k2_spaeter", "section_title": "Später"
	}
	sm.set_root("review_queue", queue, true)

	var pending: Array = reviews.call("get_pending_entries", false, 100)
	if pending.size() != 4:
		_errors.append("Pending-Liste: erwartet 4, gefunden %d" % pending.size())
	if not real_id.is_empty():
		for entry in pending:
			if str(entry.get("task_id", "")) == real_id:
				if str(entry.get("prompt", "")) != real_prompt:
					_errors.append("Index-Prompt nicht aufgelöst: '%s'" % str(entry.get("prompt", "")))
	var weakest: Array = reviews.call("get_weakest_entries", 100)
	if weakest.is_empty() or str(weakest[0].get("task_id", "")) != "test_math_1":
		_errors.append("Schwächste Aufgabe ist nicht die mit 3 Fehlversuchen")

	var plan: Dictionary = planner.call("build_weekly_plan", 7)
	var days: Array = plan.get("days", [])
	if days.size() != 7:
		_errors.append("Plan hat nicht 7 Tage")
	if int(plan.get("daily_minutes", 0)) != 15:
		_errors.append("Zeitbudget nicht übernommen")
	var totals: Dictionary = plan.get("totals", {})
	if int(totals.get("reviews", 0)) < 2:
		_errors.append("Geplante Wiederholungen fehlen")
	if int(totals.get("new_sections", 0)) <= 0:
		_errors.append("Keine neuen Abschnitte geplant")
	if int(totals.get("minutes", 0)) <= 0:
		_errors.append("Gesamtzeit ist 0")
	if int(totals.get("unscheduled_reviews", 0)) < 1:
		_errors.append("Spätere Wiederholung nicht als ungeplant markiert")
	var today: Dictionary = plan.get("today", {})
	if (today.get("reviews", []) as Array).is_empty():
		_errors.append("Heute sind keine fälligen Wiederholungen geplant")
	var first_review_lapses := 0
	for entry in today.get("reviews", []):
		first_review_lapses = maxi(first_review_lapses, int(entry.get("lapses", 0)))
	if first_review_lapses < 3:
		_errors.append("Fällige Aufgabe mit 3 Fehlversuchen nicht zuerst geplant")

	sm.set_daily_learning_minutes(5)
	var short_plan: Dictionary = planner.call("build_weekly_plan", 7)
	if int(short_plan.get("daily_minutes", 0)) != 5:
		_errors.append("Zeitbudget 5 Minuten nicht übernommen")
	var short_totals: Dictionary = short_plan.get("totals", {})
	if int(short_totals.get("minutes", 0)) > 7 * 5:
		_errors.append("Kurzplan überschreitet 5 Minuten pro Tag")
	sm.set_daily_learning_minutes(15)
	var first_child := str(sm.get_active_child_id())
	var second_child := str(sm.add_child_profile("Max", "avatar_002", 0))
	if second_child.is_empty():
		_errors.append("Zweites Kind für Planvergleich fehlt")
	else:
		sm.set_daily_learning_minutes(10)
		var max_plan: Dictionary = planner.call("build_weekly_plan", 7)
		var max_totals: Dictionary = max_plan.get("totals", {})
		if int(max_plan.get("daily_minutes", 0)) != 10:
			_errors.append("Max-Zeitbudget nicht im Plan")
		if int(max_totals.get("reviews", -1)) != 0:
			_errors.append("Max erbt Wiederholungen von Lena")
		if int(max_totals.get("new_sections", 0)) <= 0:
			_errors.append("Max-Plan enthält keine neuen Ziele")
		sm.switch_child(first_child)
		var lena_plan: Dictionary = planner.call("build_weekly_plan", 7)
		if int(lena_plan.get("daily_minutes", 0)) != 15:
			_errors.append("Lena-Zeitbudget nach Rückwechsel nicht im Plan")
		if int(lena_plan.get("totals", {}).get("reviews", 0)) < 2:
			_errors.append("Lena-Plan hat nach Rückwechsel keine Wiederholungen")

	if _errors.is_empty():
		print("check_weekly_plan: OK (Reviews, neue Ziele, Zeitbudget pro Kind, Aufgabenauflösung)")
		quit(0)
		return
	for error in _errors:
		printerr("check_weekly_plan: " + error)
	quit(1)
