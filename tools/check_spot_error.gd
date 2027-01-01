extends SceneTree

# Prüft den Aufgabentyp "Fehler finden" im Aufgaben-Generator:
# - bestehende Aufgaben ohne fix_answer werden korrekt geladen,
# - die Korrektur landet nicht mehr unter "Weitere falsche Vorschläge",
# - Dropdown (1-basiert) und Lösungsanzeige (1-basiert) passen zusammen,
# - intern bleibt das kompatible Format "<0-basierter Index>:<Korrektur>".
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-spot-error godot --headless --path . \
#     --script res://tools/check_spot_error.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		_fail(["TaskGenerator.tscn lädt nicht."])
		return
	var generator := scene.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame

	if str(generator.call("_spot_answer_display", "3:Fehler")) != "4:Fehler":
		errors.append("Lösungsanzeige rechnet den 0-basierten Index nicht auf 1 hoch.")
	if str(generator.call("_spot_answer_display", "")) != "":
		errors.append("Leere Lösungsanzeige muss leer bleiben.")

	var all_tasks := _all_spot_errors()
	if all_tasks.is_empty():
		errors.append("Keine bestehende spot_error-Aufgabe gefunden.")
	for raw_task in all_tasks:
		var task: Dictionary = raw_task as Dictionary
		var validation := str(generator.call("_validate_task", task))
		if not validation.is_empty():
			errors.append("%s: bestehende Aufgabe wird abgelehnt: %s" % [str(task.get("id", "?")), validation])
		var tokens: Variant = task.get("tokens", [])
		if tokens is Array:
			var sentence := str(generator.call("_tokens_to_sentence", tokens))
			var roundtrip: Array = generator.call("_sentence_to_tokens", sentence) as Array
			var wrong_index := int(task.get("wrong_index", -1))
			if wrong_index < 0 or wrong_index >= roundtrip.size():
				errors.append("%s: falsches Wort liegt nach Satz-Roundtrip außerhalb." % str(task.get("id", "?")))
			elif str(roundtrip[wrong_index]) != str((tokens as Array)[wrong_index]):
				errors.append("%s: Wortnummer verschiebt sich beim Bearbeiten (%s statt %s)." % [
					str(task.get("id", "?")),
					str(roundtrip[wrong_index]),
					str((tokens as Array)[wrong_index])
				])
	var existing: Dictionary = {}
	for raw_task in all_tasks:
		var candidate: Dictionary = raw_task as Dictionary
		if str(candidate.get("id", "")) == "de_k4_s13_t05":
			existing = candidate
			break
	if existing.is_empty():
		errors.append("Bestehende spot_error-Aufgabe de_k4_s13_t05 nicht gefunden.")
	else:
		generator.set("_draft", existing.duplicate(true))
		generator.call("_fill_task_form")
		await process_frame
		var correction := generator.get("_spot_correction_edit") as LineEdit
		var extras := generator.get("_spot_extra_fixes_edit") as LineEdit
		var wrong := generator.get("_spot_wrong_option") as OptionButton
		var answer_edit := generator.get("_task_answer_edit") as LineEdit
		if correction == null or extras == null or wrong == null or answer_edit == null:
			errors.append("spot_error-Editorfelder fehlen.")
		else:
			if correction.text != "dem":
				errors.append("Korrektur wird nicht aus answer übernommen: %s" % correction.text)
			if extras.text != "den":
				errors.append("Falsche Zusatzvorschläge beim Laden: %s" % extras.text)
			if wrong.item_count <= 3 or not wrong.get_item_text(wrong.selected).begins_with("4:"):
				errors.append("Falsches Wort ist nicht als 4. Wort vorausgewählt.")
			if answer_edit.text != "4:dem":
				errors.append("Lösungsfeld zeigt nicht 4:dem: %s" % answer_edit.text)
			var collected: Dictionary = generator.call("_collect_spot_error") as Dictionary
			collected["type"] = "spot_error"
			if int(collected.get("wrong_index", -1)) != 3 or str(collected.get("fix_answer", "")) != "dem":
				errors.append("Sammeln liefert falschen Index oder Korrektur: %s" % str(collected))
			var fixes: Variant = collected.get("fix_choices", [])
			if not (fixes is Array) or not (fixes as Array).has("dem") or not (fixes as Array).has("den"):
				errors.append("fix_choices enthält Korrektur und Ablenker nicht.")
			var computed := str(generator.call("_compute_answer", collected))
			if computed != "3:dem":
				errors.append("Interne Antwort muss 3:dem bleiben: %s" % computed)

	# Screenshot-Fall: 4. Wort ("Fehler") ausgewählt, Korrektur "Fehler",
	# Zusatz "Vehler" -> Anzeige 4:Fehler, intern 3:Fehler.
	var sentence := generator.get("_spot_sentence_edit") as LineEdit
	if sentence != null:
		sentence.text = "Das ist ein Fehler est test."
		generator.call("_refresh_spot_wrong_options")
		var wrong := generator.get("_spot_wrong_option") as OptionButton
		if wrong != null and wrong.item_count > 3:
			wrong.select(3)
		var correction := generator.get("_spot_correction_edit") as LineEdit
		if correction != null:
			correction.text = "Fehler"
		var extras := generator.get("_spot_extra_fixes_edit") as LineEdit
		if extras != null:
			extras.text = "Vehler"
		var collected: Dictionary = generator.call("_collect_spot_error") as Dictionary
		collected["type"] = "spot_error"
		var computed := str(generator.call("_compute_answer", collected))
		if computed != "3:Fehler":
			errors.append("Screenshot-Fall: interne Antwort ist nicht 3:Fehler: %s" % computed)
		if str(generator.call("_spot_answer_display", computed)) != "4:Fehler":
			errors.append("Screenshot-Fall: Anzeige ist nicht 4:Fehler.")
		collected["type"] = "spot_error"
		collected["prompt"] = "Finde den Fehler."
		collected["answer"] = computed
		var validation := str(generator.call("_validate_task", collected))
		if not validation.is_empty():
			errors.append("Gültige spot_error-Aufgabe wird abgelehnt: %s" % validation)
		var stale := collected.duplicate(true)
		stale["answer"] = "4:Fehler"
		if str(generator.call("_validate_task", stale)).is_empty():
			errors.append("Veraltete Lösung (4:Fehler statt 3:Fehler) wird nicht erkannt.")
		var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
		if prompt_edit != null:
			prompt_edit.text = "Finde den Fehler."
		var current: Dictionary = generator.call("_collect_current_task") as Dictionary
		if str(current.get("answer", "")) != "3:Fehler":
			errors.append("Sammeln im Editor speichert nicht 3:Fehler: %s" % str(current.get("answer", "")))
		var answer_field := generator.get("_task_answer_edit") as LineEdit
		if answer_field != null and answer_field.text != "4:Fehler":
			errors.append("Lösungsfeld zeigt nach dem Sammeln nicht 4:Fehler: %s" % answer_field.text)
		var current_validation := str(generator.call("_validate_task", current))
		if not current_validation.is_empty():
			errors.append("Gesammelte Aufgabe ist ungültig: %s" % current_validation)

	generator.queue_free()
	await process_frame
	if errors.is_empty():
		print("check_spot_error: OK (Editor, Anzeige 1-basiert, Speicherung 0-basiert)")
		quit(0)
		return
	_fail(errors)


func _all_spot_errors() -> Array:
	var result: Array = []
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		if not (parsed is Dictionary):
			continue
		for raw_section in (parsed as Dictionary).get("sections", []):
			if not (raw_section is Dictionary):
				continue
			for raw_task in (raw_section as Dictionary).get("tasks", []):
				if raw_task is Dictionary and str((raw_task as Dictionary).get("type", "")) == "spot_error":
					result.append(raw_task)
	return result


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_spot_error: " + message)
	quit(1)
