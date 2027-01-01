extends SceneTree

# Prüft den neuen Vorschul-Aufgabentyp „size_tap“:
# - alle 12 Aufgaben laden und rendern,
# - jede Form hat eine Trefferfläche von mindestens 44 px,
# - die Trefferflächen überlappen nicht,
# - die richtige Form meldet die hinterlegte Antwort,
# - eine falsche Form meldet eine andere Antwort.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_size_tap.gd

const LESSON := "res://data/lessons/sachunterricht_k0.json"
const SECTION := "su_k0_s06"

var _submitted := ""


func _on_submitted(value: String) -> void:
	_submitted = value


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LESSON))
	if not (parsed is Dictionary):
		_finish(errors, "Sachunterricht K0 lässt sich nicht lesen.")
		return
	var sections: Variant = (parsed as Dictionary).get("sections", [])
	if not (sections is Array):
		_finish(errors, "Sachunterricht K0 hat keine Abschnitte.")
		return
	var section: Dictionary = {}
	for raw_section in (sections as Array):
		if raw_section is Dictionary and str((raw_section as Dictionary).get("id", "")) == SECTION:
			section = raw_section as Dictionary
			break
	if section.is_empty():
		_finish(errors, "Abschnitt %s fehlt." % SECTION)
		return
	var tasks: Array[Dictionary] = []
	for raw_task in section.get("tasks", []):
		if raw_task is Dictionary:
			var task := (raw_task as Dictionary).duplicate(true)
			task["language"] = "de"
			task["section_id"] = SECTION
			task["section_title"] = str(section.get("title", ""))
			task["type"] = str(task.get("type", "size_tap"))
			task["prompt"] = str(task.get("prompt", ""))
			task["answer"] = str(task.get("answer", ""))
			task["spoken"] = str(task.get("spoken", ""))
			tasks.append(task)
	if tasks.size() != 12:
		errors.append("size_tap-Abschnitt hat %d statt 12 Aufgaben." % tasks.size())
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		_finish(errors, "LessonShell.tscn lädt nicht.")
		return
	root.size = Vector2i(1280, 720)
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_sachunterricht", "display_name": "Sachunterricht"})
	await process_frame

	for index in tasks.size():
		var task := tasks[index]
		shell.call("set_task", task, index, tasks.size())
		await process_frame
		await process_frame
		var board := shell.find_child("SizeTapBoard", true, false) as SizeTapBoard
		if board == null:
			errors.append("%s: SizeTapBoard fehlt." % task.get("id", index))
			continue
		if board.shape != str(task.get("shape", "dot")):
			errors.append("%s: Board-Shape %s statt %s." % [task.get("id", index), board.shape, task.get("shape", "dot")])
		var expected_items: Array = task.get("items", [])
		if board.items.size() != expected_items.size():
			errors.append("%s: Board zeichnet %d statt %d Formen." % [task.get("id", index), board.items.size(), expected_items.size()])
		var buttons: Array[Button] = []
		for child in board.get_children():
			if child is Button:
				buttons.append(child as Button)
		if buttons.size() != expected_items.size():
			errors.append("%s: %d Trefferflächen statt %d Formen." % [task.get("id", index), buttons.size(), expected_items.size()])
			continue
		for button in buttons:
			if button.size.x < 44.0 or button.size.y < 44.0:
				errors.append("%s: Trefferfläche zu klein (%d×%d)." % [task.get("id", index), int(button.size.x), int(button.size.y)])
		for first in range(buttons.size()):
			for second in range(first + 1, buttons.size()):
				if buttons[first].get_rect().intersects(buttons[second].get_rect()):
					errors.append("%s: Trefferflächen %d und %d überlappen." % [task.get("id", index), first + 1, second + 1])
		var target_id := str(task.get("answer", ""))
		var target: Button = null
		for button in buttons:
			if str(button.get_meta("item_id", "")) == target_id:
				target = button
				break
		if target == null:
			errors.append("%s: Zielform %s hat keinen Button." % [task.get("id", index), target_id])
			continue
		_submitted = ""
		shell.answer_submitted.connect(_on_submitted)
		target.pressed.emit()
		await process_frame
		shell.answer_submitted.disconnect(_on_submitted)
		if _submitted != target_id:
			errors.append("%s: richtige Form meldet '%s' statt '%s'." % [task.get("id", index), _submitted, target_id])

	# Echte Maus/Touch-Eingabe: Ein Klick auf die Zielform muss ankommen.
	if not tasks.is_empty():
		var task := tasks[0]
		shell.call("set_task", task, 0, tasks.size())
		await process_frame
		await process_frame
		var board := shell.find_child("SizeTapBoard", true, false) as SizeTapBoard
		if board != null:
			var target: Button = null
			for child in board.get_children():
				if child is Button and str(child.get_meta("item_id", "")) == str(task.get("answer", "")):
					target = child as Button
					break
			if target == null:
				errors.append("Klick-Test: Zielform hat keinen Button.")
			else:
				_submitted = ""
				shell.answer_submitted.connect(_on_submitted)
				var center := target.get_global_rect().get_center()
				var down := InputEventScreenTouch.new()
				down.index = 0
				down.position = center
				down.pressed = true
				Input.parse_input_event(down)
				await process_frame
				var up := InputEventScreenTouch.new()
				up.index = 0
				up.position = center
				up.pressed = false
				Input.parse_input_event(up)
				await process_frame
				await process_frame
				shell.answer_submitted.disconnect(_on_submitted)
				if _submitted != str(task.get("answer", "")):
					errors.append("Klick-Test: Mausklick auf die Zielform wurde nicht erkannt.")

	# Falsche Form: eine andere Form darf nicht als richtig durchgehen.
	if not tasks.is_empty():
		var task := tasks[0]
		shell.call("set_task", task, 0, tasks.size())
		await process_frame
		await process_frame
		var board := shell.find_child("SizeTapBoard", true, false) as SizeTapBoard
		if board != null:
			var wrong: Button = null
			for child in board.get_children():
				if child is Button and str(child.get_meta("item_id", "")) != str(task.get("answer", "")):
					wrong = child as Button
					break
			if wrong == null:
				errors.append("Keine falsche Form für den Negativtest gefunden.")
			else:
				_submitted = ""
				shell.answer_submitted.connect(_on_submitted)
				wrong.pressed.emit()
				await process_frame
				shell.answer_submitted.disconnect(_on_submitted)
				if _submitted == str(task.get("answer", "")):
					errors.append("Falsche Form meldet die richtige Antwort.")

	shell.queue_free()

	var generator_scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if generator_scene == null:
		errors.append("TaskGenerator.tscn lädt nicht.")
	else:
		var generator := generator_scene.instantiate() as Node
		root.add_child(generator)
		await process_frame
		await process_frame
		var types: Array = generator.call("_available_types")
		if not types.has("size_tap"):
			errors.append("Eltern-Generator bietet size_tap nicht an.")
		var draft: Dictionary = generator.call("_default_task", "size_tap")
		var draft_items: Variant = draft.get("items", [])
		if not (draft_items is Array) or (draft_items as Array).size() != 6:
			errors.append("Eltern-Generator: size_tap-Vorlage hat nicht sechs Formen.")
		if str(generator.call("_compute_answer", draft)) != str(draft.get("answer", "")):
			errors.append("Eltern-Generator berechnet die size_tap-Lösung falsch.")
		var validation := str(generator.call("_validate_task", draft))
		if not validation.is_empty():
			errors.append("Eltern-Generator lehnt gültige size_tap-Aufgabe ab: " + validation)
		for shape in ["bar", "ring"]:
			var shaped: Dictionary = generator.call("_default_task", "size_tap")
			shaped["shape"] = shape
			shaped["target"] = "thickest"
			shaped["items"] = generator.call("_make_size_tap_items", shape, "thickest", 6, "")
			shaped["answer"] = generator.call("_size_tap_answer", shaped)
			var shaped_validation := str(generator.call("_validate_task", shaped))
			if not shaped_validation.is_empty():
				errors.append("Eltern-Generator lehnt gültige %s-Aufgabe ab: %s" % [shape, shaped_validation])
		generator.queue_free()
		await process_frame

	_finish(errors, "")


func _finish(errors: Array[String], fatal: String) -> void:
	if not fatal.is_empty():
		errors.append(fatal)
	if errors.is_empty():
		print("check_size_tap: OK (12 Aufgaben, Trefferflächen und Antworten geprüft)")
		quit(0)
		return
	for message in errors:
		printerr("check_size_tap: " + message)
	quit(1)
