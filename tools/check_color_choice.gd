extends SceneTree

# Prüft den Aufgabentyp „Farben wählen“ (color_choice):
# - LessonShell zeigt Farbfelder und antwortet direkt beim Antippen,
# - Namen sind standardmäßig verdeckt, tooltip/accessibility nennen sie,
# - optionale Namen und String-Fallbackfarben funktionieren,
# - Eltern-Generator: Farbauswahl-Editor, Palette, richtige Farbe markieren,
# - Validierung (doppelte Farben, ungültiger Hex-Wert, fehlende Lösung),
# - ContentPacks akzeptieren den neuen Typ.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-color-choice godot --headless --path . \
#     --script res://tools/check_color_choice.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	root.size = Vector2i(1280, 720)
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.call("set_tts_enabled", false)
		sm.call("set_tts_autoplay", false)

	await _check_shell(errors)
	await _check_generator(errors)
	_check_content_packs(errors)

	if errors.is_empty():
		print("check_color_choice: OK (Farbfelder, Direktantwort, Generator, Validierung, ContentPacks)")
		quit(0)
		return
	for message in errors:
		printerr("check_color_choice: " + message)
	quit(1)


func _check_shell(errors: Array[String]) -> void:
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		errors.append("LessonShell.tscn lädt nicht.")
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	var submitted: Array[String] = []
	shell.connect("answer_submitted", func(answer: String) -> void: submitted.append(answer))

	var task := {
		"type": "color_choice",
		"prompt": "Drücke auf Rot.",
		"answer": "rot",
		"choices": [
			{"value": "rot", "label": "Rot", "color": "#E53935", "hide_label": true},
			{"value": "gelb", "label": "Gelb", "color": "#FDD835", "hide_label": true},
			{"value": "blau", "label": "Blau", "color": "#1E88E5", "hide_label": true}
		]
	}
	shell.call("setup", {"id": "fill_deutsch", "display_name": "Deutsch"})
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame
	var buttons: Array = shell.get("_action_buttons")
	if buttons.size() != 3:
		errors.append("LessonShell baut %d statt 3 Farbfelder." % buttons.size())
	var target: Button = null
	for entry in buttons:
		var button := entry as Button
		if str(button.get_meta("value", "")) == "rot":
			target = button
			if button.text != "":
				errors.append("Farbname ist trotz hide_label=true sichtbar.")
			if button.tooltip_text != "Rot" or button.accessibility_name != "Rot":
				errors.append("Rotes Farbfeld hat keinen zugänglichen Namen.")
	if shell.get("_confirm_button") != null:
		errors.append("Farben wählen hat unerwartet einen Prüfen-Button.")
	if target == null:
		errors.append("Rotes Farbfeld fehlt.")
	else:
		target.pressed.emit()
		await process_frame
		if submitted.is_empty() or submitted.back() != "rot":
			errors.append("Farbfeld Rot sendet nicht „rot“: %s" % str(submitted))

	# Sichtbare Namen + String-Fallbackfarbe
	var labelled := {
		"type": "color_choice",
		"prompt": "Wähle Blau.",
		"answer": "blau",
		"choices": [
			{"value": "rot", "label": "Rot", "color": "#E53935", "hide_label": false},
			"blau"
		]
	}
	submitted.clear()
	shell.call("set_task", labelled, 0, 10)
	await process_frame
	await process_frame
	var labelled_buttons: Array = shell.get("_action_buttons")
	if labelled_buttons.size() != 2:
		errors.append("Farbfelder mit Namen: %d statt 2." % labelled_buttons.size())
	else:
		if (labelled_buttons[0] as Button).text != "Rot" or (labelled_buttons[1] as Button).text != "blau":
			errors.append("Sichtbare Farbnamen fehlen: %s / %s" % [
				(labelled_buttons[0] as Button).text, (labelled_buttons[1] as Button).text
			])
		(labelled_buttons[1] as Button).pressed.emit()
		await process_frame
		if submitted.is_empty() or submitted.back() != "blau":
			errors.append("String-Fallback „blau“ sendet nicht die Antwort.")

	shell.queue_free()
	await process_frame


func _check_generator(errors: Array[String]) -> void:
	var packed := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if packed == null:
		errors.append("TaskGenerator.tscn lädt nicht.")
		return
	var generator := packed.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var type_ids: Array = generator.get("_type_ids")
	var index := type_ids.find("color_choice")
	if index < 0:
		errors.append("color_choice fehlt in der Typ-Auswahl.")
		generator.queue_free()
		return
	var option := generator.get("_task_type_option") as OptionButton
	option.select(index)
	generator.call("_on_task_type_selected", index)
	await process_frame
	await process_frame

	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit == null or prompt_edit.text != "Drücke auf die richtige Farbe.":
		errors.append("Standardfrage beim Typwechsel ist nicht „Drücke auf die richtige Farbe.“")
	var rows: Array = generator.get("_color_choice_rows")
	if rows.size() != 3:
		errors.append("Farb-Editor hat %d statt 3 Standardfarben." % rows.size())
	else:
		var labels: Array[String] = []
		for row in rows:
			var label_edit := (row as Dictionary).get("label") as LineEdit
			labels.append(label_edit.text if label_edit != null else "")
			var show_check := (row as Dictionary).get("show_name") as CheckBox
			if show_check == null or show_check.button_pressed:
				errors.append("Standard-Farbname sollte verdeckt sein.")
		if labels != ["Rot", "Gelb", "Blau"]:
			errors.append("Standardfarben sind %s statt [Rot, Gelb, Blau]." % str(labels))
		# Erste Farbe als richtig markieren
		var first_correct := rows[0].get("correct") as CheckBox
		if first_correct == null:
			errors.append("Richtig-Checkbox fehlt.")
		else:
			first_correct.set_pressed_no_signal(true)
			generator.call("_on_color_choice_correct_toggled", true, 0)
			await process_frame
		var answer_edit := generator.get("_task_answer_edit") as LineEdit
		if answer_edit == null or answer_edit.text != "rot":
			errors.append("Richtige Farbe setzt die Lösung nicht auf „rot“: „%s“" % (answer_edit.text if answer_edit != null else "?"))
		if prompt_edit == null or prompt_edit.text != "Drücke auf Rot.":
			errors.append("Standardfrage wird beim Markieren nicht auf „Drücke auf Rot.“ gesetzt: „%s“" % (prompt_edit.text if prompt_edit != null else "?"))
		var task: Dictionary = generator.call("_collect_current_task")
		if task.is_empty():
			errors.append("Farb-Aufgabe ist nicht lesbar: " + str(generator.get("_form_error")))
		else:
			var choices: Variant = task.get("choices", [])
			if not (choices is Array) or (choices as Array).size() != 3:
				errors.append("Gespeicherte Farbauswahl hat nicht 3 Einträge.")
			else:
				var first := (choices as Array)[0] as Dictionary
				if str(first.get("color", "")) != "#E53935" or str(first.get("value", "")) != "rot" or not bool(first.get("hide_label", false)):
					errors.append("Erste Farbe ist falsch serialisiert: %s" % str(first))
			var validation := str(generator.call("_validate_task", task))
			if not validation.is_empty():
				errors.append("Gültige Farb-Aufgabe wird abgelehnt: " + validation)
			var bad_hex := task.duplicate(true)
			(bad_hex["choices"] as Array)[1]["color"] = "rot"
			if str(generator.call("_validate_task", bad_hex)).is_empty():
				errors.append("Ungültiger Hex-Wert wird akzeptiert.")
			var duplicate := task.duplicate(true)
			(duplicate["choices"] as Array)[1]["color"] = "#E53935"
			if str(generator.call("_validate_task", duplicate)).is_empty():
				errors.append("Doppelte Farbe wird akzeptiert.")
			var no_correct := task.duplicate(true)
			no_correct["answer"] = "lila"
			if str(generator.call("_validate_task", no_correct)).is_empty():
				errors.append("Fehlende richtige Farbe wird akzeptiert.")
			var only_one := task.duplicate(true)
			only_one["choices"] = [(task["choices"] as Array)[0]]
			if str(generator.call("_validate_task", only_one)).is_empty():
				errors.append("Ein einzelnes Farbfeld wird akzeptiert.")
			var preview := generator.get("_preview_host") as Node
			generator.call("_refresh_preview")
			await process_frame
			if preview == null or preview.get_child_count() == 0:
				errors.append("Farb-Vorschau bleibt leer.")
	generator.queue_free()
	await process_frame


func _check_content_packs(errors: Array[String]) -> void:
	var cp: Variant = root.get_node_or_null("/root/ContentPacks")
	if cp == null:
		errors.append("ContentPacks-Autoload fehlt.")
		return
	var section := {
		"id": "",
		"title": "Farben",
		"type": "mixed",
		"tasks": [{
			"id": "color_choice_t01",
			"type": "color_choice",
			"prompt": "Drücke auf Rot.",
			"answer": "rot",
			"choices": [
				{"value": "rot", "label": "Rot", "color": "#E53935", "hide_label": true},
				{"value": "blau", "label": "Blau", "color": "#1E88E5", "hide_label": true}
			]
		}]
	}
	var pack: Dictionary = cp.call("build_pack_from_section", "fill_deutsch", 0, section, "Farb-Test", "Test")
	if pack.is_empty():
		errors.append("ContentPack mit color_choice konnte nicht gebaut werden.")
	else:
		var validation: Dictionary = cp.call("validate_payload", pack)
		if not bool(validation.get("ok", false)):
			errors.append("color_choice-ContentPack wird abgelehnt: " + str(validation.get("message", "")))
