extends SceneTree

## Prüft den Lernbericht im Elternbereich: Seiten (Bericht/Einstellungen/Werkzeuge), Ampel,
## Kinder-Wechsel, Wochenhistorie und CSV/Markdown-Export.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-report FILL_REPORT_DIR=/tmp/fill-report/out \
##     godot --headless --path . --script res://tools/check_learning_report.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm == null:
		printerr("check_learning_report: SaveManager fehlt")
		quit(1)
		return
	sm.complete_profile_setup("Lena", "girl", 2)
	var analytics: Variant = root.get_node_or_null("/root/AnalyticsManager")
	if analytics == null:
		_errors.append("AnalyticsManager fehlt")
	else:
		analytics.call("record_answer", "fill_math", true, 2)
		analytics.call("add_learning_time", "fill_math", 60.0, 2)
		var grade_stats: Dictionary = sm.get_grade_stats("fill_math", 2)
		if int(grade_stats.get("total_questions", 0)) < 1:
			_errors.append("Grade-Analytics: Aufgabe nicht gezählt")
		if int(grade_stats.get("total_time_seconds", 0)) < 60:
			_errors.append("Grade-Analytics: Lernzeit nicht gezählt")
		var recent: Dictionary = sm.get_recent_totals(7)
		if int(recent.get("questions", 0)) < 1 or int(recent.get("time_seconds", 0)) < 60:
			_errors.append("Tageshistorie: Aufgabe/Zeit nicht gezählt")
	sm.set_root("daily_history", {
		Time.get_date_string_from_system(): {
			"date": Time.get_date_string_from_system(),
			"questions": 12, "correct": 9, "sections": 3, "time_seconds": 600
		}
	}, true)
	sm.set_root("grade_analytics", {
		"fill_math": {"2": {"total_questions": 12, "correct_answers": 10, "total_time_seconds": 600, "sections_completed": 3, "sections_attempted": 4}},
		"fill_deutsch": {"2": {"total_questions": 8, "correct_answers": 4, "total_time_seconds": 300, "sections_completed": 1, "sections_attempted": 2}},
	}, true)
	sm.set_root("subject_analytics", {
		"fill_math": {"total_questions": 12, "correct_answers": 10, "total_time_seconds": 600, "sections_completed": 3, "sections_attempted": 4},
		"fill_deutsch": {"total_questions": 8, "correct_answers": 4, "total_time_seconds": 300, "sections_completed": 1, "sections_attempted": 2},
	}, true)
	var test_now := int(Time.get_unix_time_from_system())
	var test_queue := {
		"hakt_1": {"subject": "fill_math", "grade": 2, "due": test_now - 60, "interval": 1, "lapses": 2, "prompt": "Wie viel ist 7 + 5?", "section_title": "Plus und Minus"}
	}
	for index in range(2, 9):
		test_queue["hakt_%d" % index] = {
			"subject": "fill_deutsch", "grade": 2, "due": test_now + index * 3600, "interval": 1, "lapses": 1,
			"prompt": "Testaufgabe %d" % index, "section_title": "Testthema"
		}
	sm.set_root("review_queue", test_queue, true)

	var viewport := SubViewport.new()
	viewport.size = Vector2i(1280, 720)
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var dashboard: Node = load("res://src/parent_zone/ParentDashboard.tscn").instantiate()
	viewport.add_child(dashboard)
	for _frame in 20:
		await process_frame

	var report := dashboard.get_node_or_null("RootMargin/VBox/Pages/Report")
	if report == null:
		_errors.append("LearningReport fehlt")
		_finish()
		return
	if int(dashboard.call("get_current_page")) != 0:
		_errors.append("Elternbereich startet nicht auf der Bericht-Seite")
	if not (report as Control).visible:
		_errors.append("Bericht-Seite ist beim Start nicht sichtbar")
	for node_name in ["SummaryCard", "SubjectsCard", "InsightRow", "TipCard", "Details"]:
		if report.find_child(node_name, true, false) == null:
			_errors.append("Bericht-Baustein fehlt: " + node_name)
	var details := report.find_child("Details", true, false) as Control
	if details != null and details.visible:
		_errors.append("Details sind beim Start nicht eingeklappt")
	var report_texts := _collect_label_texts(report)
	for needle in ["So läuft es in den Fächern", "Das kann Lena schon gut", "Hier braucht Lena noch Übung", "Plus und Minus", "Übt noch"]:
		if not report_texts.contains(needle):
			_errors.append("Bericht zeigt nicht: " + needle)
	report.call("set_details_expanded", true)
	await process_frame
	if details != null and not details.visible:
		_errors.append("Details klappen nicht auf")
	dashboard.call("show_page", 1)
	await process_frame
	if (report as Control).visible or dashboard.find_child("SettingsScroll", true, false) == null or not (dashboard.find_child("SettingsScroll", true, false) as Control).visible:
		_errors.append("Einstellungen-Tab zeigt nicht die Einstellungen")
	dashboard.call("show_page", 2)
	await process_frame
	var tools_page := dashboard.find_child("ToolsScroll", true, false) as Control
	if tools_page == null or not tools_page.visible:
		_errors.append("Werkzeuge-Tab zeigt nicht die Werkzeuge")
	dashboard.call("show_page", 0)
	await process_frame
	var csv := str(report.call("_build_export_data").get("csv", ""))
	var markdown := str(report.call("_build_export_data").get("markdown", ""))
	for needle in ["Kind;Lena", "Datum;Wochentag", "Fach;Klasse", "Mathe", "Wochenplan", "Wie viel ist 7 + 5?"]:
		if not csv.contains(needle):
			_errors.append("CSV enthält nicht: " + needle)
	for needle in ["## Wochenplan", "## Zeitverlauf", "## Was sitzt schon?", "## Wo hakt es?", "## Aufgaben, die noch haken", "## Kompetenz-Heatmap", "Wie viel ist 7 + 5?"]:
		if not markdown.contains(needle):
			_errors.append("Markdown enthält nicht: " + needle)

	var plan_option: OptionButton = report.get("_plan_minutes_option")
	if plan_option == null or plan_option.get_item_count() != 5:
		_errors.append("Zeitbudget-Auswahl im Wochenplan fehlt")
	else:
		report.call("_on_plan_minutes_selected", 3, plan_option)
		for _frame in 8:
			await process_frame
		if int(sm.get_daily_learning_minutes()) != 20:
			_errors.append("Wochenplan-Zeitbudget nicht auf 20 Minuten gesetzt")
		plan_option = report.get("_plan_minutes_option") if report != null else null
		if plan_option != null:
			report.call("_on_plan_minutes_selected", 2, plan_option)
			for _frame in 8:
				await process_frame
	var option: OptionButton = dashboard.get("_children_option")
	if option == null or option.get_item_count() != 1:
		_errors.append("Kinder-Auswahl startet nicht mit 1 Kind")
	var first_id := str(sm.get_active_child_id())
	var second_id := str(sm.add_child_profile("Max", "avatar_002", 0))
	if second_id.is_empty():
		_errors.append("Zweites Kind fehlt")
	for _frame in 12:
		await process_frame
	var side_option: OptionButton = dashboard.get("_children_option")
	if side_option == null or side_option.get_item_count() != 2:
		_errors.append("Kinder-Auswahl zeigt nach dem Anlegen nicht 2 Kinder")
	else:
		dashboard.call("_on_child_selected", 0)
		for _frame in 12:
			await process_frame
		if str(sm.get_active_child_id()) != first_id:
			_errors.append("Kinder-Karte wechselt nicht zurück zu Lena")
	if str(sm.get_active_child_id()) != first_id:
		if sm.switch_child(first_id):
			for _frame in 12:
				await process_frame
		else:
			_errors.append("Rückwechsel zu Lena fehlgeschlagen")
	if report == null or not is_instance_valid(report):
		_errors.append("LearningReport nach Kinderwechsel fehlt")
		return _finish()
	var weak_toggle: Button = report.get("_weak_toggle_button")
	if weak_toggle == null or not weak_toggle.visible:
		_errors.append("Aufgabenliste hat keinen 'Alle anzeigen'-Knopf")
	else:
		report.call("_on_weak_toggle_pressed")
		await process_frame
		var weak_box: VBoxContainer = report.get("_weak_list_box")
		var weak_entries: Array = report.get("_weak_entries")
		if weak_box == null or weak_box.get_child_count() != weak_entries.size():
			_errors.append("Aufgabenliste klappt nicht vollständig auf")

	report.call("_export_report")
	for _frame in 4:
		await process_frame
	var report_dir := OS.get_environment("FILL_REPORT_DIR")
	if report_dir.is_empty():
		_errors.append("FILL_REPORT_DIR fehlt im Test")
	else:
		var dir := DirAccess.open(report_dir)
		if dir == null:
			_errors.append("Report-Ordner fehlt")
		else:
			var csv_found := false
			var md_found := false
			for file_name in dir.get_files():
				if file_name.begins_with("lernbericht_lena_") and file_name.ends_with(".csv"):
					csv_found = true
				if file_name.begins_with("lernbericht_lena_") and file_name.ends_with(".md"):
					md_found = true
			if not csv_found:
				_errors.append("CSV-Export fehlt")
			if not md_found:
				_errors.append("Markdown-Export fehlt")

	# Löschen über die UI: Bestätigung öffnen, abbrechen, dann bestätigen.
	dashboard.call("_on_delete_child_pressed")
	for _frame in 4:
		await process_frame
	if dashboard.get("_remove_child_overlay") == null:
		_errors.append("Lösch-Bestätigung öffnet nicht")
	else:
		dashboard.call("_close_remove_child_confirm")
		for _frame in 4:
			await process_frame
		if dashboard.get("_remove_child_overlay") != null:
			_errors.append("Lösch-Bestätigung schließt bei Abbruch nicht")
		dashboard.call("_on_delete_child_pressed")
		for _frame in 4:
			await process_frame
		dashboard.call("_confirm_remove_child")
		for _frame in 12:
			await process_frame
		if sm.get_child_profiles().size() != 1:
			_errors.append("Kind wurde über die UI nicht gelöscht")
		if str(sm.get_profile_name()) != "Max":
			_errors.append("Nach Löschen von Lena ist nicht Max aktiv: " + str(sm.get_profile_name()))
		dashboard.call("_on_delete_child_pressed")
		for _frame in 4:
			await process_frame
		if dashboard.get("_remove_child_overlay") != null:
			_errors.append("Letztes Kind öffnet trotzdem die Lösch-Bestätigung")
	_finish()


func _collect_label_texts(node: Node) -> String:
	var parts: PackedStringArray = []
	for child in node.find_children("*", "Label", true, false):
		parts.append((child as Label).text)
	return "\n".join(parts)


func _finish() -> void:
	if _errors.is_empty():
		print("check_learning_report: OK (Bericht, Seiten, Kinderwechsel, Historie, CSV/MD-Export)")
		quit(0)
		return
	for error in _errors:
		printerr("check_learning_report: " + error)
	quit(1)
