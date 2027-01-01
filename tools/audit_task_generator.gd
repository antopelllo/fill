extends SceneTree

# Audit: Jeder im Eltern-Generator wählbare Aufgabentyp muss mit seiner
# Vorlage lesbar, gültig, berechenbar und in der Vorschau darstellbar sein.
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-audit-gen godot --headless --path . \
#     --script res://tools/audit_task_generator.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.call("set_tts_enabled", false)
		sm.call("set_tts_autoplay", false)
	var packed := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if packed == null:
		printerr("audit_task_generator: Szene lädt nicht.")
		quit(1)
		return
	var generator := packed.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame

	var failures := 0
	var checked := 0
	var types: Array = generator.call("_available_types")
	for type_id in types:
		var errors: Array[String] = []
		generator.call("_on_new_task_pressed")
		await process_frame
		var type_ids: Array = generator.get("_type_ids")
		var index := type_ids.find(type_id)
		if index < 0:
			errors.append("Typ fehlt in der Auswahl.")
			_record(str(type_id), errors)
			failures += 1
			continue
		var option := generator.get("_task_type_option") as OptionButton
		if option == null:
			errors.append("Typ-Auswahl fehlt.")
			_record(str(type_id), errors)
			failures += 1
			continue
		option.select(index)
		generator.call("_on_task_type_selected", index)
		await process_frame
		await process_frame
		var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
		if prompt_edit != null:
			prompt_edit.text = "Testfrage zu %s?" % str(type_id)
			await process_frame
		var task: Dictionary = generator.call("_collect_current_task")
		if task.is_empty():
			errors.append("Vorlage nicht lesbar: " + str(generator.get("_form_error")))
		else:
			var preview := generator.get("_preview_host") as Node
			var solution := generator.get("_preview_solution") as Label
			if preview == null or preview.get_child_count() == 0:
				errors.append("Vorschau bleibt leer.")
			if solution == null or solution.text.strip_edges().is_empty():
				errors.append("Lösungstext in der Vorschau fehlt.")
		checked += 1
		if not errors.is_empty():
			failures += 1
		_record(str(type_id), errors)

	# Wimmelbild ist bewusst nicht in der Typ-Auswahl (eigene Werkstatt),
	# muss aber als Vorlage/Generator-Typ definiert sein.
	var all_types: Dictionary = generator.get_script().get_script_constant_map().get("TASK_TYPES", {})
	var wimmel_errors: Array[String] = []
	if not all_types.has("wimmel"):
		wimmel_errors.append("TASK_TYPES enthält kein wimmel.")
	if not types.has("wimmel"):
		# Kein Fehler, aber im Bericht als eigene Werkstatt kenntlich machen.
		pass
	_record("wimmel (TASK_TYPES)", wimmel_errors)
	checked += 1
	if not wimmel_errors.is_empty():
		failures += 1

	# Code-Typ im Fach fill_code
	var code_errors: Array[String] = []
	generator.set("_subject_id", "fill_code")
	var code_types: Array = generator.call("_available_types")
	if code_types != ["code"]:
		code_errors.append("fill_code bietet nicht nur code an: %s" % str(code_types))
	var code_task: Dictionary = generator.call("_default_task", "code")
	if code_task.is_empty():
		code_errors.append("Code-Vorlage fehlt.")
	else:
		var code_validation := str(generator.call("_validate_task", code_task))
		if not code_validation.is_empty():
			code_errors.append("Code-Validierung: " + code_validation)
	_record("code (fill_code)", code_errors)
	checked += 1
	if not code_errors.is_empty():
		failures += 1

	generator.queue_free()
	var static_types: Array = all_types.keys()
	static_types.sort()
	print("AUDIT_GENERATOR_SUMMARY checked=%d failures=%d task_types=%d" % [checked, failures, static_types.size()])
	quit(0 if failures == 0 else 2)


func _record(name: String, errors: Array[String]) -> void:
	if errors.is_empty():
		print("AUDIT_GEN %-24s | PASS" % name)
	else:
		print("AUDIT_GEN %-24s | FAIL | %s" % [name, " ; ".join(errors)])
