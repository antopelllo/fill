extends SceneTree

# Prüft den Aufgabentyp puzzle:
# - Zahlenhaus und fehlende Zahl bauen den Zahlenblock auf,
# - Uhrzeit lesen zeigt Ziffernblatt und Antwortmöglichkeiten,
# - Zahlen schreiben bindet die Nachspurfläche ein,
# - Geräusch zu Bild baut Zieh-Feld und Tierstimmen-Button,
# - der Mathe-Generator erzeugt alle neuen Puzzle-Abschnitte,
# - die Aufgabenkarte bleibt in jeder Puzzle-Art innerhalb des Hauptbereichs
#   und verdeckt weder Seitenleiste noch Bildschirmrand; die frühere untere
#   Übungsziel-Leiste ist entfernt (Tagesziel steht im Hauptmenü).
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-puzzle godot --headless --path . \
#     --script res://tools/check_puzzle.gd

const LAYOUT_WINDOW := Vector2i(1600, 1000)

var _errors: Array[String] = []
var _submitted: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	# Realistische Fenstergröße: 1600×1000 ergibt mit dem Projekt-Stretch
	# (canvas_items/expand) eine logische Fläche von 1280×800.
	root.size = LAYOUT_WINDOW
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		_fail("LessonShell.tscn lädt nicht.")
		_finish()
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.connect("answer_submitted", _on_answer_submitted)

	await _check_number_house(shell)
	await _check_missing_number(shell)
	await _check_clock_read(shell)
	await _check_number_trace(shell)
	await _check_sound_picture(shell)
	_check_generator()
	await _check_parent_generator()

	shell.queue_free()
	_finish()


func _check_number_house(shell: Node) -> void:
	var task := {
		"type": "puzzle",
		"puzzle_kind": "number_house",
		"prompt": "Zahlenhaus: Oben steht 10, links 4. Welche Zahl fehlt rechts?",
		"answer": "6",
		"roof": 10,
		"left": 4,
		"right": 6,
		"missing": "right"
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	if shell.get("_puzzle_blank_label") == null:
		_fail("Zahlenhaus zeigt kein leeres Fenster.")
	if shell.get("_text_input") == null:
		_fail("Zahlenhaus baut keinen Zahlenblock auf.")
	var host := shell.get("input_host") as Node
	if host == null or host.find_children("*", "NumberHouse", true, false).is_empty():
		_fail("Zahlenhaus zeichnet kein Haus.")
	_check_touch_targets("Zahlenhaus", _numpad_buttons(shell), 56.0)
	await _check_layout(shell, "Zahlenhaus")
	await _expect_answer("Zahlenhaus", "6", _submit_text.bind(shell, "6"))


func _check_missing_number(shell: Node) -> void:
	var task := {
		"type": "puzzle",
		"puzzle_kind": "missing_number",
		"prompt": "Trage die passende Zahl ein: 4 + ? = 10",
		"answer": "6",
		"equation": ["4", "+", "?", "=", "10"]
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	if shell.get("_puzzle_blank_label") == null:
		_fail("Fehlende Zahl zeigt kein Fragezeichen-Feld.")
	if shell.get("_text_input") == null:
		_fail("Fehlende Zahl baut keinen Zahlenblock auf.")
	await _check_layout(shell, "Fehlende Zahl")
	await _expect_answer("Fehlende Zahl", "6", _submit_text.bind(shell, "6"))


func _check_clock_read(shell: Node) -> void:
	var task := {
		"type": "puzzle",
		"puzzle_kind": "clock_read",
		"prompt": "Mia schaut auf die Uhr. Wie viel Uhr ist es?",
		"answer": "07:30",
		"clock_hour": 7,
		"clock_minute": 30,
		"choices": ["07:30", "08:30", "06:30", "07:00"]
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	var choices: Array = shell.get("_choice_buttons")
	if choices.size() != 4:
		_fail("Uhrzeit lesen baut %d statt 4 Antworten auf." % choices.size())
	var host := shell.get("input_host") as Node
	if host == null or host.find_children("*", "ClockFace", true, false).is_empty():
		_fail("Uhrzeit lesen zeigt kein Ziffernblatt.")
	_check_touch_targets("Uhrzeit lesen", choices, 60.0)
	await _check_layout(shell, "Uhrzeit lesen")
	await _expect_answer("Uhrzeit lesen", "07:30", _submit_choice.bind(shell, "07:30"))


func _check_number_trace(shell: Node) -> void:
	var task := {
		"type": "puzzle",
		"puzzle_kind": "number_trace",
		"prompt": "Spure die Zahl 3 mit dem Finger nach.",
		"answer": "3",
		"glyph": "3",
		"waypoints": [[0.32, 0.25], [0.6, 0.2], [0.62, 0.45], [0.65, 0.6], [0.6, 0.8], [0.32, 0.78]],
		"min_coverage": 0.4,
		"trace_tolerance": 0.22
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	if shell.get("_trace_canvas") == null:
		_fail("Zahlen schreiben bindet keine Nachspurfläche ein.")
	await _check_layout(shell, "Zahlen schreiben")
	await _expect_answer("Zahlen schreiben", "3", _submit_direct.bind(shell, "3"))


func _check_sound_picture(shell: Node) -> void:
	var task := {
		"type": "puzzle",
		"puzzle_kind": "sound_picture",
		"prompt": "Hör zu und ziehe das passende Bild in den Rahmen.",
		"animal": "hund",
		"answer": "Hund",
		"choices": [
			{"value": "Hund", "label": "Hund", "image": "res://assets/ui/animals/hund.png"},
			{"value": "Katze", "label": "Katze", "image": "res://assets/ui/animals/katze.png"},
			{"value": "Kuh", "label": "Kuh", "image": "res://assets/ui/animals/kuh.png"},
			{"value": "Ente", "label": "Ente", "image": "res://assets/ui/animals/ente.png"}
		]
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	if shell.get("_drop_zone") == null:
		_fail("Geräusch zu Bild baut kein Zieh-Feld auf.")
	var actions: Array = shell.get("_action_buttons")
	var has_audio := false
	for action in actions:
		if action is Button and str((action as Button).text) == "Tierstimme anhören":
			has_audio = true
			break
	if not has_audio:
		_fail("Geräusch zu Bild hat keinen Tierstimmen-Button.")
	await _check_layout(shell, "Geräusch zu Bild")
	await _expect_answer("Geräusch zu Bild", "Hund", _submit_drop.bind(shell, "Hund"))


func _check_generator() -> void:
	var expected := {
		0: {"k0_s09": "number_trace", "k0_s10": "number_house", "k0_s11": "missing_number"},
		1: {"k1_s14": "number_house", "k1_s15": "missing_number", "k1_s16": "clock_read"},
		2: {"k2_s16": "number_house", "k2_s17": "clock_read"},
	}
	for grade in expected.keys():
		var found: Dictionary = {}
		var sections := MathGenerator.get_sections(grade)
		for section_index in sections.size():
			var section: Dictionary = sections[section_index]
			var section_id := str(section.get("id", ""))
			if not expected[grade].has(section_id):
				continue
			var tasks := MathGenerator.generate_section(grade, 10, section_index)
			if tasks.size() != 10:
				_fail("K%d %s: %d statt 10 Aufgaben." % [grade, section_id, tasks.size()])
				continue
			for task in tasks:
				var kind := str(task.get("puzzle_kind", ""))
				if kind != str(expected[grade][section_id]):
					_fail("K%d %s: falsche Puzzle-Art %s." % [grade, section_id, kind])
					break
			found[section_id] = true
		for section_id in expected[grade].keys():
			if not found.has(section_id):
				_fail("K%d: Abschnitt %s fehlt." % [grade, section_id])


func _check_parent_generator() -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		_fail("TaskGenerator.tscn lädt nicht.")
		return
	var generator := scene.instantiate()
	root.add_child(generator)
	await process_frame
	var types: Array = generator.call("_available_types")
	if not types.has("puzzle"):
		_fail("Eltern-Generator bietet puzzle nicht an.")
	if types.has("place_parts"):
		_fail("Eltern-Generator blendet place_parts nicht aus.")
	var puzzle_task: Dictionary = generator.call("_default_task", "puzzle")
	if str(puzzle_task.get("puzzle_kind", "")) != "number_house":
		_fail("Eltern-Generator: Puzzle-Vorlage hat keine Puzzle-Art.")
	if not puzzle_task.has("roof") or not puzzle_task.has("waypoints") or not puzzle_task.has("choices"):
		_fail("Eltern-Generator: Puzzle-Vorlage ist unvollständig.")
	var parts_task: Dictionary = generator.call("_default_task", "place_parts")
	if not parts_task.has("pieces") or not parts_task.has("slots"):
		_fail("Eltern-Generator: place_parts-Vorlage ist unvollständig.")
	await _check_parent_preview(generator)
	generator.queue_free()
	await process_frame


func _check_parent_preview(generator: Node) -> void:
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var type_ids: Array = generator.get("_type_ids")
	var puzzle_index := type_ids.find("puzzle")
	if puzzle_index < 0:
		_fail("Eltern-Generator: Puzzle-Typ fehlt in der Typenliste.")
		return
	var type_option := generator.get("_task_type_option") as OptionButton
	if type_option == null:
		_fail("Eltern-Generator: Typenauswahl fehlt.")
		return
	type_option.select(puzzle_index)
	generator.call("_on_task_type_selected", puzzle_index)
	await process_frame
	var prompt_edit := generator.get("_task_prompt_edit") as TextEdit
	if prompt_edit != null:
		prompt_edit.text = "Zahlenhaus: Oben 10, links 4. Welche Zahl fehlt rechts?"
	var controls: Dictionary = generator.get("_field_controls")
	if controls.get("roof") is SpinBox:
		(controls["roof"] as SpinBox).value = 10
	if controls.get("left") is SpinBox:
		(controls["left"] as SpinBox).value = 4
	if controls.get("right") is SpinBox:
		(controls["right"] as SpinBox).value = 6
	if controls.get("missing") is OptionButton:
		(controls["missing"] as OptionButton).select(1)
	generator.call("_refresh_preview")
	await process_frame
	var host := generator.get("_preview_host") as Node
	var solution := generator.get("_preview_solution") as Label
	if host == null or host.get_child_count() == 0:
		_fail("Eltern-Generator: Vorschau bleibt leer.")
		return
	if host.find_children("*", "NumberHouse", true, false).is_empty():
		_fail("Eltern-Generator: Zahlenhaus fehlt in der Vorschau.")
	if solution == null or not solution.text.contains("6"):
		_fail("Eltern-Generator: Vorschau zeigt die berechnete Lösung nicht.")

	if controls.has("puzzle_kind") or controls.has("clock_hour") or controls.has("equation") or controls.has("waypoints"):
		_fail("Eltern-Generator: Zahlenhaus zeigt noch Felder anderer Puzzle-Arten.")
	if str(generator.call("_selected_type")) != "puzzle":
		_fail("Eltern-Generator: Zahlenhaus-Typ ist nicht ausgewählt.")
	if str(generator.call("_type_label", "puzzle")) != "Zahlenhaus":
		_fail("Eltern-Generator: Puzzle-Typ heißt nicht „Zahlenhaus“.")
	var current_task: Dictionary = generator.call("_collect_current_task")
	if str(current_task.get("puzzle_kind", "")) != "number_house":
		_fail("Eltern-Generator: Zahlenhaus speichert nicht puzzle_kind=number_house.")
	await _check_legacy_puzzle_editable(generator)


func _check_legacy_puzzle_editable(generator: Node) -> void:
	# Bestehende Aufgaben anderer Puzzle-Arten bleiben editierbar, obwohl neue
	# Aufgaben im Eltern-Generator nur noch das Zahlenhaus anbieten.
	var legacy := {
		"type": "puzzle",
		"puzzle_kind": "clock_read",
		"prompt": "Wie viel Uhr ist es?",
		"answer": "07:30",
		"clock_hour": 7,
		"clock_minute": 30,
		"choices": ["07:30", "08:30", "06:30"]
	}
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.set("_draft", legacy.duplicate(true))
	generator.call("_fill_task_form")
	await process_frame
	if str(generator.call("_selected_type")) != "puzzle":
		_fail("Bestehende Puzzle-Aufgabe ist im Generator nicht mehr editierbar.")
	var controls: Dictionary = generator.get("_field_controls")
	if not controls.has("puzzle_kind") or not controls.has("clock_hour"):
		_fail("Bestehende Uhr-Puzzle-Aufgabe verliert ihre Felder im Generator.")


func _check_layout(shell: Node, label: String) -> void:
	# Zwei zusätzliche Frames: Die Shell plant ihre Größe über mehrere
	# Layout-Durchläufe. Eine Rückkopplung würde hier sofort sichtbar.
	await process_frame
	await process_frame
	var main := shell.get_node_or_null("Main") as Control
	var card := shell.get_node_or_null("Main/HBox/TaskColumn/TaskCard") as Control
	var mascot := shell.get_node_or_null("Main/HBox/MascotColumn") as Control
	var root_control := shell as Control
	if shell.get_node_or_null("GoalBar") != null:
		_fail("%s: untere Übungsziel-Leiste ist noch vorhanden." % label)
	if main == null or card == null or mascot == null or root_control == null:
		_fail("%s: Layout-Knoten fehlen." % label)
		return
	var max_main_height := root_control.size.y - main.offset_top + main.offset_bottom
	if main.size.y > max_main_height + 1.0:
		_fail("%s: Hauptbereich wächst über den Bildschirm (%d > %d px)." % [label, int(main.size.y), int(max_main_height)])
	var card_rect := card.get_global_rect()
	var main_rect := main.get_global_rect()
	var mascot_rect := mascot.get_global_rect()
	if card_rect.position.y < main_rect.position.y - 1.0 or card_rect.end.y > main_rect.end.y + 1.0:
		_fail("%s: Aufgabenkarte verlässt den Hauptbereich." % label)
	if card_rect.end.y > root_control.get_global_rect().end.y + 1.0:
		_fail("%s: Aufgabenkarte verlässt den Bildschirm." % label)
	if card_rect.end.x > mascot_rect.position.x + 1.0:
		_fail("%s: Aufgabenkarte verdeckt die Seitenleiste." % label)


func _numpad_buttons(shell: Node) -> Array:
	var pad := shell.get("_numpad") as Node
	if pad == null:
		_fail("Zahlenblock fehlt.")
		return []
	return pad.find_children("*", "Button", true, false)


func _check_touch_targets(label: String, buttons: Array, minimum: float) -> void:
	if buttons.is_empty():
		_fail("%s: keine Antwort-Buttons für die Tippziel-Prüfung." % label)
		return
	for button in buttons:
		var control := button as Control
		if control == null or control.custom_minimum_size.y < minimum:
			_fail("%s: Tippziel unter %.0f px." % [label, minimum])
			return


func _on_answer_submitted(value: String) -> void:
	_submitted.append(value)


func _submit_text(shell: Node, text: String) -> void:
	shell.call("_on_input_submitted", text)


func _submit_choice(shell: Node, value: String) -> void:
	shell.call("_on_choice_selected", value, value)
	shell.call("_on_confirm_pressed")


func _submit_drop(shell: Node, value: String) -> void:
	shell.call("_on_dropped", value)
	shell.call("_on_confirm_pressed")


func _submit_direct(shell: Node, value: String) -> void:
	shell.call("_submit_answer", value)


func _expect_answer(label: String, expected: String, action: Callable) -> void:
	_submitted.clear()
	action.call()
	await process_frame
	if _submitted.is_empty():
		_fail("%s: Antwort wird nicht abgesendet." % label)
	elif _submitted[0] != expected:
		_fail("%s: Antwort '%s' statt '%s'." % [label, _submitted[0], expected])


func _fail(message: String) -> void:
	_errors.append(message)


func _finish() -> void:
	if _errors.is_empty():
		print("check_puzzle: OK (5 Puzzle-Arten, 8 Generator-Abschnitte, Eltern-Vorschau)")
		quit(0)
		return
	for message in _errors:
		printerr("check_puzzle: " + message)
	quit(1)
