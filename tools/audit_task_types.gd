extends SceneTree

# Audit aller Aufgabentypen in der LessonShell.
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-audit godot --headless --path . \
#     --script res://tools/audit_task_types.gd

var _shell: Control
var _submitted: Array[String] = []
var _tasks: Dictionary = {}
var _results: Array[Dictionary] = []


func _init() -> void:
	_run.call_deferred()


func _on_submitted(answer: String) -> void:
	_submitted.append(answer)


func _load_static_tasks() -> void:
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		if not (data is Dictionary):
			continue
		var subject_id := "fill_deutsch"
		if file_name.contains("english"):
			subject_id = "fill_english"
		elif file_name.contains("sachunterricht"):
			subject_id = "fill_sachunterricht"
		elif file_name.contains("medien"):
			subject_id = "fill_medienkompetenz"
		elif file_name.contains("code"):
			subject_id = "fill_code"
		var sections: Variant = (data as Dictionary).get("sections", [])
		if not (sections is Array):
			continue
		for raw_section in (sections as Array):
			if not (raw_section is Dictionary):
				continue
			var tasks: Variant = (raw_section as Dictionary).get("tasks", [])
			if not (tasks is Array):
				continue
			for raw_task in (tasks as Array):
				if not (raw_task is Dictionary):
					continue
				var task: Dictionary = (raw_task as Dictionary).duplicate(true)
				task["_source_subject"] = subject_id
				var type_id := str(task.get("type", "")).to_lower()
				if not _tasks.has(type_id):
					_tasks[type_id] = []
				(_tasks[type_id] as Array).append(task)


func _first_task(type_id: String) -> Dictionary:
	var list: Array = _tasks.get(type_id, [])
	if list.is_empty():
		return {}
	return (list[0] as Dictionary).duplicate(true)


func _find_task(type_id: String, predicate: Callable) -> Dictionary:
	for raw in _tasks.get(type_id, []):
		var task := raw as Dictionary
		if bool(predicate.call(task)):
			return task.duplicate(true)
	return {}


func _set_case(task: Dictionary, subject_override: String = "") -> void:
	_submitted.clear()
	var subject_id := subject_override
	if subject_id.is_empty():
		subject_id = str(task.get("_source_subject", "fill_deutsch"))
	_shell.call("setup", {"id": subject_id, "display_name": ""})
	_shell.call("set_task", task.duplicate(true), 0, 10)
	await process_frame
	await process_frame


func _record(type_id: String, variant: String, task: Dictionary, errors: Array[String]) -> void:
	if errors.is_empty() and not task.is_empty():
		if _submitted.is_empty():
			errors.append("Keine Antwort abgegeben.")
		else:
			var got: String = str(_submitted.back())
			if not LessonAnswerCheck.is_correct(got, task):
				errors.append("Antwort „%s“ wird als falsch gewertet (erwartet „%s“)." % [got, str(task.get("answer", ""))])
	var ok := errors.is_empty()
	var label := type_id if variant.is_empty() else "%s:%s" % [type_id, variant]
	var line := "AUDIT %-34s | %s" % [label, "PASS" if ok else "FAIL"]
	if not ok:
		line += " | " + " ; ".join(errors)
	print(line)
	_results.append({"type": type_id, "variant": variant, "ok": ok, "errors": errors})


func _button_with_text(node: Node, text: String) -> Button:
	if node is Button and str((node as Button).text) == text:
		return node as Button
	for child in node.get_children():
		var found := _button_with_text(child, text)
		if found != null:
			return found
	return null


func _button_with_meta(node: Node, key: String, value: String) -> Button:
	if node is Button and node.has_meta(key) and str(node.get_meta(key)) == value:
		return node as Button
	for child in node.get_children():
		var found := _button_with_meta(child, key, value)
		if found != null:
			return found
	return null


func _choice_button(value: String) -> Button:
	for entry in _shell.get("_choice_buttons"):
		var button := entry as Button
		if button != null and str(button.get_meta("value", button.text)) == value:
			return button
	return null


func _action_button_text(text: String) -> Button:
	for entry in _shell.get("_action_buttons"):
		if entry is Button and is_instance_valid(entry) and str((entry as Button).text) == text:
			return entry as Button
	return null


func _action_button_meta(key: String, value: String) -> Button:
	for entry in _shell.get("_action_buttons"):
		if entry is Button and is_instance_valid(entry) and entry.has_meta(key) and str(entry.get_meta(key)) == value:
			return entry as Button
	return null


func _drag_tiles(node: Node) -> Array[Button]:
	var result: Array[Button] = []
	if node is Button:
		var script := node.get_script() as Script
		if script != null and script.resource_path.ends_with("DragTile.gd"):
			result.append(node as Button)
	for child in node.get_children():
		result.append_array(_drag_tiles(child))
	return result


func _check_submit(task: Dictionary, errors: Array[String]) -> void:
	# Wird nur für Spezialfälle mit direkter Erwartung genutzt.
	if _submitted.is_empty():
		errors.append("Keine Antwort abgegeben.")
	elif not LessonAnswerCheck.is_correct(_submitted.back(), task):
		errors.append("Falsche Antwort: „%s“ (erwartet „%s“)." % [_submitted.back(), str(task.get("answer", ""))])


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var sm: Variant = root.get_node_or_null("/root/SaveManager")
	if sm != null:
		sm.call("set_tts_enabled", false)
		sm.call("set_tts_autoplay", false)
	_load_static_tasks()
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("audit_task_types: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	_shell = scene.instantiate()
	root.add_child(_shell)
	await process_frame
	await process_frame
	_shell.connect("answer_submitted", _on_submitted)

	await _audit_choice()
	await _audit_color_choice()
	await _audit_keyboard_types()
	await _audit_audio()
	await _audit_drag()
	await _audit_numpad()
	await _audit_order()
	await _audit_visual_types()
	await _audit_drag_count()
	await _audit_match_memory()
	await _audit_sort_bins()
	await _audit_scene_tap()
	await _audit_story()
	await _audit_spot_error()
	await _audit_teach_fill_and_learn_quiz()
	await _audit_number_line()
	await _audit_balance_bar()
	await _audit_clock_money()
	await _audit_trace_rhythm()
	await _audit_experiment_scenario_source()
	await _audit_size_tap()

	_shell.queue_free()
	var passed := 0
	var failed := 0
	for result in _results:
		if bool(result.get("ok", false)):
			passed += 1
		else:
			failed += 1
	print("AUDIT_SUMMARY cases=%d passed=%d failed=%d" % [_results.size(), passed, failed])
	quit(0 if failed == 0 else 2)


# ---------------------------------------------------------------------------
# Einzelne Typen
# ---------------------------------------------------------------------------

func _audit_choice() -> void:
	for variant in ["text", "image", "color"]:
		var task := _find_task("choice", func(t: Dictionary) -> bool:
			var choices: Array = t.get("choices", [])
			if choices.is_empty():
				return false
			var is_image := false
			var is_color := false
			for raw in choices:
				if raw is Dictionary:
					var c := raw as Dictionary
					if not str(c.get("image", "")).is_empty():
						is_image = true
					if not str(c.get("color", "")).is_empty():
						is_color = true
			if variant == "image":
				return is_image
			if variant == "color":
				return is_color
			return not is_image and not is_color
		)
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine passende Aufgabe in den Daten.")
			_record("choice", variant, {}, errors)
			continue
		await _set_case(task)
		var button := _choice_button(str(task.get("answer", "")))
		if button == null:
			errors.append("Antwort-Button fehlt.")
		else:
			button.pressed.emit()
			await process_frame
			var confirm := _shell.get("_confirm_button") as Button
			if confirm == null:
				errors.append("Prüfen-Button fehlt.")
			elif confirm.disabled:
				errors.append("Prüfen bleibt nach Auswahl deaktiviert.")
			else:
				confirm.pressed.emit()
				await process_frame
		_record("choice", variant, task, errors)


func _audit_color_choice() -> void:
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
	var errors: Array[String] = []
	await _set_case(task)
	var swatches: Array = _shell.get("_action_buttons")
	if swatches.size() != 3:
		errors.append("Farbfelder: %d statt 3 Buttons." % swatches.size())
	var target: Button = null
	for entry in swatches:
		var button := entry as Button
		if str(button.get_meta("value", "")) == "rot":
			target = button
			if button.text != "":
				errors.append("Name sollte bei hide_label=true ausgeblendet sein.")
			if button.tooltip_text != "Rot" or button.accessibility_name != "Rot":
				errors.append("Farbfeld Rot hat keinen lesbaren Namen.")
			break
	if _shell.get("_confirm_button") != null:
		errors.append("Farben wählen sollte direkt ohne Prüfen-Button antworten.")
	if target == null:
		errors.append("Rotes Farbfeld fehlt.")
	else:
		target.pressed.emit()
		await process_frame
	_record("color_choice", "verdeckte_namen", task, errors)

	var labelled := {
		"type": "color_choice",
		"prompt": "Wähle Blau.",
		"answer": "blue",
		"choices": [
			{"value": "red", "label": "red", "color": "#E53935", "hide_label": false},
			"blue"
		]
	}
	errors = []
	await _set_case(labelled)
	var label_buttons: Array = _shell.get("_action_buttons")
	if label_buttons.size() != 2:
		errors.append("Farbfelder mit Namen: %d statt 2." % label_buttons.size())
	else:
		var texts: Array[String] = []
		for entry in label_buttons:
			texts.append((entry as Button).text)
		if texts != ["red", "blue"]:
			errors.append("Farbnamen werden nicht angezeigt: %s" % str(texts))
		(label_buttons[1] as Button).pressed.emit()
		await process_frame
	_record("color_choice", "namen_sichtbar", labelled, errors)


func _type_keyboard_text(keyboard: Control, text: String) -> bool:
	var shift := keyboard.get("_shift_button") as Button
	var letter_buttons: Array = keyboard.get("_letter_buttons")
	var all_buttons: Array = keyboard.get("_buttons")
	for character in text:
		var ch := str(character)
		if ch == " ":
			var space := _button_with_text(keyboard, "Leertaste")
			if space == null:
				return false
			space.pressed.emit()
			continue
		var lower := ch.to_lower()
		var is_upper := ch != lower and lower.length() == 1
		if is_upper and lower != "ß":
			var last_ms := int(keyboard.get("_last_shift_press_ms"))
			if Time.get_ticks_msec() - last_ms <= 420:
				await create_timer(0.43).timeout
			shift.pressed.emit()
			var letter: Button = null
			for entry in letter_buttons:
				if str((entry as Button).get_meta("lower", "")) == lower:
					letter = entry as Button
					break
			if letter == null:
				return false
			letter.pressed.emit()
			continue
		var letter_button: Button = null
		for entry in letter_buttons:
			if str((entry as Button).get_meta("lower", "")) == lower:
				letter_button = entry as Button
				break
		if letter_button != null:
			letter_button.pressed.emit()
			continue
		var direct: Button = null
		for entry in all_buttons:
			if entry is Button and str((entry as Button).text) == ch:
				direct = entry as Button
				break
		if direct == null:
			return false
		direct.pressed.emit()
	return true


func _audit_keyboard_types() -> void:
	for type_id in ["dictation", "keyboard"]:
		var tasks: Array = _tasks.get(type_id, [])
		var failures: Array[String] = []
		var tested := 0
		for raw in tasks:
			var task := (raw as Dictionary).duplicate(true)
			await _set_case(task)
			var keyboard := _shell.get("_text_input") as Control
			if keyboard == null:
				failures.append("%s: Tastatur fehlt." % str(task.get("id", "?")))
				continue
			var text := str(task.get("answer", ""))
			var typed: bool = await _type_keyboard_text(keyboard, text)
			if not typed:
				failures.append("%s: Zeichen nicht tippbar: %s" % [str(task.get("id", "?")), text])
				continue
			keyboard.call("submit")
			await process_frame
			tested += 1
			if _submitted.is_empty():
				failures.append("%s: Tastatur sendet keine Antwort." % str(task.get("id", "?")))
			elif not LessonAnswerCheck.is_correct(_submitted.back(), task):
				failures.append("%s: „%s“ statt „%s“." % [str(task.get("id", "?")), _submitted.back(), text])
			if failures.size() >= 4:
				break
		if tested == 0 and failures.is_empty():
			failures.append("Keine Aufgaben im Datenbestand.")
		var summary := " (%d Aufgaben getippt)" % tested
		if not failures.is_empty():
			summary = ""
		_record(type_id, "alle" + summary, {}, failures)


func _audit_audio() -> void:
	var variants := {
		"animal": func(t: Dictionary) -> bool: return not str(t.get("animal", "")).is_empty(),
		"spoken_de": func(t: Dictionary) -> bool: return str(t.get("animal", "")).is_empty() and str(t.get("spoken_language", "de")) != "en",
		"spoken_en": func(t: Dictionary) -> bool: return str(t.get("animal", "")).is_empty() and str(t.get("spoken_language", "de")) == "en",
	}
	for variant in variants.keys():
		var task := _find_task("audio", variants[variant])
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine passende Aufgabe.")
			_record("audio", variant, {}, errors)
			continue
		await _set_case(task)
		var audio_button: Button = null
		for entry in _shell.get("_action_buttons"):
			if entry is Button and str((entry as Button).text) in ["Tierstimme anhören", "Geräusch anhören", "Wort anhören", "Listen", "Anhören"]:
				audio_button = entry as Button
				break
		if audio_button == null:
			errors.append("Hör-Button fehlt.")
		else:
			audio_button.pressed.emit()
			await process_frame
		var choice := _choice_button(str(task.get("answer", "")))
		if choice == null:
			errors.append("Antwort-Button fehlt.")
		else:
			choice.pressed.emit()
			await process_frame
			var confirm := _shell.get("_confirm_button") as Button
			if confirm == null or confirm.disabled:
				errors.append("Prüfen fehlt oder bleibt deaktiviert.")
			else:
				confirm.pressed.emit()
				await process_frame
		_record("audio", variant, task, errors)


func _audit_drag() -> void:
	for variant in ["click_image", "click_text", "drop_zone"]:
		var image_wanted: bool = variant == "click_image"
		var click_text: bool = variant == "click_text"
		var task := _find_task("drag", func(t: Dictionary) -> bool:
			var choices: Array = t.get("choices", [])
			var has_image := false
			for raw in choices:
				if raw is Dictionary and not str((raw as Dictionary).get("image", "")).is_empty():
					has_image = true
			return has_image if image_wanted else (not has_image and click_text)
		)
		if variant == "drop_zone":
			task = _first_task("drag")
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine passende Aufgabe.")
			_record("drag", variant, {}, errors)
			continue
		await _set_case(task)
		var answer := str(task.get("answer", ""))
		if variant == "drop_zone":
			var zone := _shell.get("_drop_zone") as Control
			if zone == null:
				errors.append("DropZone fehlt.")
			else:
				var payload := {"value": answer, "label": answer, "image": null}
				if not bool(zone.call("_can_drop_data", Vector2.ZERO, payload)):
					errors.append("DropZone lehnt gültige Nutzlast ab.")
				else:
					zone.call("_drop_data", Vector2.ZERO, payload)
					await process_frame
		else:
			var tile: Button = null
			for entry in _drag_tiles(_shell.get("input_host")):
				if str(entry.get("value")) == answer:
					tile = entry
					break
			if tile == null:
				errors.append("Passende Kachel fehlt.")
			else:
				tile.pressed.emit()
				await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null:
			errors.append("Prüfen fehlt.")
		elif confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
		_record("drag", variant, task, errors)


func _type_numpad(pad: Control, text: String) -> bool:
	for character in text:
		var button := _button_with_text(pad, str(character))
		if button == null:
			return false
		button.pressed.emit()
	return true


func _audit_numpad() -> void:
	var tasks: Array = _tasks.get("numpad", [])
	var failures: Array[String] = []
	var tested := 0
	for raw in tasks:
		var task := (raw as Dictionary).duplicate(true)
		await _set_case(task)
		var pad := _shell.get("_numpad") as Control
		if pad == null:
			failures.append("%s: Zahlenblock fehlt." % str(task.get("id", "?")))
			continue
		var ok: bool = _type_numpad(pad, str(task.get("answer", "")))
		if not ok:
			failures.append("%s: Zahl nicht tippbar." % str(task.get("id", "?")))
			continue
		pad.call("submit")
		await process_frame
		tested += 1
		if _submitted.is_empty() or not LessonAnswerCheck.is_correct(_submitted.back(), task):
			failures.append("%s: falsche/keine Antwort." % str(task.get("id", "?")))
		if failures.size() >= 4:
			break
	if tested == 0 and failures.is_empty():
		failures.append("Keine Aufgaben im Datenbestand.")
	var numpad_variant := "alle"
	if failures.is_empty():
		numpad_variant = "alle (%d)" % tested
	_record("numpad", numpad_variant, {}, failures)


func _audit_order() -> void:
	var task := _first_task("order")
	var errors: Array[String] = []
	if task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("order", "", {}, errors)
		return
	await _set_case(task)
	var tiles_list: Array = task.get("tiles", [])
	for wanted in tiles_list:
		var clicked := false
		for entry in _shell.get("_order_tiles"):
			var tile := entry as DragTile
			if tile != null and tile.visible and str(tile.value) == str(wanted):
				tile.pressed.emit()
				clicked = true
				break
		if not clicked:
			errors.append("Kachel nicht gefunden: %s" % str(wanted))
			break
		await process_frame
	var confirm := _shell.get("_confirm_button") as Button
	if confirm == null or confirm.disabled:
		errors.append("Prüfen bleibt deaktiviert.")
	else:
		confirm.pressed.emit()
		await process_frame
	_record("order", "", task, errors)


func _audit_visual_types() -> void:
	# visual_numpad
	var task := {
		"type": "visual_numpad",
		"prompt": "Wie viele sind es zusammen?",
		"answer": "5",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 2,
		"right": 3,
		"operator": "+",
		"unit_singular": "Zitrone",
		"unit_plural": "Zitronen"
	}
	var errors: Array[String] = []
	await _set_case(task, "fill_math")
	var pad := _shell.get("_numpad") as Control
	if pad == null:
		errors.append("Zahlenblock fehlt.")
	else:
		var marks := 0
		for entry in _shell.get("_action_buttons"):
			if entry is Button and (entry as Button).toggle_mode:
				marks += 1
				if marks == 1:
					(entry as Button).button_pressed = true
					await process_frame
		if marks != 5:
			errors.append("Abstreich-Marken: %d statt 5." % marks)
		if not _type_numpad(pad, "5"):
			errors.append("Zahl nicht tippbar.")
		else:
			pad.call("submit")
			await process_frame
	_record("visual_numpad", "", task, errors)

	# visual_choice: Zahlenauswahl
	var vtask := {
		"type": "visual_choice",
		"prompt": "Wie viele sind es zusammen?",
		"answer": "5",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 3,
		"right": 2,
		"operator": "+",
		"choices": ["4", "5", "6"]
	}
	errors = []
	await _set_case(vtask, "fill_math")
	var vc_buttons: Array = _shell.get("_choice_buttons")
	var vc_texts: Array[String] = []
	for entry in vc_buttons:
		vc_texts.append(str((entry as Button).text))
	if vc_texts != ["4", "5", "6"]:
		errors.append("Zahlenauswahl wird nicht als 4/5/6 angezeigt: %s" % str(vc_texts))
	var choice := _choice_button("5")
	if choice == null:
		errors.append("Antwort-Button fehlt.")
	else:
		choice.pressed.emit()
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("visual_choice", "zahlen", vtask, errors)

	# Alte/eigene visual_choice-Aufgabe mit Bild-Antworten: Bilder dürfen nicht
	# als Antwortkacheln erscheinen, nur ihre Zahlen als Text.
	var legacy := {
		"type": "visual_choice",
		"prompt": "Wie viele Zitronen sind es?",
		"answer": "3",
		"icon": "res://assets/ui/icon_lemon.png",
		"left": 3,
		"right": 0,
		"operator": "",
		"choices": [
			{"value": "3", "label": "3", "image": "res://assets/ui/icon_lemon.png"},
			{"value": "4", "label": "4", "image": "res://assets/ui/icon_lemon.png"}
		]
	}
	errors = []
	await _set_case(legacy, "fill_math")
	var has_picture_choice := false
	for entry in _shell.get("_choice_buttons"):
		var button := entry as Button
		if button.text != "3" and button.text != "4":
			has_picture_choice = true
		for child in button.get_children():
			if child is TextureRect:
				has_picture_choice = true
	if has_picture_choice:
		errors.append("Bild-Antworten werden bei visual_choice noch als Bildkacheln angezeigt.")
	var legacy_choice := _choice_button("3")
	if legacy_choice == null:
		errors.append("Zahl-Button fehlt bei Legacy-Aufgabe.")
	else:
		legacy_choice.pressed.emit()
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("visual_choice", "bild_als_text", legacy, errors)


func _audit_drag_count() -> void:
	var task := {
		"type": "drag_count",
		"prompt": "Füge drei Zitronen in den Korb.",
		"answer": "3",
		"item_image": "res://assets/ui/icon_lemon.png",
		"item_label": "Zitrone",
		"item_plural": "Zitronen",
		"container_label": "Korb",
		"available": 5
	}
	var errors: Array[String] = []
	await _set_case(task, "fill_math")
	var tiles_list := _drag_tiles(_shell.get("input_host"))
	if tiles_list.size() != 5:
		errors.append("Kacheln: %d statt 5." % tiles_list.size())
	else:
		for i in 3:
			tiles_list[i].pressed.emit()
			await process_frame
		var zone := _shell.get("_drop_zone") as Control
		if zone == null or int(zone.call("get_count")) != 3:
			errors.append("Korb enthält nicht 3 Teile.")
		var clear_button := _action_button_text("Leeren")
		if clear_button == null:
			errors.append("Leeren-Button fehlt.")
		else:
			clear_button.pressed.emit()
			await process_frame
			if int(zone.call("get_count")) != 0:
				errors.append("Leeren setzt den Korb nicht zurück.")
			var confirm_after_clear := _shell.get("_confirm_button") as Button
			if confirm_after_clear != null and not confirm_after_clear.disabled:
				errors.append("Prüfen bleibt nach Leeren aktiv.")
		for i in 3:
			tiles_list[i].pressed.emit()
			await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("drag_count", "", task, errors)


func _audit_match_memory() -> void:
	for type_id in ["match_pairs", "memory"]:
		var task := _first_task(type_id)
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine Aufgabe.")
			_record(type_id, "", {}, errors)
			continue
		await _set_case(task)
		var cards: Array = _shell.get("_match_cards")
		var by_pair: Dictionary = {}
		for entry in cards:
			var card := entry as Dictionary
			var pair := int(card.get("pair", -1))
			if not by_pair.has(pair):
				by_pair[pair] = []
			(by_pair[pair] as Array).append(card)
		for pair in by_pair.keys():
			var pair_cards: Array = by_pair[pair]
			if pair_cards.size() != 2:
				errors.append("Paar %d hat nicht 2 Karten." % int(pair))
				continue
			for card in pair_cards:
				var button := (card as Dictionary).get("button") as Button
				if button == null or button.disabled:
					errors.append("Karte nicht antippbar.")
				else:
					button.pressed.emit()
				await process_frame
		await process_frame
		_record(type_id, "", task, errors)


func _audit_sort_bins() -> void:
	var text_task := _find_task("sort_bins", func(t: Dictionary) -> bool:
		var tiles: Array = t.get("tiles", [])
		if tiles.size() < 4:
			return false
		for raw in tiles:
			if raw is Dictionary and not str((raw as Dictionary).get("image", "")).is_empty():
				return false
		return true
	)
	var image_task := _find_task("sort_bins", func(t: Dictionary) -> bool:
		for raw in t.get("tiles", []):
			if raw is Dictionary and not str((raw as Dictionary).get("image", "")).is_empty():
				return true
		return false
	)
	for pair in [["text", text_task], ["image", image_task]]:
		var variant := str(pair[0])
		var task: Dictionary = pair[1]
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine passende Aufgabe.")
			_record("sort_bins", variant, {}, errors)
			continue
		await _set_case(task)
		var sort_tiles: Array = _shell.get("_sort_tiles")
		var bins: Array = _shell.get("_sort_bins")
		if sort_tiles.is_empty():
			errors.append("Keine Kacheln.")
		for entry in sort_tiles:
			var tile := entry as Dictionary
			var tile_button := tile.get("button") as Button
			if tile_button == null or not tile_button.visible:
				errors.append("Kachel-Button fehlt.")
				continue
			tile_button.pressed.emit()
			await process_frame
			var bin_id := str(tile.get("bin", ""))
			var bin_button: Button = null
			for raw_bin in bins:
				var bin := raw_bin as Dictionary
				if str(bin.get("id", "")) == bin_id:
					bin_button = bin.get("title") as Button
					break
			if bin_button == null:
				errors.append("Korb fehlt: %s" % bin_id)
				continue
			bin_button.pressed.emit()
			await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
		_record("sort_bins", variant, task, errors)


func _audit_scene_tap() -> void:
	# Items-Variante (echte Daten)
	var task := _first_task("scene_tap")
	var errors: Array[String] = []
	if task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("scene_tap", "items", {}, errors)
	else:
		await _set_case(task)
		var target := _button_with_meta(_shell.get("input_host"), "value", str(task.get("answer", "")))
		if target == null:
			errors.append("Ziel-Button fehlt.")
		else:
			target.pressed.emit()
			await process_frame
		_record("scene_tap", "items", task, errors)

	# Hotspot-Variante (nicht in statischen Daten, aber im Typ unterstützt)
	var hotspot_task := {
		"type": "scene_tap",
		"prompt": "Tippe auf das Auto.",
		"scene_image": "res://assets/ui/pictures/dinge/auto.png",
		"hotspots": [
			{"id": "links", "label": "Baum", "rect": [0.05, 0.1, 0.2, 0.2]},
			{"id": "rechts", "label": "Auto", "rect": [0.72, 0.68, 0.2, 0.2]}
		],
		"answer": "rechts"
	}
	errors = []
	await _set_case(hotspot_task, "fill_deutsch")
	var hotspot_buttons: Array[Button] = []
	for entry in _shell.get("_action_buttons"):
		if entry is Button and str((entry as Button).text) == "" and (entry as Button).tooltip_text in ["Baum", "Auto"]:
			hotspot_buttons.append(entry as Button)
	if hotspot_buttons.size() != 2:
		errors.append("Hotspot-Buttons fehlen (%d)." % hotspot_buttons.size())
	else:
		var right := hotspot_buttons[1]
		var parent_control := right.get_parent() as Control
		if parent_control != null:
			var frame_rect := parent_control.get_global_rect()
			var hit_rect := right.get_global_rect()
			if not frame_rect.encloses(hit_rect):
				errors.append("Hotspot ragt aus dem Bildbereich (Hit %s, Frame %s)." % [str(hit_rect), str(frame_rect)])
		right.pressed.emit()
		await process_frame
		_record("scene_tap", "hotspots", hotspot_task, errors)


func _audit_story() -> void:
	var task := _first_task("story")
	var errors: Array[String] = []
	if task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("story", "mit_fragen", {}, errors)
	else:
		await _set_case(task)
		await _solve_story(task, errors)
		_record("story", "mit_fragen", task, errors)

	var no_q := {
		"type": "story",
		"prompt": "Bringe die Geschichte in die richtige Reihenfolge.",
		"cards": [
			{"value": "Erst", "label": "Erst"},
			{"value": "Dann", "label": "Dann"},
			{"value": "Zuletzt", "label": "Zuletzt"}
		],
		"answer": "Erst>Dann>Zuletzt|"
	}
	errors = []
	await _set_case(no_q)
	await _solve_story(no_q, errors)
	_record("story", "ohne_fragen", no_q, errors)


func _solve_story(task: Dictionary, errors: Array[String]) -> void:
	var cards: Array = _shell.get("_story_cards")
	for raw_card in task.get("cards", []):
		var wanted := str((raw_card as Dictionary).get("value", ""))
		var pressed := false
		for entry in cards:
			var story_card := entry as Dictionary
			if str(story_card.get("value", "")) == wanted:
				var button := story_card.get("button") as Button
				if button != null:
					button.pressed.emit()
					pressed = true
					break
		if not pressed:
			errors.append("Story-Karte nicht gefunden: %s" % wanted)
			return
		await process_frame
	var next_button := _action_button_text("Weiter")
	if next_button == null or next_button.disabled:
		errors.append("Weiter bleibt deaktiviert.")
		return
	next_button.pressed.emit()
	await process_frame
	var questions: Array = task.get("questions", [])
	if questions.is_empty():
		await process_frame
		return
	for index in questions.size():
		if index >= ( _shell.get("_story_choice_rows") as Array).size():
			errors.append("Fragen-UI fehlt.")
			return
		var row: Dictionary = (_shell.get("_story_choice_rows") as Array)[index]
		var answer := str(row.get("answer", ""))
		var chosen := false
		for entry in row.get("buttons", []):
			var button := entry as Button
			if str(button.get_meta("tile_value", "")) == answer:
				button.pressed.emit()
				chosen = true
				break
		if not chosen:
			errors.append("Story-Antwort-Button fehlt: %s" % answer)
			return
	await process_frame
	var confirm := _shell.get("_confirm_button") as Button
	if confirm == null or confirm.disabled:
		errors.append("Story-Prüfen bleibt deaktiviert.")
		return
	confirm.pressed.emit()
	await process_frame


func _audit_spot_error() -> void:
	var task := _first_task("spot_error")
	var errors: Array[String] = []
	if task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("spot_error", "", {}, errors)
		return
	await _set_case(task)
	var answer := str(task.get("answer", ""))

	var parts := answer.split(":", true, 1)
	if parts.size() != 2:
		errors.append("Ungültige Lösung.")
	else:
		var token_button := _action_button_meta("spot_token_index", parts[0])
		if token_button == null:
			errors.append("Fehler-Token-Button fehlt.")
		else:
			token_button.pressed.emit()
			await process_frame
		var fix_button := _action_button_meta("tile_value", parts[1])
		if fix_button == null:
			errors.append("Korrektur-Button fehlt.")
		else:
			fix_button.pressed.emit()
			await process_frame
	var confirm := _shell.get("_confirm_button") as Button
	if confirm == null or confirm.disabled:
		errors.append("Prüfen bleibt deaktiviert.")
	else:
		confirm.pressed.emit()
		await process_frame
	_record("spot_error", "", task, errors)


func _audit_teach_fill_and_learn_quiz() -> void:
	for type_id in ["teach_fill", "learn_quiz"]:
		var task := _first_task(type_id)
		var errors: Array[String] = []
		if task.is_empty():
			errors.append("Keine Aufgabe.")
			_record(type_id, "", {}, errors)
			continue
		await _set_case(task)
		if type_id == "learn_quiz":
			var knowledge := _shell.get("_knowledge_button") as Button
			if knowledge == null:
				errors.append("Wissen-Button fehlt.")
			else:
				knowledge.pressed.emit()
				await process_frame
				var popup := _shell.get("_knowledge_popup") as Control
				if popup == null:
					errors.append("Wissens-Popup öffnet nicht.")
				else:
					var close_button := _button_with_text(popup, "Zurück zur Frage")
					if close_button == null:
						errors.append("Popup-Schließen fehlt.")
					else:
						close_button.pressed.emit()
						await process_frame
						if _shell.get("_knowledge_popup") != null and is_instance_valid(_shell.get("_knowledge_popup")):
							errors.append("Wissens-Popup schließt nicht.")
		var choice := _choice_button(str(task.get("answer", "")))
		if choice == null:
			errors.append("Antwort-Button fehlt.")
		else:
			choice.pressed.emit()
			await process_frame
			var confirm := _shell.get("_confirm_button") as Button
			if confirm == null or confirm.disabled:
				errors.append("Prüfen bleibt deaktiviert.")
			else:
				confirm.pressed.emit()
				await process_frame
		_record(type_id, "", task, errors)


func _audit_number_line() -> void:
	var task := {
		"type": "number_line",
		"prompt": "Wo liegt 7?",
		"answer": "7",
		"min": 0,
		"max": 20,
		"target": 7,
		"tolerance": 0
	}
	var errors: Array[String] = []
	await _set_case(task, "fill_math")
	var sliders: Array = _shell.get("_extra_sliders")
	if sliders.is_empty():
		errors.append("Slider fehlt.")
	else:
		var line := sliders[0] as HSlider
		line.value = 7.0
		await process_frame
		var label := _shell.get("_number_line_value_label") as Label
		if label == null or label.text != "7":
			errors.append("Wertanzeige folgt nicht.")
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("number_line", "", task, errors)


func _audit_balance_bar() -> void:
	var task := {
		"type": "balance",
		"prompt": "Waage: Links liegen 8.",
		"answer": "8",
		"left": 8,
		"weights": [1, 2, 3, 5]
	}
	var errors: Array[String] = []
	await _set_case(task, "fill_math")
	var five := _button_with_text(_shell.get("input_host"), "5")
	var three := _button_with_text(_shell.get("input_host"), "3")
	if five == null or three == null:
		errors.append("Gewichts-Buttons fehlen.")
	else:
		five.pressed.emit()
		await process_frame
		three.pressed.emit()
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("balance", "", task, errors)

	var bar := {
		"type": "bar_model",
		"prompt": "Welcher Teil fehlt?",
		"answer": "5",
		"parts": [3, 5],
		"total": 8,
		"unknown": 1,
		"choices": ["3", "4", "5", "8"]
	}
	errors = []
	await _set_case(bar, "fill_math")
	var choice := _action_button_meta("tile_value", "5")
	if choice == null:
		errors.append("Antwort-Button fehlt.")
	else:
		choice.pressed.emit()
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("bar_model", "", bar, errors)


func _audit_clock_money() -> void:
	var clock := {
		"type": "clock_set",
		"prompt": "Stelle 14:30 ein.",
		"answer": "14:30",
		"hour": 14,
		"minute": 30
	}
	var errors: Array[String] = []
	await _set_case(clock, "fill_math")
	var hour_slider := _shell.get("_clock_hour_slider") as HSlider
	var minute_slider := _shell.get("_clock_minute_slider") as HSlider
	if hour_slider == null or minute_slider == null:
		errors.append("Uhr-Slider fehlen.")
	else:
		hour_slider.value = 14.0
		minute_slider.value = 30.0
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("clock_set", "", clock, errors)

	var money := {
		"type": "money_pay",
		"prompt": "Bezahle 3,00 € passend.",
		"answer": "300",
		"price_cents": 300,
		"coins": [100, 200],
		"show_paid_total": true
	}
	errors = []
	await _set_case(money, "fill_math")
	var one := _button_with_text(_shell.get("input_host"), "1 €")
	var two := _button_with_text(_shell.get("input_host"), "2 €")
	if one == null or two == null:
		errors.append("Münz-Buttons fehlen.")
	else:
		one.pressed.emit()
		await process_frame
		two.pressed.emit()
		await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
	_record("money_pay", "", money, errors)


func _audit_trace_rhythm() -> void:
	var trace_task := _find_task("trace", func(t: Dictionary) -> bool: return str(t.get("glyph", "")) == "A")
	if trace_task.is_empty():
		trace_task = _first_task("trace")
	var errors: Array[String] = []
	if trace_task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("trace", "", {}, errors)
	else:
		await _set_case(trace_task)
		var canvas := _shell.get("_trace_canvas") as Control
		if canvas == null:
			errors.append("TraceCanvas fehlt.")
		else:
			var waypoints: Array = canvas.get("waypoints")
			var csize: Vector2 = canvas.size
			if waypoints.is_empty() or csize.x <= 0.0 or csize.y <= 0.0:
				errors.append("Waypoints/Größe fehlen (%s)." % str(csize))
			else:
				var rect := canvas.get_global_rect()
				var points: Array[Vector2] = []
				for waypoint in waypoints:
					points.append(rect.position + (waypoint as Vector2) * rect.size)
				var down := InputEventScreenTouch.new()
				down.index = 0
				down.position = points[0]
				down.pressed = true
				Input.parse_input_event(down)
				await process_frame
				for index in range(1, points.size()):
					var drag := InputEventScreenDrag.new()
					drag.index = 0
					drag.position = points[index]
					drag.relative = points[index] - points[index - 1]
					Input.parse_input_event(drag)
					await process_frame
				var up := InputEventScreenTouch.new()
				up.index = 0
				up.position = points[points.size() - 1]
				up.pressed = false
				Input.parse_input_event(up)
				await process_frame
				await process_frame
				var done := _action_button_text("Fertig")
				if done == null:
					errors.append("Fertig-Button fehlt.")
				else:
					done.pressed.emit()
					await process_frame
		_record("trace", "", trace_task, errors)

	var rhythm := _find_task("tap_rhythm", func(t: Dictionary) -> bool: return int(t.get("taps", 0)) >= 1)
	var rerrors: Array[String] = []
	if rhythm.is_empty():
		rerrors.append("Keine Aufgabe.")
		_record("tap_rhythm", "", {}, rerrors)
	else:
		await _set_case(rhythm)
		var tap_button := _action_button_text("Klopfen")
		if tap_button == null:
			rerrors.append("Klopfen-Button fehlt.")
		else:
			for _i in int(rhythm.get("taps", 0)):
				tap_button.pressed.emit()
				await process_frame
			await create_timer(1.45).timeout
			await process_frame
		_record("tap_rhythm", "", rhythm, rerrors)


func _audit_experiment_scenario_source() -> void:
	var experiment := _first_task("experiment")
	var errors: Array[String] = []
	if experiment.is_empty():
		errors.append("Keine Aufgabe.")
		_record("experiment", "", {}, errors)
	else:
		await _set_case(experiment)
		var predict_button: Button = null
		var explain_button: Button = null
		for entry in _shell.get("_action_buttons"):
			if not (entry is Button):
				continue
			var button := entry as Button
			if button.text == str(experiment.get("predict_answer", "")):
				predict_button = button
			elif button.text == str(experiment.get("explain_answer", "")):
				explain_button = button
		if predict_button == null or explain_button == null:
			errors.append("Antwort-Buttons fehlen.")
		else:
			predict_button.pressed.emit()
			await process_frame
			var obs := _shell.get("_experiment_observation_label") as Control
			var explain_host := _shell.get("_experiment_explain_host") as Control
			if obs == null or not obs.visible:
				errors.append("Beobachtung wird nicht sichtbar.")
			if explain_host == null or not explain_host.visible:
				errors.append("Erklärung wird nicht sichtbar.")
			explain_button.pressed.emit()
			await process_frame
			var confirm := _shell.get("_experiment_confirm") as Button
			if confirm == null or confirm.disabled:
				errors.append("Prüfen bleibt deaktiviert.")
			else:
				confirm.pressed.emit()
				await process_frame
		_record("experiment", "", experiment, errors)

	var scenario := _first_task("scenario")
	errors = []
	if scenario.is_empty():
		errors.append("Keine Aufgabe.")
		_record("scenario", "", {}, errors)
	else:
		await _set_case(scenario)
		var steps: Array = scenario.get("steps", [])
		for step_index in steps.size():
			var step := steps[step_index] as Dictionary
			var answer := str(step.get("answer", ""))
			var chosen := false
			for entry in _shell.get("_scenario_choice_buttons"):
				var button := entry as Button
				if button != null and button.text == answer:
					button.pressed.emit()
					chosen = true
					break
			if not chosen:
				errors.append("Schritt %d: Antwort-Button fehlt." % (step_index + 1))
				break
			await process_frame
			var continue_button := _shell.get("_scenario_continue") as Button
			if continue_button == null or continue_button.disabled:
				errors.append("Schritt %d: Weiter deaktiviert." % (step_index + 1))
				break
			continue_button.pressed.emit()
			await process_frame
		_record("scenario", "", scenario, errors)

	var source_task := _first_task("source_check")
	errors = []
	if source_task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("source_check", "", {}, errors)
	else:
		await _set_case(source_task)
		for criterion in source_task.get("criteria", []):
			var crit := criterion as Dictionary
			if bool(crit.get("correct", false)):
				var button := _action_button_meta("tile_value", str(crit.get("id", "")))
				if button == null:
					errors.append("Kriterium-Button fehlt: %s" % str(crit.get("id", "")))
				else:
					button.pressed.emit()
					await process_frame
		var confirm := _shell.get("_confirm_button") as Button
		if confirm == null or confirm.disabled:
			errors.append("Prüfen bleibt deaktiviert.")
		else:
			confirm.pressed.emit()
			await process_frame
		_record("source_check", "", source_task, errors)


func _audit_size_tap() -> void:
	var task := _first_task("size_tap")
	var errors: Array[String] = []
	if task.is_empty():
		errors.append("Keine Aufgabe.")
		_record("size_tap", "", {}, errors)
		return
	await _set_case(task, "fill_sachunterricht")
	var board := _shell.find_child("SizeTapBoard", true, false)
	if board == null:
		errors.append("SizeTapBoard fehlt.")
	else:
		var target: Button = null
		for child in board.get_children():
			if child is Button and str(child.get_meta("item_id", "")) == str(task.get("answer", "")):
				target = child as Button
				break
		if target == null:
			errors.append("Ziel-Button fehlt.")
		else:
			target.pressed.emit()
			await process_frame
	_record("size_tap", "", task, errors)
