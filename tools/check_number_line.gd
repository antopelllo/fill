extends SceneTree

# Prüft den Aufgabentyp „Zahlenstrahl“:
# - Der aktuelle Wert wird sichtbar angezeigt und beim Ziehen aktualisiert.
# - Die Bestätigung ist sofort möglich (Startwert = Minimum).
# - Die Aufgabe passt ohne Scrollen in die Aufgabenkarte.
# - Die Mathe-Lehrpfade enthalten echte Zahlenstrahl-Abschnitte.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-number-line godot --headless --path . \
#     --script res://tools/check_number_line.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	root.size = Vector2i(1280, 720)

	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		_fail(["LessonShell.tscn lädt nicht."])
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame

	var submitted: Array[String] = []
	shell.connect("answer_submitted", func(answer: String) -> void: submitted.append(answer))
	var task := {
		"type": "number_line",
		"prompt": "Wo liegt 7?",
		"spoken": "Wo liegt 7?",
		"answer": "7",
		"min": 0,
		"max": 20,
		"target": 7,
		"tolerance": 0
	}
	shell.call("set_task", task, 0, 10)
	for _frame in 8:
		await process_frame
	await create_timer(0.2).timeout

	var value_label := shell.get("_number_line_value_label") as Label
	var sliders: Array = shell.get("_extra_sliders")
	var line := sliders[0] as HSlider if not sliders.is_empty() else null
	var confirm := shell.get("_confirm_button") as Button
	if value_label == null:
		errors.append("Anzeige für den aktuellen Zahlenstrahl-Wert fehlt.")
	elif value_label.text != "0":
		errors.append("Startwert wird nicht angezeigt: „%s“" % value_label.text)
	if line == null:
		errors.append("Zahlenstrahl-Slider fehlt.")
	elif absf(line.min_value - 0.0) > 0.01 or absf(line.max_value - 20.0) > 0.01 or absf(line.step - 1.0) > 0.01:
		errors.append("Zahlenstrahl-Grenzen stimmen nicht (%.1f–%.1f, Schritt %.1f)." % [line.min_value, line.max_value, line.step])
	if confirm == null:
		errors.append("Prüfen-Button fehlt.")
	elif confirm.disabled:
		errors.append("Prüfen ist trotz Startwert deaktiviert.")
	if str(shell.get("_selected_value")) != "0":
		errors.append("Startwert ist nicht vorbelegt: „%s“" % str(shell.get("_selected_value")))
	var scale_texts := _label_texts(shell.get("input_host"))
	for expected_tick in ["0", "5", "10", "15", "20"]:
		if not scale_texts.has(expected_tick):
			errors.append("Skala am Zahlenstrahl fehlt: %s" % expected_tick)

	if line != null:
		line.value = 7.0
		await process_frame
		if value_label != null and value_label.text != "7":
			errors.append("Anzeige folgt dem Slider nicht: „%s“" % value_label.text)
		if str(shell.get("_selected_value")) != "7":
			errors.append("Auswahl folgt dem Slider nicht: „%s“" % str(shell.get("_selected_value")))
		shell.call("_on_confirm_pressed")
		await process_frame
		if submitted.is_empty() or submitted[0] != "7":
			errors.append("Antwort „7“ wird nicht abgegeben (%s)." % str(submitted))

	var input_scroll := shell.get("input_scroll") as ScrollContainer
	var input_host := shell.get("input_host") as VBoxContainer
	if input_scroll != null and input_host != null:
		var content_height := input_host.get_combined_minimum_size().y
		if input_scroll.get_v_scroll_bar().visible or content_height > input_scroll.size.y + 1.0:
			errors.append("Zahlenstrahl-Aufgabe passt nicht ohne Scrollen (%.1f > %.1f)." % [content_height, input_scroll.size.y])

	var generator: Script = load("res://src/subjects/fill_math/MathGenerator.gd") as Script
	if generator == null:
		errors.append("MathGenerator.gd lädt nicht.")
	else:
		for grade in [1, 4]:
			var sections: Array = generator.call("get_sections", grade)
			var section_index := -1
			for index in sections.size():
				var section_id := str((sections[index] as Dictionary).get("id", ""))
				if (grade == 1 and section_id == "k1_s12") or (grade == 4 and section_id == "k4_s12"):
					section_index = index
					break
			if section_index < 0:
				errors.append("K%d: Zahlenstrahl-Abschnitt fehlt im Lehrpfad." % grade)
				continue
			var tasks: Array = generator.call("generate_section", grade, 10, section_index)
			if tasks.size() != 10:
				errors.append("K%d: Zahlenstrahl-Abschnitt liefert %d statt 10 Aufgaben." % [grade, tasks.size()])
			for generated in tasks:
				if str((generated as Dictionary).get("type", "")) != "number_line":
					errors.append("K%d: Abschnitt enthält fremden Typ %s." % [grade, str((generated as Dictionary).get("type", ""))])
					break
				var target := int((generated as Dictionary).get("target", -1))
				if int((generated as Dictionary).get("answer", -1)) != target:
					errors.append("K%d: Zahlenstrahl-Antwort weicht vom Ziel ab." % grade)
					break

	shell.queue_free()
	if errors.is_empty():
		print("check_number_line: OK (Wertanzeige, Auswahl, Layout, K1/K4-Abschnitte)")
		quit(0)
		return
	_fail(errors)


func _label_texts(node: Node) -> Array[String]:
	var texts: Array[String] = []
	if node is Label:
		texts.append((node as Label).text)
	for child in node.get_children():
		texts.append_array(_label_texts(child))
	return texts


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_number_line: " + message)
	quit(1)
