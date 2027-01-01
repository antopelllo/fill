extends SceneTree

# Prüft den Aufgabentyp „Uhr stellen“ (clock_set) im 12- und 24-Stunden-Format:
# - der Stundenschieber erlaubt 0–23 und das Ziffernblatt zeigt den 24h-Innenring,
# - 14:30 und 00:15 lassen sich einstellen und werden im Format HH:MM übernommen,
# - der Eltern-Generator bietet die Stunden 0–23 an, zeigt die Vorschau mit
#   24h-Ziffernblatt und berechnet die Lösung korrekt,
# - ungültige Stunden/Minuten werden abgelehnt.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-clock-set godot --headless --path . \
#     --script res://tools/check_clock_set.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	await _check_lesson_shell(errors)
	await _check_parent_generator(errors)
	if errors.is_empty():
		print("check_clock_set: OK (0–23, 24h-Ziffernblatt, Vorschau, Validierung)")
		quit(0)
		return
	for message in errors:
		printerr("check_clock_set: " + message)
	quit(1)


func _check_lesson_shell(errors: Array[String]) -> void:
	root.size = Vector2i(1280, 720)
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		errors.append("LessonShell.tscn lädt nicht.")
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	var submitted: Array[String] = []
	shell.connect("answer_submitted", func(answer: String) -> void: submitted.append(answer))

	var task := {
		"type": "clock_set",
		"prompt": "Stelle 14:30 ein.",
		"spoken": "Stelle 14 Uhr 30 ein.",
		"answer": "14:30",
		"hour": 14,
		"minute": 30
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame

	var hour_slider := shell.get("_clock_hour_slider") as HSlider
	var minute_slider := shell.get("_clock_minute_slider") as HSlider
	var face := shell.get("_clock_face") as ClockFace
	var hour_label := shell.get("_clock_hour_label") as Label
	var confirm := shell.get("_confirm_button") as Button
	if hour_slider == null or minute_slider == null or face == null or hour_label == null or confirm == null:
		errors.append("Uhr-stellen-Bedienelemente fehlen.")
		shell.queue_free()
		return
	if int(hour_slider.min_value) != 0 or int(hour_slider.max_value) != 23:
		errors.append("Stundenschieber erlaubt %d–%d statt 0–23." % [int(hour_slider.min_value), int(hour_slider.max_value)])
	if not face.show_24h:
		errors.append("Ziffernblatt zeigt keinen 24-Stunden-Innenring.")
	hour_slider.value = 14.0
	minute_slider.value = 30.0
	await process_frame
	if face.hour != 14 or face.minute != 30:
		errors.append("Ziffernblatt übernimmt 14:30 nicht (%d:%02d)." % [face.hour, face.minute])
	if hour_label.text != "Stunde: 14":
		errors.append("Stundenanzeige ist „%s“ statt „Stunde: 14“." % hour_label.text)
	if str(shell.get("_selected_value")) != "14:30":
		errors.append("Auswahl ist „%s“ statt „14:30“." % str(shell.get("_selected_value")))
	confirm.pressed.emit()
	await process_frame
	if submitted.is_empty() or submitted.back() != "14:30":
		errors.append("24h-Antwort 14:30 wird nicht abgegeben (%s)." % str(submitted))

	var midnight := {
		"type": "clock_set",
		"prompt": "Stelle 00:15 ein.",
		"spoken": "Stelle 0 Uhr 15 ein.",
		"answer": "00:15",
		"hour": 0,
		"minute": 15
	}
	shell.call("set_task", midnight, 1, 10)
	await process_frame
	await process_frame
	hour_slider = shell.get("_clock_hour_slider") as HSlider
	minute_slider = shell.get("_clock_minute_slider") as HSlider
	face = shell.get("_clock_face") as ClockFace
	hour_label = shell.get("_clock_hour_label") as Label
	confirm = shell.get("_confirm_button") as Button
	hour_slider.value = 0.0
	minute_slider.value = 15.0
	await process_frame
	if hour_label.text != "Stunde: 00":
		errors.append("Stundenanzeige ist „%s“ statt „Stunde: 00“." % hour_label.text)
	if str(shell.get("_selected_value")) != "00:15":
		errors.append("Auswahl ist „%s“ statt „00:15“." % str(shell.get("_selected_value")))
	if face.hour != 0 or face.minute != 15:
		errors.append("Ziffernblatt übernimmt 00:15 nicht (%d:%02d)." % [face.hour, face.minute])
	confirm.pressed.emit()
	await process_frame
	if submitted.size() < 2 or submitted.back() != "00:15":
		errors.append("Mitternachts-Antwort 00:15 wird nicht abgegeben (%s)." % str(submitted))

	var input_scroll := shell.get("input_scroll") as ScrollContainer
	var input_host := shell.get("input_host") as VBoxContainer
	if input_scroll != null and input_host != null:
		var content_height := input_host.get_combined_minimum_size().y
		if input_scroll.get_v_scroll_bar().visible or content_height > input_scroll.size.y + 1.0:
			errors.append("Uhr-stellen-Aufgabe passt nicht ohne Scrollen (%.1f > %.1f)." % [content_height, input_scroll.size.y])

	shell.queue_free()
	await process_frame


func _check_parent_generator(errors: Array[String]) -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		errors.append("TaskGenerator.tscn lädt nicht.")
		return
	var generator := scene.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame
	var types: Array = generator.call("_available_types")
	if not types.has("clock_set"):
		errors.append("Eltern-Generator bietet clock_set nicht an.")
		generator.queue_free()
		return
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var type_ids: Array = generator.get("_type_ids")
	var clock_index := type_ids.find("clock_set")
	var type_option := generator.get("_task_type_option") as OptionButton
	if clock_index < 0 or type_option == null:
		errors.append("Eltern-Generator: Uhr-stellen-Typ fehlt in der Typenliste.")
		generator.queue_free()
		return
	type_option.select(clock_index)
	generator.call("_on_task_type_selected", clock_index)
	await process_frame

	var controls: Dictionary = generator.get("_field_controls")
	var hour_spin := controls.get("hour") as SpinBox
	var minute_spin := controls.get("minute") as SpinBox
	if hour_spin == null or minute_spin == null:
		errors.append("Eltern-Generator: Stunde/Minute-Felder fehlen.")
		generator.queue_free()
		return
	if int(hour_spin.min_value) != 0 or int(hour_spin.max_value) != 23:
		errors.append("Eltern-Generator: Stunde erlaubt %d–%d statt 0–23." % [int(hour_spin.min_value), int(hour_spin.max_value)])
	if int(minute_spin.min_value) != 0 or int(minute_spin.max_value) != 55:
		errors.append("Eltern-Generator: Minute erlaubt %d–%d statt 0–55." % [int(minute_spin.min_value), int(minute_spin.max_value)])

	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit != null:
		prompt_edit.text = "Stelle 14:30 ein."
	hour_spin.value = 14.0
	minute_spin.value = 30.0
	generator.call("_on_auto_answer_pressed")
	await process_frame
	generator.call("_refresh_preview")
	await process_frame
	var host := generator.get("_preview_host") as Node
	var solution := generator.get("_preview_solution") as Label
	if host == null or host.find_children("*", "ClockFace", true, false).is_empty():
		errors.append("Eltern-Generator: Uhr fehlt in der 24h-Vorschau.")
	else:
		var face := host.find_children("*", "ClockFace", true, false)[0] as ClockFace
		if not face.show_24h or face.hour != 14 or face.minute != 30:
			errors.append("Eltern-Generator: Vorschau-Ziffernblatt zeigt nicht 14:30 mit 24h-Ring.")
	if solution == null or not solution.text.contains("14:30"):
		errors.append("Eltern-Generator: Lösung 14:30 fehlt in der Vorschau.")
	var current: Dictionary = generator.call("_collect_current_task")
	if str(current.get("answer", "")) != "14:30":
		errors.append("Eltern-Generator: berechnete Antwort ist „%s“ statt „14:30“." % str(current.get("answer", "")))
	var validation := str(generator.call("_validate_task", current))
	if not validation.is_empty():
		errors.append("Eltern-Generator lehnt gültige 24h-Aufgabe ab: %s" % validation)
	var invalid_hour: Dictionary = current.duplicate(true)
	invalid_hour["hour"] = 24
	invalid_hour["answer"] = "24:30"
	if str(generator.call("_validate_task", invalid_hour)).is_empty():
		errors.append("Eltern-Generator akzeptiert Stunde 24.")
	var invalid_minute: Dictionary = current.duplicate(true)
	invalid_minute["minute"] = 17
	invalid_minute["answer"] = "14:17"
	if str(generator.call("_validate_task", invalid_minute)).is_empty():
		errors.append("Eltern-Generator akzeptiert Minute 17.")

	hour_spin.value = 3.0
	minute_spin.value = 30.0
	generator.call("_on_auto_answer_pressed")
	await process_frame
	current = generator.call("_collect_current_task")
	if str(current.get("answer", "")) != "03:30":
		errors.append("Eltern-Generator: 12h-Antwort ist „%s“ statt „03:30“." % str(current.get("answer", "")))
	if not str(generator.call("_validate_task", current)).is_empty():
		errors.append("Eltern-Generator lehnt gültige 12h-Aufgabe ab.")

	generator.queue_free()
	await process_frame
