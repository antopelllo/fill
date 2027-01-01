extends SceneTree

# Prüft, dass bei Diktat-Aufgaben der Kontextsatz mit vorgelesen wird –
# sowohl bei vorhandenen Lehrplan-Aufgaben als auch bei Aufgaben, die im
# Eltern-Generator ohne eigenen Vorlesetext (nur Kontext + Lösung) angelegt
# wurden.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-dictation godot --headless --path . \
#     --script res://tools/check_dictation_context.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	root.size = Vector2i(1280, 720)
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.call("set_tts_enabled", false)
		sm.call("set_tts_autoplay", false)

	# 1) Bestehende Lehrplan-Aufgabe mit context + spoken
	var lesson_data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/deutsch_k1.json"))
	var static_task: Dictionary = {}
	if lesson_data is Dictionary:
		for section in (lesson_data as Dictionary).get("sections", []):
			for raw in (section as Dictionary).get("tasks", []):
				var candidate := raw as Dictionary
				if str(candidate.get("type", "")) == "dictation" and str(candidate.get("id", "")) == "de_k1_s01_t10":
					static_task = candidate
					break
			if not static_task.is_empty():
				break
	if static_task.is_empty():
		errors.append("Statische Diktat-Aufgabe de_k1_s01_t10 fehlt.")
	else:
		var static_text: String = await _speech_text_for(static_task)
		var expected_context := str(static_task.get("context", ""))
		if not static_text.contains(expected_context):
			errors.append("Lehrplan-Diktat liest den Kontext nicht vor: „%s“" % static_text)
		if not static_text.contains(str(static_task.get("spoken", ""))):
			errors.append("Lehrplan-Diktat liest das Diktatwort nicht vor: „%s“" % static_text)

	# 2) Eltern-Generator: Diktat nur mit Kontext + Lösung, ohne eigenen Vorlesetext
	var generated_task := await _make_generator_dictation(errors)
	if not generated_task.is_empty():
		if str(generated_task.get("context", "")).is_empty():
			errors.append("Eltern-Generator speichert den Kontextsatz nicht.")
		if str(generated_task.get("spoken", "")).strip_edges() != "":
			errors.append("Testannahme verletzt: spoken sollte im Generator leer bleiben.")
		var generated_text: String = await _speech_text_for(generated_task)
		if not generated_text.contains(str(generated_task.get("context", ""))):
			errors.append("Generator-Diktat liest den Kontext nicht vor: „%s“" % generated_text)
		if not generated_text.contains(str(generated_task.get("answer", ""))):
			errors.append("Generator-Diktat liest das Diktatwort nicht vor: „%s“" % generated_text)

	if errors.is_empty():
		print("check_dictation_context: OK (Kontext + Diktatwort werden vorgelesen)")
		quit(0)
		return
	for message in errors:
		printerr("check_dictation_context: " + message)
	quit(1)


func _speech_text_for(task: Dictionary) -> String:
	var shell_scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if shell_scene == null:
		return ""
	var shell := shell_scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_deutsch", "display_name": "Deutsch"})
	shell.call("set_task", task.duplicate(true), 0, 10)
	await process_frame
	await process_frame
	var text := str(shell.call("_speech_text"))
	shell.queue_free()
	await process_frame
	return text


func _make_generator_dictation(errors: Array[String]) -> Dictionary:
	var packed := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if packed == null:
		errors.append("TaskGenerator.tscn lädt nicht.")
		return {}
	var generator := packed.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var type_ids: Array = generator.get("_type_ids")
	var dictation_index := type_ids.find("dictation")
	if dictation_index < 0:
		errors.append("Eltern-Generator bietet dictation nicht an.")
		generator.queue_free()
		return {}
	var type_option := generator.get("_task_type_option") as OptionButton
	type_option.select(dictation_index)
	generator.call("_on_task_type_selected", dictation_index)
	await process_frame
	await process_frame

	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit != null:
		prompt_edit.text = "Schreibe das Wort, das Fill vorliest."
	var controls: Dictionary = generator.get("_field_controls")
	var context_edit := controls.get("context") as LineEdit
	if context_edit == null:
		errors.append("Kontext-Feld fehlt im Generator.")
	else:
		context_edit.text = "Die Feuerwehr hört den Alarm. Bei Alarm fahren alle schnell los."
	var answer_edit := generator.get("_task_answer_edit") as LineEdit
	if answer_edit != null:
		answer_edit.text = "Alarm"
	var spoken_edit := generator.get("_task_spoken_edit") as LineEdit
	if spoken_edit != null:
		spoken_edit.text = ""
	await process_frame
	var task: Dictionary = generator.call("_collect_current_task")
	generator.queue_free()
	await process_frame
	if task.is_empty():
		errors.append("Generator-Diktat konnte nicht gelesen werden.")
	return task
