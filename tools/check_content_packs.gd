extends SceneTree

# Testet Content-Pakete: Validierung, Installation, Loader-Einbindung,
# Ersetzen und Entfernen. Nutzt ein isoliertes Verzeichnis.
#
# Aufruf:
#   FILL_PACK_DIR=/tmp/fill-packs FILL_SAVE_DIR=/tmp/fill-save \
#     godot --headless --path . --script res://tools/check_content_packs.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var cp: Variant = root.get_node_or_null("/root/ContentPacks")
	if cp == null:
		printerr("check_content_packs: ContentPacks-Autoload fehlt.")
		quit(1)
		return

	var loader: Variant = load("res://src/subjects/fill_deutsch/LessonLoader.gd")
	if loader == null:
		printerr("check_content_packs: LessonLoader nicht ladbar.")
		quit(1)
		return
	var base_count: int = loader.get_section_count("fill_deutsch", 2)
	var pack := _make_pack("1.0", "Testpaket")
	if not bool(cp.validate_payload(pack).get("ok", false)):
		errors.append("Gültiges Paket wurde abgelehnt: %s" % str(cp.validate_payload(pack).get("message", "")))

	var result: Dictionary = cp.install_from_text(JSON.stringify(pack))
	if not bool(result.get("ok", false)):
		errors.append("Installation fehlgeschlagen: %s" % str(result.get("message", "")))
	if cp.get_sections("fill_deutsch", 2).size() != 1:
		errors.append("Paketabschnitt wird nicht geliefert.")
	if loader.get_section_count("fill_deutsch", 2) != base_count + 1:
		errors.append("LessonLoader zählt den Paketabschnitt nicht.")
	var tasks: Array = loader.load_tasks("fill_deutsch", 2, base_count)
	if tasks.size() != 2:
		errors.append("Paketaufgaben werden nicht geladen (%d statt 2)." % tasks.size())

	# Ersetzen statt doppeln
	var updated := _make_pack("1.1", "Testpaket neu")
	cp.install_from_text(JSON.stringify(updated))
	var installed: Array = cp.get_installed_packs()
	if installed.size() != 1:
		errors.append("Ersetzen erzeugt ein doppeltes Paket.")
	elif str(installed[0].get("version", "")) != "1.1":
		errors.append("Paketversion wurde nicht aktualisiert.")

	# Ungültige Pakete
	var bad_subject := pack.duplicate(true)
	bad_subject["pack_id"] = "bad_pack"
	bad_subject["sections"][0]["subject"] = "fill_unknown"
	if bool(cp.validate_payload(bad_subject).get("ok", false)):
		errors.append("Unbekanntes Fach wurde akzeptiert.")
	var future := pack.duplicate(true)
	future["pack_id"] = "future_pack"
	future["min_app_version"] = "99.0.0"
	if bool(cp.validate_payload(future).get("ok", false)):
		errors.append("Zu neue Mindestversion wurde akzeptiert.")
	var no_tasks := pack.duplicate(true)
	no_tasks["pack_id"] = "empty_pack"
	no_tasks["sections"][0]["section"]["tasks"] = []
	if bool(cp.validate_payload(no_tasks).get("ok", false)):
		errors.append("Leerer Abschnitt wurde akzeptiert.")
	for bad_id in ["..", "../evil", "a/b", "a\\b"]:
		var traversal := pack.duplicate(true)
		traversal["pack_id"] = bad_id
		if bool(cp.validate_payload(traversal).get("ok", false)):
			errors.append("Unsichere Paket-ID akzeptiert: %s" % bad_id)

	# Entfernen
	if not cp.remove_pack("test_pack"):
		errors.append("Entfernen ist fehlgeschlagen.")
	if cp.get_sections("fill_deutsch", 2).size() != 0:
		errors.append("Entferntes Paket wird weiter geliefert.")
	if loader.get_section_count("fill_deutsch", 2) != base_count:
		errors.append("LessonLoader zählt nach dem Entfernen falsch.")

	# Override: gleiche Abschnitts-ID ersetzt den Basisabschnitt, ohne zu wachsen.
	var override := _make_override_pack()
	var override_result: Dictionary = cp.install_from_text(JSON.stringify(override))
	if not bool(override_result.get("ok", false)):
		errors.append("Override-Paket wurde abgelehnt: %s" % str(override_result.get("message", "")))
	if loader.get_section_count("fill_deutsch", 2) != base_count:
		errors.append("Override verändert die Abschnittsanzahl.")
	var data: Dictionary = loader.load_subject("fill_deutsch", 2)
	var sections: Array = data.get("sections", [])
	var target_index := -1
	for index in sections.size():
		if str((sections[index] as Dictionary).get("id", "")) == "de_k2_s03":
			target_index = index
			break
	if target_index < 0:
		errors.append("Basisabschnitt de_k2_s03 nicht gefunden.")
	else:
		var override_tasks: Array = loader.load_tasks("fill_deutsch", 2, target_index)
		if override_tasks.size() != 1 or str(override_tasks[0].get("id", "")) != "override_t01":
			errors.append("Override-Aufgaben ersetzen den Basisabschnitt nicht.")
	cp.remove_pack("override_pack")

	# Export aus dem Aufgaben-Generator (build_pack_from_section + save_pack_to)
	var generated_section := {
		"id": "",
		"title": "Exportierter Abschnitt",
		"type": "choice",
		"tasks": [{
			"id": "gen_export_t01",
			"type": "choice",
			"prompt": "Exportiert?",
			"choices": ["Ja", "Nein"],
			"answer": "Ja"
		}]
	}
	var exported: Dictionary = cp.build_pack_from_section(
		"fill_medienkompetenz", 2, generated_section,
		"Ein sehr langer Titel für einen exportierten Medien-Abschnitt", "Test")
	if exported.is_empty():
		errors.append("Exportpaket konnte nicht gebaut werden.")
	else:
		var pack_id := str(exported.get("pack_id", ""))
		if pack_id.length() > 64:
			errors.append("Exportierte pack_id ist zu lang (%d)." % pack_id.length())
		var export_path := str(cp.get_storage_root()).path_join("export-test.fillpack.json")
		var saved: Dictionary = cp.save_pack_to(exported, export_path)
		if not bool(saved.get("ok", false)):
			errors.append("Export speichern fehlgeschlagen: %s" % str(saved.get("message", "")))
		elif not FileAccess.file_exists(export_path) or not FileAccess.file_exists(export_path + ".sha256"):
			errors.append("Exportdatei oder Prüfsumme fehlt.")
		else:
			var install_export: Dictionary = cp.install_from_path(export_path)
			if not bool(install_export.get("ok", false)):
				errors.append("Exportiertes Paket lässt sich nicht installieren: %s" % str(install_export.get("message", "")))
			elif cp.get_sections("fill_medienkompetenz", 2).size() != 1:
				errors.append("Exportierter Abschnitt erscheint nicht.")
			cp.remove_pack(pack_id)

	# Neuer Aufgabentyp puzzle: direktes Paket und Generator-Export.
	var puzzle_payload := _make_puzzle_pack()
	var puzzle_validation: Dictionary = cp.validate_payload(puzzle_payload)
	if not bool(puzzle_validation.get("ok", false)):
		errors.append("Puzzle-Paket wurde abgelehnt: %s" % str(puzzle_validation.get("message", "")))
	else:
		var puzzle_install: Dictionary = cp.install_from_text(JSON.stringify(puzzle_payload))
		if not bool(puzzle_install.get("ok", false)):
			errors.append("Puzzle-Paket ließ sich nicht installieren: %s" % str(puzzle_install.get("message", "")))
		elif cp.get_sections("fill_math", 1).size() != 1:
			errors.append("Puzzle-Paketabschnitt wird nicht geliefert.")
		cp.remove_pack("puzzle_pack")
	var puzzle_section := {
		"id": "",
		"title": "Puzzle-Export",
		"type": "mixed",
		"tasks": [{
			"id": "puzzle_export_t01",
			"type": "puzzle",
			"puzzle_kind": "number_house",
			"prompt": "Zahlenhaus: Oben 10, links 4. Welche Zahl fehlt rechts?",
			"answer": "6",
			"roof": 10,
			"left": 4,
			"right": 6,
			"missing": "right"
		}]
	}
	var puzzle_export: Dictionary = cp.build_pack_from_section(
		"fill_math", 1, puzzle_section, "Puzzle-Export", "Test")
	if puzzle_export.is_empty():
		errors.append("Puzzle-Exportpaket konnte nicht gebaut werden.")
	else:
		var puzzle_export_check: Dictionary = cp.validate_payload(puzzle_export)
		if not bool(puzzle_export_check.get("ok", false)):
			errors.append("Puzzle-Export wurde abgelehnt: %s" % str(puzzle_export_check.get("message", "")))
		else:
			var puzzle_export_install: Dictionary = cp.install_from_text(JSON.stringify(puzzle_export))
			if not bool(puzzle_export_install.get("ok", false)):
				errors.append("Puzzle-Export ließ sich nicht installieren: %s" % str(puzzle_export_install.get("message", "")))
			cp.remove_pack(str(puzzle_export.get("pack_id", "")))

	# Paket-Editor im Elternbereich: Aufgabe bearbeiten und neue hinzufügen.
	var editor_pack := _make_pack("1.2", "Editor-Test")
	var install_editor: Dictionary = cp.install_from_text(JSON.stringify(editor_pack))
	if not bool(install_editor.get("ok", false)):
		errors.append("Editor-Testpaket ließ sich nicht installieren.")
	else:
		var editor_scene := load("res://src/parent_zone/PackEditorView.tscn") as PackedScene
		if editor_scene == null:
			errors.append("PackEditorView.tscn lädt nicht.")
		else:
			var editor := editor_scene.instantiate()
			root.add_child(editor)
			await process_frame
			editor.call("setup", cp.get_pack("test_pack"))
			await process_frame
			editor.call("_load_task", 0)
			var prompt_edit: TextEdit = editor.get("_prompt_edit")
			prompt_edit.text = "Bearbeitete Frage?"
			var rows: Array = editor.get("_choice_rows")
			if rows.size() >= 2:
				(rows[0].get("label") as LineEdit).text = "Neu A"
				(rows[1].get("label") as LineEdit).text = "Neu B"
			editor.call("_apply_task")
			editor.call("_new_task")
			var prompt_new: TextEdit = editor.get("_prompt_edit")
			prompt_new.text = "Zusatzfrage?"
			var rows_new: Array = editor.get("_choice_rows")
			if rows_new.size() >= 2:
				(rows_new[0].get("label") as LineEdit).text = "Ja"
				(rows_new[1].get("label") as LineEdit).text = "Nein"
			editor.call("_apply_task")
			editor.call("_save_pack")
			await process_frame
			var edited: Dictionary = cp.get_pack("test_pack")
			var edit_sections: Array = edited.get("sections", [])
			var edited_tasks: Array = []
			if not edit_sections.is_empty():
				edited_tasks = ((edit_sections[0] as Dictionary).get("section", {}) as Dictionary).get("tasks", [])
			if edited_tasks.size() != 3:
				errors.append("Editor speichert nicht alle Aufgaben (%d)." % edited_tasks.size())
			elif str((edited_tasks[0] as Dictionary).get("prompt", "")) != "Bearbeitete Frage?":
				errors.append("Editor speichert die bearbeitete Frage nicht.")
			elif str((edited_tasks[2] as Dictionary).get("prompt", "")) != "Zusatzfrage?":
				errors.append("Editor speichert die neue Frage nicht.")
			editor.queue_free()
			await process_frame
			cp.remove_pack("test_pack")
			await create_timer(0.4).timeout

	# visual_choice und size_tap müssen als Pakettypen akzeptiert werden.
	var visual_section := {
		"id": "",
		"title": "Bilder vergleichen",
		"type": "mixed",
		"tasks": [{
			"id": "visual_choice_t01",
			"type": "visual_choice",
			"prompt": "Welche Seite zeigt mehr?",
			"icon": "res://assets/ui/icon_lemon.png",
			"left": 3,
			"right": 2,
			"operator": "?",
			"choices": ["links", "rechts"],
			"answer": "links"
		}]
	}
	var visual_pack: Dictionary = cp.build_pack_from_section("fill_math", 1, visual_section, "Visual-Test", "Test")
	if visual_pack.is_empty():
		errors.append("visual_choice-Paket konnte nicht gebaut werden.")
	else:
		var visual_validation: Dictionary = cp.validate_payload(visual_pack)
		if not bool(visual_validation.get("ok", false)):
			errors.append("visual_choice-Paket wurde abgelehnt: %s" % str(visual_validation.get("message", "")))
	var size_section := {
		"id": "",
		"title": "Größen",
		"type": "mixed",
		"tasks": [{
			"id": "size_tap_t01",
			"type": "size_tap",
			"prompt": "Tippe die größte Form an.",
			"shape": "dot",
			"target": "largest",
			"color": "teal",
			"answer": "form_6",
			"items": [
				{"id": "form_1", "x": 110, "y": 92, "size": 18},
				{"id": "form_2", "x": 310, "y": 86, "size": 22},
				{"id": "form_3", "x": 510, "y": 98, "size": 26},
				{"id": "form_4", "x": 124, "y": 262, "size": 28},
				{"id": "form_5", "x": 320, "y": 256, "size": 32},
				{"id": "form_6", "x": 508, "y": 250, "size": 40}
			]
		}]
	}
	var size_pack: Dictionary = cp.build_pack_from_section("fill_sachunterricht", 0, size_section, "Größen-Test", "Test")
	if size_pack.is_empty():
		errors.append("size_tap-Paket konnte nicht gebaut werden.")
	else:
		var size_validation: Dictionary = cp.validate_payload(size_pack)
		if not bool(size_validation.get("ok", false)):
			errors.append("size_tap-Paket wurde abgelehnt: %s" % str(size_validation.get("message", "")))

	if errors.is_empty():
		print("check_content_packs: OK (Basisabschnitte %d)" % base_count)
		quit(0)
	else:
		for error in errors:
			printerr("check_content_packs: " + error)
		quit(1)


func _make_override_pack() -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "override_pack",
		"title": "Override-Test",
		"version": "1.0",
		"author": "Test",
		"language": "de",
		"min_app_version": "1.0.0",
		"sections": [
			{
				"subject": "fill_deutsch",
				"grade": 2,
				"section": {
					"id": "de_k2_s03",
					"title": "Ersetzter Abschnitt",
					"type": "choice",
					"tasks": [
						{
							"id": "override_t01",
							"type": "choice",
							"prompt": "Ersetzte Aufgabe?",
							"choices": ["Ja", "Nein"],
							"answer": "Ja"
						}
					]
				}
			}
		]
	}


func _make_pack(version: String, title: String) -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "test_pack",
		"title": title,
		"version": version,
		"author": "Test",
		"language": "de",
		"created_at": "2026-11-24T12:00:00",
		"min_app_version": "1.0.0",
		"sections": [
			{
				"subject": "fill_deutsch",
				"grade": 2,
				"section": {
					"id": "pack_de_k2_01",
					"title": "Testabschnitt",
					"type": "choice",
					"tasks": [
						{
							"id": "pack_de_k2_01_t01",
							"type": "choice",
							"prompt": "Welches Wort ist richtig?",
							"choices": ["Haus", "Hauss"],
							"answer": "Haus"
						},
						{
							"id": "pack_de_k2_01_t02",
							"type": "choice",
							"prompt": "Welches Wort ist richtig?",
							"choices": ["Baum", "Baumm"],
							"answer": "Baum"
						}
					]
				}
			}
		]
	}


func _make_puzzle_pack() -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "puzzle_pack",
		"title": "Puzzle-Test",
		"version": "1.0",
		"author": "Test",
		"language": "de",
		"min_app_version": "1.0.0",
		"sections": [{
			"subject": "fill_math",
			"grade": 1,
			"section": {
				"id": "puzzle_pack_s01",
				"title": "Zahlenhäuser",
				"type": "puzzle",
				"tasks": [{
					"id": "puzzle_pack_t01",
					"type": "puzzle",
					"puzzle_kind": "number_house",
					"prompt": "Zahlenhaus: Oben 10, links 4. Welche Zahl fehlt rechts?",
					"answer": "6",
					"roof": 10,
					"left": 4,
					"right": 6,
					"missing": "right"
				}]
			}
		}]
	}
