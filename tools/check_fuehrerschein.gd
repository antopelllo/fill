extends SceneTree

# Prüft die Führerschein-Metadaten, Fortschrittsberechnung, Prüfung,
# Zertifikatsausstellung und die neue Pfad-Ansicht.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/opencode/fill-fuehrerschein \
#     godot --headless --path . --script res://tools/check_fuehrerschein.gd

const SCHEMES := ["medien", "code"]
const SUBJECT_BY_SCHEME := {
	"medien": "fill_medienkompetenz",
	"code": "fill_code"
}
const LESSON_FILE_BY_GRADE := {
	"medien": "res://data/lessons/medien_k%d.json",
	"code": "res://data/lessons/code_k%d.json"
}

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var save: Node = root.get_node_or_null("/root/SaveManager")
	var manager: Node = root.get_node_or_null("/root/FuehrerscheinManager")
	if save == null or manager == null:
		printerr("check_fuehrerschein: Autoloads fehlen.")
		quit(1)
		return
	save.reset_data()
	save.set_code_tutorials_enabled(false)
	_check_metadata(manager)
	_check_progress(save, manager)
	_check_exam_and_certificate(save, manager)
	await _check_views(save, manager)
	await _check_runner_launches(save, manager)
	await _check_completion(save, manager)
	save.reset_progress()
	if manager.has_certificate("medien", 2):
		_errors.append("reset_progress entfernt das Zertifikat nicht.")
	if not manager.get_exam_result("medien", 2).is_empty():
		_errors.append("reset_progress entfernt das Prüfungsergebnis nicht.")
	if _errors.is_empty():
		print("check_fuehrerschein: OK")
		quit(0)
	else:
		for error in _errors:
			printerr("check_fuehrerschein: " + error)
		quit(1)


func _check_metadata(manager: Node) -> void:
	var ids: Array = manager.get_scheme_ids()
	if ids.size() != 2:
		_errors.append("Es wurden %d Führerscheine geladen, erwartet 2." % ids.size())
		return
	for scheme_id in SCHEMES:
		var scheme: Dictionary = manager.get_scheme(scheme_id)
		if scheme.is_empty():
			_errors.append("Schema fehlt: " + scheme_id)
			continue
		var levels_value: Variant = scheme.get("levels", [])
		if not (levels_value is Array) or (levels_value as Array).size() != 5:
			_errors.append("%s: Es müssen fünf Stufen vorhanden sein." % scheme_id)
			continue
		for level_value in (levels_value as Array):
			var level: Dictionary = level_value as Dictionary
			var grade := int(level.get("grade", -1))
			if grade < 0 or grade > 4:
				_errors.append("%s: Ungültige Klasse %d." % [scheme_id, grade])
				continue
			var lesson := _load_lesson(scheme_id, grade)
			var sections_value: Variant = lesson.get("sections", [])
			var sections: Array = []
			if sections_value is Array:
				sections = sections_value as Array
			var by_id: Dictionary = {}
			for section_value in sections:
				if section_value is Dictionary:
					by_id[str((section_value as Dictionary).get("id", ""))] = section_value
			var modules_value: Variant = level.get("modules", [])
			var modules: Array = []
			if modules_value is Array:
				modules = modules_value as Array
			if modules.is_empty():
				_errors.append("%s K%d: Keine Module." % [scheme_id, grade])
			for module_value in modules:
				var module: Dictionary = module_value as Dictionary
				var section_id := str(module.get("section_id", ""))
				if not by_id.has(section_id):
					_errors.append("%s K%d: Abschnitt fehlt: %s" % [scheme_id, grade, section_id])
					continue
				var expected_title := str((by_id[section_id] as Dictionary).get("title", ""))
				if str(module.get("title", "")) != expected_title:
					_errors.append("%s K%d: Titel weicht ab: %s != %s" % [scheme_id, grade, str(module.get("title", "")), expected_title])
			var exam_value: Variant = level.get("exam", {})
			if not (exam_value is Dictionary):
				_errors.append("%s K%d: Prüfung fehlt." % [scheme_id, grade])
				continue
			var exam: Dictionary = exam_value as Dictionary
			if int(exam.get("question_count", 0)) != 10:
				_errors.append("%s K%d: Prüfung hat nicht 10 Aufgaben." % [scheme_id, grade])
			if absf(float(exam.get("pass_ratio", 0.0)) - 0.6) > 0.001:
				_errors.append("%s K%d: Bestehensgrenze ist nicht 60%%." % [scheme_id, grade])


func _check_progress(save: Node, manager: Node) -> void:
	var progress: Dictionary = manager.get_level_progress("medien", 2)
	if int(progress.get("completed", -1)) != 0:
		_errors.append("Frischer Spielstand: Medien K2 hat nicht 0 Module.")
	if int(progress.get("next_index", -1)) != 0:
		_errors.append("Frischer Spielstand: nächste Station ist nicht Modul 1.")
	if bool(progress.get("exam_passed", true)):
		_errors.append("Frischer Spielstand: Prüfung gilt als bestanden.")
	if bool(progress.get("certificate_issued", true)):
		_errors.append("Frischer Spielstand: Zertifikat gilt als ausgestellt.")
	save.set_root("section_progress", {
		"fill_medienkompetenz": {"2": 5},
		"fill_code": {"0": 2}
	}, true)
	progress = manager.get_level_progress("medien", 2)
	if int(progress.get("completed", 0)) != 5:
		_errors.append("Fortschritt aus section_progress ergibt nicht 5/5.")
	if bool(progress.get("complete", true)):
		_errors.append("5/5 Module ohne Prüfung gelten als abgeschlossen.")
	var code_progress: Dictionary = manager.get_level_progress("code", 0)
	if int(code_progress.get("completed", 0)) != 2:
		_errors.append("Code K0: 2/4 Module aus section_progress erwartet.")
	var ids: Array = manager.get_level_module_ids("code", 0)
	if ids.size() != 4:
		_errors.append("Code K0: Modul-IDs unvollständig.")


func _check_exam_and_certificate(save: Node, manager: Node) -> void:
	if manager.record_exam_result("medien", 2, 5, 10):
		_errors.append("Prüfung mit 5/10 gilt als bestanden.")
	if manager.has_certificate("medien", 2):
		_errors.append("Zertifikat trotz nicht bestandener Prüfung ausgestellt.")
	if not manager.record_exam_result("medien", 2, 6, 10):
		_errors.append("Prüfung mit 6/10 gilt nicht als bestanden.")
	if not manager.has_certificate("medien", 2):
		_errors.append("Zertifikat nach bestandener Prüfung und 5/5 Modulen fehlt.")
	var certificate: Dictionary = manager.get_certificate("medien", 2)
	if str(certificate.get("title", "")) != "Medien-Sicher":
		_errors.append("Zertifikatstitel ist nicht Medien-Sicher.")
	if int(certificate.get("grade", -1)) != 2:
		_errors.append("Zertifikat speichert die falsche Klasse.")
	if str(certificate.get("name", "")).is_empty():
		_errors.append("Zertifikat speichert keinen Namen.")
	var before := str(certificate.get("issued", 0))
	manager.record_exam_result("medien", 2, 10, 10)
	var after: Dictionary = manager.get_certificate("medien", 2)
	if str(after.get("issued", 0)) != before:
		_errors.append("Erneute Prüfung überschreibt das Ausstellungsdatum.")
	# Launches werden nur für das passende Fach und die passende Klasse ausgegeben.
	manager.set("_pending_launch", {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "module",
		"section_id": "me_k2_s02",
		"section_index": 1
	})
	var launch: Dictionary = manager.consume_launch("fill_code", 2)
	if not launch.is_empty():
		_errors.append("Launch wird an das falsche Fach ausgegeben.")
	launch = manager.consume_launch("fill_medienkompetenz", 1)
	if not launch.is_empty():
		_errors.append("Launch wird an die falsche Klasse ausgegeben.")
	launch = manager.consume_launch("fill_medienkompetenz", 2)
	if str(launch.get("mode", "")) != "module" or str(launch.get("section_id", "")) != "me_k2_s02":
		_errors.append("Modul-Launch wurde nicht korrekt ausgegeben.")
	if not manager.consume_launch("fill_medienkompetenz", 2).is_empty():
		_errors.append("Launch wurde nicht verbraucht.")


func _check_views(save: Node, manager: Node) -> void:
	manager.active_scheme_id = "medien"
	save.set_selected_grade(2)
	var view: Control = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
	root.add_child(view)
	for i in 3:
		await process_frame
	var path: Control = view.get("_path") as Control
	if path == null:
		_errors.append("FuehrerscheinView: Pfad fehlt.")
	else:
		if path.get_node_count() != 6:
			_errors.append("FuehrerscheinView: %d Pfadknoten, erwartet 6 (5 Module + Prüfungs-Flagge)." % path.get_node_count())
	# Heft-Look statt Bild: Papier über den ganzen Bildschirm, Kritzeleien auf der Bühne.
	var paper := view.get("_paper") as Control
	if paper == null or not (paper.get_script() as Script).resource_path.ends_with("HubDecor.gd") \
			or paper.get_anchor(SIDE_RIGHT) != 1.0 or paper.get_anchor(SIDE_BOTTOM) != 1.0:
		_errors.append("FuehrerscheinView: Das Heftpapier fehlt oder füllt den Bildschirm nicht.")
	var decor := view.get("_decor") as Control
	if decor == null or str(decor.get("scheme_id")) != "medien":
		_errors.append("FuehrerscheinView: Die Medienstadt-Kritzeleien fehlen.")
	for child in view.find_children("*", "TextureRect", true, false):
		var texture := (child as TextureRect).texture
		if texture != null and texture.resource_path.contains("bg_journey"):
			_errors.append("FuehrerscheinView: Es wird noch ein alter Reise-Hintergrund verwendet.")
	if view.get("_tabs_row") != null:
		_errors.append("FuehrerscheinView: Der Medien/Code-Umschalter darf nicht mehr vorhanden sein.")
	if view.get("_cta_button") != null:
		_errors.append("FuehrerscheinView: Kein separater Modul-starten-Button erlaubt.")
	if view.get("_gear_button") != null:
		_errors.append("FuehrerscheinView: Das Zahnrad soll entfernt sein.")
	if view.get("_scheme_title") != null:
		_errors.append("FuehrerscheinView: Die separate Titelzeile soll entfernt sein.")
	var emblem: Control = view.get("_emblem") as Control
	if emblem == null or not bool(emblem.get("_unlocked")):
		_errors.append("FuehrerscheinView: Zertifikat-Emblem ist nach Ausstellung nicht freigeschaltet.")
	if view.get("_footer_cert") != null:
		_errors.append("FuehrerscheinView: Keine zusätzliche Footer-Zertifikatsschaltfläche nötig.")
	view._on_emblem_pressed()
	await process_frame
	var overlay: Control = view.get("_overlay") as Control
	if overlay == null or not overlay.get_script().resource_path.ends_with("CertificateView.gd"):
		_errors.append("FuehrerscheinView: Klick auf das bunte Emblem öffnet nicht das Zertifikat.")
	view._close_overlay()
	view.queue_free()
	await process_frame

	# Frische Stufe: nur das aktuelle Modul ist offen, die Prüfung bleibt gesperrt.
	manager.active_scheme_id = "medien"
	save.set_root("section_progress", {"fill_medienkompetenz": {"0": 0}}, true)
	save.set_selected_grade(0)
	view = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
	root.add_child(view)
	for i in 3:
		await process_frame
	emblem = view.get("_emblem") as Control
	if emblem == null or bool(emblem.get("_unlocked")):
		_errors.append("FuehrerscheinView: Graues Emblem darf noch nicht freigeschaltet sein.")
	path = view.get("_path") as Control
	if path == null or path.get_node_count() != 5:
		_errors.append("FuehrerscheinView K0: 4 Module + Prüfungs-Flagge erwartet.")
	else:
		for child in path.get_children():
			if child is Button:
				var node := child as Button
				var data: Variant = node.get("_data")
				if data is Dictionary:
					var state := str((data as Dictionary).get("state", ""))
					if state == "open" and not node.disabled:						_errors.append("FuehrerscheinView: Zukünftige Module sind nicht gesperrt.")
					if state == "current" and node.disabled:
						_errors.append("FuehrerscheinView: Das aktuelle Modul ist gesperrt.")
					_check_station_layout(node, state)
		var content := view.get("_safe_content") as Control
		if content == null or not content.size.is_equal_approx(Vector2(1280, 720)):
			_errors.append("FuehrerscheinView: Die Reise-Bühne ist nicht 1280×720.")
		elif not path.position.is_equal_approx(Vector2(210, 280)):
			_errors.append("FuehrerscheinView: Der Pfad liegt nicht auf der gemalten Bühne (%s)." % str(path.position))
	view._on_exam_pressed()
	if not manager.peek_launch().is_empty():
		_errors.append("FuehrerscheinView: Die Prüfung startet trotz fehlender Module.")
	view._change_grade(1)
	await process_frame
	if int(view.get("_grade")) != 1 or (view.get("_class_label") as Label).text != "Klasse 1":
		_errors.append("FuehrerscheinView: Klassenwechsel funktioniert nicht.")
	view._change_grade(1)
	await process_frame
	if int(view.get("_grade")) != 2 or (view.get("_class_label") as Label).text != "Klasse 2":
		_errors.append("FuehrerscheinView: Rückwechsel auf Klasse 2 funktioniert nicht.")
	view.queue_free()
	await process_frame

	manager.active_scheme_id = "code"
	save.set_selected_grade(2)
	view = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
	root.add_child(view)
	for i in 3:
		await process_frame
	path = view.get("_path") as Control
	var code_k2_modules: int = manager.get_level_module_ids("code", 2).size()
	if path == null or path.get_node_count() != code_k2_modules + 1:
		_errors.append("FuehrerscheinView Code K2: %d Pfadknoten, erwartet %d (%d Module + Prüfungs-Flagge)." % [0 if path == null else path.get_node_count(), code_k2_modules + 1, code_k2_modules])
	view.queue_free()
	await process_frame
	# Alle Stationen müssen auf den Bildschirm passen (auch Klasse 4 mit den meisten Modulen).
	for code_grade in [1, 2, 3, 4]:
		save.set_selected_grade(code_grade)
		view = load("res://src/core_ui/FuehrerscheinView.tscn").instantiate()
		root.add_child(view)
		for i in 4:
			await process_frame
		path = view.get("_path") as Control
		if path != null:
			var extent: Vector2 = path.call("get_extent")
			var global_left := path.global_position.x + extent.x
			var global_right := path.global_position.x + extent.y
			if global_left < 150.0 or global_right > 1280.0 - 20.0:
				_errors.append("FuehrerscheinView Code K%d: Stationen reichen von %.0f bis %.0f px, das passt nicht auf den Bildschirm." % [code_grade, global_left, global_right])
		view.queue_free()
		await process_frame
	save.set_selected_grade(2)
	manager.active_scheme_id = "medien"
	var certificate_view: Control = load("res://src/core_ui/CertificateView.tscn").instantiate()
	root.add_child(certificate_view)
	certificate_view.setup("medien", 2)
	for i in 3:
		await process_frame
	var card: Control = certificate_view.get("_card") as Control
	if card == null or card.size.x < 800.0 or card.size.y < 500.0:
		_errors.append("CertificateView: Zertifikatskarte fehlt oder ist zu klein.")
	certificate_view.queue_free()
	await process_frame


func _check_runner_launches(save: Node, manager: Node) -> void:
	root.size = Vector2i(1280, 720)
	var medien_module_launch := {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "module",
		"section_id": "me_k2_s04",
		"section_index": 3
	}
	manager.set("_pending_launch", medien_module_launch)
	save.set_selected_grade(2)
	var runner: Control = load("res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 4:
		await process_frame
	var tasks: Array = runner.get("_tasks")
	if tasks.size() != 10:
		_errors.append("Medien-Modul liefert %d statt 10 Aufgaben." % tasks.size())
	if not tasks.is_empty() and str((tasks[0] as Dictionary).get("section_id", "")) != "me_k2_s04":
		_errors.append("Medien-Modul startet nicht den gewählten Abschnitt.")
	runner.queue_free()
	await process_frame

	manager.set("_pending_launch", {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "exam",
		"section_id": "",
		"section_index": -1
	})
	runner = load("res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 4:
		await process_frame
	tasks = runner.get("_tasks")
	if tasks.size() != 10:
		_errors.append("Medien-Prüfung liefert %d statt 10 Aufgaben." % tasks.size())
	var seen_sections: Dictionary = {}
	for task in tasks:
		seen_sections[str((task as Dictionary).get("section_id", ""))] = true
	if seen_sections.size() < 4:
		_errors.append("Medien-Prüfung mischt zu wenige Abschnitte (%d)." % seen_sections.size())
	runner.queue_free()
	await process_frame

	manager.set("_pending_launch", {
		"scheme_id": "code",
		"subject_id": "fill_code",
		"grade": 2,
		"mode": "module",
		"section_id": "code_k2_s03",
		"section_index": 2
	})
	runner = load("res://src/subjects/fill_code/CodeRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 4:
		await process_frame
	tasks = runner.get("_tasks")
	if tasks.size() != 10:
		_errors.append("Code-Modul liefert %d statt 10 Aufgaben." % tasks.size())
	for task in tasks:
		if str((task as Dictionary).get("section_id", "")) != "code_k2_s03":
			_errors.append("Code-Modul mischt fremde Abschnitte.")
			break
	runner.queue_free()
	await process_frame

	manager.set("_pending_launch", {
		"scheme_id": "code",
		"subject_id": "fill_code",
		"grade": 2,
		"mode": "exam",
		"section_id": "",
		"section_index": -1
	})
	runner = load("res://src/subjects/fill_code/CodeRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 4:
		await process_frame
	tasks = runner.get("_tasks")
	if tasks.size() != 10:
		_errors.append("Code-Prüfung liefert %d statt 10 Aufgaben." % tasks.size())
	seen_sections.clear()
	for task in tasks:
		seen_sections[str((task as Dictionary).get("section_id", ""))] = true
	if seen_sections.size() < 5:
		_errors.append("Code-Prüfung mischt zu wenige Abschnitte (%d)." % seen_sections.size())
	runner.queue_free()
	await process_frame
	save.reset_progress()


func _check_completion(save: Node, manager: Node) -> void:
	save.reset_progress()
	# Ein späteres Modul aus dem Pfad darf den linearen Fortschritt nicht überspringen.
	manager.set("_pending_launch", {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "module",
		"section_id": "me_k2_s04",
		"section_index": 3
	})
	save.set_selected_grade(2)
	var runner: Control = load("res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 3:
		await process_frame
	var tasks: Array = runner.get("_tasks")
	runner.set("_correct", tasks.size())
	runner.call("_finish_session")
	await process_frame
	if save.get_section_index("fill_medienkompetenz", 2) != 0:
		_errors.append("Ein späteres Modul hat den linearen Fortschritt übersprungen.")
	var stickers: Dictionary = save.get_root("stickers", {})
	if not stickers.has("me_k2_s04"):
		_errors.append("Modul-Abschluss erzeugt keinen Sticker.")
	runner.queue_free()
	await process_frame

	# Das aktuelle nächste Modul darf den Fortschritt weiterzählen.
	manager.set("_pending_launch", {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "module",
		"section_id": "me_k2_s01",
		"section_index": 0
	})
	runner = load("res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 3:
		await process_frame
	tasks = runner.get("_tasks")
	runner.set("_correct", tasks.size())
	runner.call("_finish_session")
	await process_frame
	if save.get_section_index("fill_medienkompetenz", 2) != 1:
		_errors.append("Das nächste Modul zählt den Fortschritt nicht weiter.")
	runner.queue_free()
	await process_frame

	# Prüfung über den Runner: 5/5 Module + 10/10 richtige = Zertifikat.
	save.set_root("section_progress", {"fill_medienkompetenz": {"2": 5}}, true)
	manager.set("_pending_launch", {
		"scheme_id": "medien",
		"subject_id": "fill_medienkompetenz",
		"grade": 2,
		"mode": "exam",
		"section_id": "",
		"section_index": -1
	})
	runner = load("res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 3:
		await process_frame
	tasks = runner.get("_tasks")
	runner.set("_correct", tasks.size())
	runner.call("_finish_session")
	await process_frame
	if not manager.has_certificate("medien", 2):
		_errors.append("Der Prüfungs-Runner stellt das Zertifikat nicht aus.")
	runner.queue_free()
	await process_frame

	# Code-Modul: Abschnitt laden und Abschluss verbuchen.
	manager.set("_pending_launch", {
		"scheme_id": "code",
		"subject_id": "fill_code",
		"grade": 2,
		"mode": "module",
		"section_id": "code_k2_s02",
		"section_index": 1
	})
	runner = load("res://src/subjects/fill_code/CodeRunner.tscn").instantiate()
	root.add_child(runner)
	for i in 3:
		await process_frame
	tasks = runner.get("_tasks")
	runner.set("_correct", tasks.size())
	# Abschnitte mit Level-Karte zählen die gespeicherten, gelösten Level.
	for task in tasks:
		save.record_code_level(str((task as Dictionary).get("id", "")), true, 3, false)
	runner.call("_finish_section")
	await process_frame
	stickers = save.get_root("stickers", {})
	if not stickers.has("code_k2_s02"):
		_errors.append("Code-Modul-Abschluss erzeugt keinen Sticker.")
	runner.queue_free()
	await process_frame
	save.reset_progress()


func _check_station_layout(node: Button, state: String) -> void:
	var icon := node.get("_icon") as TextureRect
	var disc := node.get("_icon_back") as Panel
	var glow := node.get("_glow") as TextureRect
	if icon != null:
		var center := icon.position + icon.size * 0.5
		if not center.is_equal_approx(Vector2(52, 52)):
			_errors.append("FuehrerscheinView: Icon sitzt nicht mittig im Knoten (%s)." % str(center))
	if disc != null:
		var disc_center := disc.position + disc.size * 0.5
		if not disc_center.is_equal_approx(Vector2(52, 52)):
			_errors.append("FuehrerscheinView: Icon-Scheibe sitzt nicht mittig im Knoten (%s)." % str(disc_center))
	if glow != null:
		if state == "current" and not glow.visible:
			_errors.append("FuehrerscheinView: Der aktive Knoten hat keinen Glow.")
		elif state != "current" and glow.visible:
			_errors.append("FuehrerscheinView: Nur der aktive Knoten darf einen Glow haben.")


func _load_lesson(scheme_id: String, grade: int) -> Dictionary:
	var path := str(LESSON_FILE_BY_GRADE[scheme_id]) % grade
	if not FileAccess.file_exists(path):
		_errors.append("Unterrichtsdatei fehlt: " + path)
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Unterrichtsdatei nicht lesbar: " + path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		return parsed as Dictionary
	_errors.append("Unterrichtsdatei ist kein JSON-Objekt: " + path)
	return {}
