extends SceneTree

# Prüft „Bilder + Auswahl“ (visual_choice):
# - Zahlenauswahl im Generator (4, 5, 6) ohne Bild-Antworten,
# - automatische Lösung 3 + 2 = 5,
# - Validierung lehnt Bild-Antworten und Nicht-Zahlen ab (außer bei ?),
# - LessonShell zeigt Zahlen als Text-Buttons und akzeptiert die Lösung,
# - alte Bild-Antworten werden als Text (ohne Bildkacheln) dargestellt,
# - die eingebaute Vergleichsaufgabe (links/rechts/gleich viele) geht weiter.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-visual-choice godot --headless --path . \
#     --script res://tools/check_visual_choice.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	root.size = Vector2i(1280, 720)
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.call("set_tts_enabled", false)
		sm.call("set_tts_autoplay", false)

	await _check_generator(errors)
	await _check_math_generator(errors)
	await _check_shell(errors)

	if errors.is_empty():
		print("check_visual_choice: OK (Zahlenauswahl, Validierung, Legacy-Bilder, Vergleichsaufgabe)")
		quit(0)
		return
	for message in errors:
		printerr("check_visual_choice: " + message)
	quit(1)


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
	var index := type_ids.find("visual_choice")
	if index < 0:
		errors.append("visual_choice fehlt in der Typ-Auswahl.")
		generator.queue_free()
		return
	var option := generator.get("_task_type_option") as OptionButton
	option.select(index)
	generator.call("_on_task_type_selected", index)
	await process_frame
	await process_frame

	var type_fields := generator.get("_type_fields_host") as Control
	var rows: Array = generator.get("_choice_rows")
	if type_fields == null:
		errors.append("Typ-Felder fehlen.")
	if rows.size() != 3:
		errors.append("Standard-Zahlenauswahl hat %d statt 3 Zeilen." % rows.size())
	else:
		var labels: Array[String] = []
		for row in rows:
			if (row as Dictionary).get("image") != null:
				errors.append("Zahlenauswahl-Zeile hat ein Bildfeld.")
			var label_edit := (row as Dictionary).get("label") as LineEdit
			labels.append(label_edit.text if label_edit != null else "")
		if labels != ["4", "5", "6"]:
			errors.append("Standard-Zahlenauswahl ist %s statt [4, 5, 6]." % str(labels))

	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit != null and prompt_edit.text != "Wie viele sind es zusammen?":
		errors.append("Standardfrage ist nicht „Wie viele sind es zusammen?“: „%s“" % prompt_edit.text)
	generator.call("_on_auto_answer_pressed")
	await process_frame
	var answer_edit := generator.get("_task_answer_edit") as LineEdit
	if answer_edit == null or answer_edit.text != "5":
		errors.append("Automatische Lösung ist nicht 5: „%s“" % (answer_edit.text if answer_edit != null else "?"))
	var task: Dictionary = generator.call("_collect_current_task")
	if task.is_empty():
		errors.append("Generator-Aufgabe ist nicht lesbar: " + str(generator.get("_form_error")))
	else:
		if str(task.get("operator", "")) != "+" or int(task.get("left", 0)) != 3 or int(task.get("right", 0)) != 2:
			errors.append("Vorlage ist nicht 3 + 2 mit Operator +.")
		var validation := str(generator.call("_validate_task", task))
		if not validation.is_empty():
			errors.append("Gültige Zahlenauswahl wird abgelehnt: " + validation)
		var bad_image := task.duplicate(true)
		bad_image["choices"] = [{"value": "5", "label": "5", "image": "res://assets/ui/icon_lemon.png"}, {"value": "6", "label": "6"}]
		if str(generator.call("_validate_task", bad_image)).is_empty():
			errors.append("Bild-Antwort wird im Generator akzeptiert.")
		var bad_text := task.duplicate(true)
		bad_text["choices"] = ["fünf", "sechs"]
		bad_text["answer"] = "fünf"
		if str(generator.call("_validate_task", bad_text)).is_empty():
			errors.append("Nicht-Zahl-Antwort bei + wird im Generator akzeptiert.")
		var compare_task := task.duplicate(true)
		compare_task["operator"] = "?"
		compare_task["choices"] = ["links", "rechts", "gleich viele"]
		compare_task["answer"] = "links"
		if not str(generator.call("_validate_task", compare_task)).is_empty():
			errors.append("Vergleichsaufgabe (?) mit Text-Antworten wird abgelehnt.")

	generator.queue_free()
	await process_frame


func _check_math_generator(errors: Array[String]) -> void:
	var generator: Script = load("res://src/subjects/fill_math/MathGenerator.gd") as Script
	if generator == null:
		errors.append("MathGenerator.gd lädt nicht.")
		return
	var sections: Array = generator.call("get_sections", 0)
	var index := -1
	for i in sections.size():
		if str((sections[i] as Dictionary).get("id", "")) == "k0_s03":
			index = i
			break
	if index < 0:
		errors.append("Mathe-Abschnitt k0_s03 fehlt.")
		return
	var tasks: Array = generator.call("generate_section", 0, 1, index)
	if tasks.is_empty():
		errors.append("k0_s03 liefert keine Aufgabe.")
		return
	var task := tasks[0] as Dictionary
	if str(task.get("type", "")) != "visual_choice":
		errors.append("k0_s03 erzeugt nicht visual_choice.")
	if not (task.get("choices", []) as Array).has("links") or not (task.get("choices", []) as Array).has("gleich viele"):
		errors.append("Vergleichsaufgabe hat nicht die erwarteten Text-Antworten.")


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

	# 1) Neue Zahlenauswahl
	var numeric_task := {
		"type": "visual_choice",
		"prompt": "Wie viele sind es zusammen?",
		"answer": "5",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 3,
		"right": 2,
		"operator": "+",
		"choices": ["4", "5", "6"]
	}
	shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	shell.call("set_task", numeric_task, 0, 10)
	await process_frame
	await process_frame
	var choice_buttons: Array = shell.get("_choice_buttons")
	var texts: Array[String] = []
	for entry in choice_buttons:
		var button := entry as Button
		texts.append(button.text)
		for child in button.get_children():
			if child is TextureRect:
				errors.append("Zahlenauswahl zeigt eine Bildkachel.")
	if texts != ["4", "5", "6"]:
		errors.append("LessonShell zeigt Zahlenauswahl als %s statt [4, 5, 6]." % str(texts))
	var five: Button = null
	for entry in choice_buttons:
		if (entry as Button).text == "5":
			five = entry as Button
			break
	if five == null:
		errors.append("Zahl-Button 5 fehlt.")
	else:
		five.pressed.emit()
		await process_frame
		var confirm := shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	if submitted.is_empty() or submitted.back() != "5":
		errors.append("Zahlenauswahl sendet nicht 5: %s" % str(submitted))

	# 2) Alte Aufgabe mit Bild-Antworten -> nur Text
	submitted.clear()
	var legacy_task := numeric_task.duplicate(true)
	legacy_task["choices"] = [
		{"value": "5", "label": "5", "image": "res://assets/ui/icon_lemon.png"},
		{"value": "6", "label": "6", "image": "res://assets/ui/icon_lemon.png"}
	]
	shell.call("set_task", legacy_task, 0, 10)
	await process_frame
	await process_frame
	var legacy_texts: Array[String] = []
	var has_image := false
	for entry in shell.get("_choice_buttons"):
		var button := entry as Button
		legacy_texts.append(button.text)
		for child in button.get_children():
			if child is TextureRect:
				has_image = true
	if has_image:
		errors.append("Legacy-Bild-Antworten werden noch als Bildkacheln angezeigt.")
	if legacy_texts != ["5", "6"]:
		errors.append("Legacy-Bild-Antworten erscheinen nicht als Text [5, 6]: %s" % str(legacy_texts))
	for entry in shell.get("_choice_buttons"):
		if (entry as Button).text == "5":
			(entry as Button).pressed.emit()
			break
	await process_frame
	var legacy_confirm := shell.get("_confirm_button") as Button
	if legacy_confirm != null and not legacy_confirm.disabled:
		legacy_confirm.pressed.emit()
		await process_frame
	if submitted.is_empty() or submitted.back() != "5":
		errors.append("Legacy-Zahlenauswahl sendet nicht 5: %s" % str(submitted))

	# 3) Eingebaute Vergleichsaufgabe (Text-Antworten links/rechts)
	submitted.clear()
	var compare_task := {
		"type": "visual_choice",
		"prompt": "Sind links mehr, rechts mehr oder gleich viele Zitronen?",
		"answer": "links",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 4,
		"right": 2,
		"operator": "?",
		"choices": ["links", "rechts", "gleich viele"]
	}
	shell.call("set_task", compare_task, 0, 10)
	await process_frame
	await process_frame
	var compare_found := false
	for entry in shell.get("_choice_buttons"):
		if (entry as Button).text == "links":
			(entry as Button).pressed.emit()
			compare_found = true
			break
	if not compare_found:
		errors.append("Vergleichsantwort „links“ fehlt.")
	else:
		await process_frame
		var compare_confirm := shell.get("_confirm_button") as Button
		if compare_confirm != null and not compare_confirm.disabled:
			compare_confirm.pressed.emit()
			await process_frame
	if submitted.is_empty() or submitted.back() != "links":
		errors.append("Vergleichsaufgabe sendet nicht „links“: %s" % str(submitted))

	shell.queue_free()
	await process_frame
