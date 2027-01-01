extends SceneTree

## Prüft den Notizblatt-Modus:
## - schriftliche Mathe-Aufgaben erhalten automatisch `scratchpad: true`,
## - andere Mathe-Aufgaben nicht,
## - der Eltern-Generator speichert die Option und zeigt sie beim Bearbeiten,
## - ContentPacks akzeptiert nur echte Wahrheitswerte,
## - die LessonShell zeigt den Notizblatt-Knopf nur bei Bedarf und öffnet
##   ein Vollbild-Kästchenpapier mit Stift, Radieren, Löschen und Fertig,
## - Maus-/Touch-Zeichnen, Radieren, Leeren und erneutes Öffnen funktionieren.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-scratchpad godot --headless --path . \
##     --script res://tools/check_scratchpad.gd

var _errors: Array[String] = []


func _fail(message: String) -> void:
	_errors.append(message)


func _init() -> void:
	_run.call_deferred()


func _section_tasks(grade: int, section_id: String) -> Array:
	var sections := MathGenerator.get_sections(grade)
	var index := -1
	for i in sections.size():
		if str((sections[i] as Dictionary).get("id", "")) == section_id:
			index = i
			break
	if index < 0:
		_fail("Mathe-Abschnitt fehlt: K%d %s" % [grade, section_id])
		return []
	return MathGenerator.generate_section(grade, 10, index)


func _run() -> void:
	_check_math_generator()
	await _check_generator()
	_check_content_packs()
	await _check_lesson_shell()
	if _errors.is_empty():
		print("check_scratchpad: OK (Mathe, Generator, ContentPacks, LessonShell, Zeichnen)")
		quit(0)
		return
	for message in _errors:
		printerr("check_scratchpad: " + message)
	quit(1)


func _check_math_generator() -> void:
	var written := [
		[3, "k3_s04"],
		[3, "k3_s05"],
		[4, "k4_s03"],
		[4, "k4_s04"],
		[4, "k4_s05"],
	]
	for entry in written:
		var tasks := _section_tasks(int(entry[0]), str(entry[1]))
		if tasks.is_empty():
			continue
		for task in tasks:
			if str(task.get("type", "")) != "numpad":
				_fail("%s: schriftliche Aufgabe ist kein numpad." % str(entry[1]))
				break
			if not bool(task.get("scratchpad", false)):
				_fail("%s: schriftliche Aufgabe hat kein Notizblatt: %s" % [str(entry[1]), str(task.get("prompt", ""))])
				break
	var other := _section_tasks(4, "k4_s01")
	for task in other:
		if bool(task.get("scratchpad", false)):
			_fail("k4_s01: Nicht-schriftliche Aufgabe hat unerwartet ein Notizblatt: %s" % str(task.get("prompt", "")))
			break


func _check_generator() -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		_fail("TaskGenerator.tscn lädt nicht.")
		return
	var generator := scene.instantiate() as Node
	root.add_child(generator)
	await process_frame
	await process_frame
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	var check := generator.get("_task_scratchpad_check") as CheckBox
	if check == null:
		_fail("Eltern-Generator hat keine Notizblatt-Option.")
		generator.queue_free()
		return
	if not check.text.contains("Notizblatt"):
		_fail("Notizblatt-Option hat keine verständliche Beschriftung: %s" % check.text)
	if check.button_pressed:
		_fail("Notizblatt-Option ist bei neuer Aufgabe standardmäßig aktiv.")
	var types: Array = generator.get("_type_ids")
	var numpad_index := types.find("numpad")
	if numpad_index < 0:
		_fail("Eltern-Generator bietet numpad nicht an.")
	else:
		var option := generator.get("_task_type_option") as OptionButton
		if option != null:
			option.select(numpad_index)
			generator.call("_on_task_type_selected", numpad_index)
			await process_frame
		(generator.get("_task_prompt_edit") as TextEdit).text = "Rechne schriftlich: 17121 - 12515 = ?"
		(generator.get("_task_answer_edit") as LineEdit).text = "4606"
		check.button_pressed = true
		await process_frame
		var collected: Dictionary = generator.call("_collect_current_task")
		if not bool(collected.get("scratchpad", false)):
			_fail("Eltern-Generator übernimmt die Notizblatt-Option nicht in die Aufgabe.")
		var validation := str(generator.call("_validate_task", collected))
		if not validation.is_empty():
			_fail("Eltern-Generator lehnt Aufgabe mit Notizblatt ab: " + validation)
		var preview_has_note := false
		var preview := generator.get("_preview_host") as Node
		if preview != null:
			for label in preview.find_children("*", "Label", true, false):
				if label is Label and (label as Label).text.contains("Notizblatt"):
					preview_has_note = true
					break
		if not preview_has_note:
			_fail("Vorschau zeigt das Notizblatt nicht an.")
		generator.call("_on_save_task_pressed")
		await process_frame
		var tasks: Array = (generator.get("_collection") as Dictionary).get("tasks", [])
		if tasks.size() != 1 or not bool((tasks[0] as Dictionary).get("scratchpad", false)):
			_fail("Gespeicherte Aufgabe verliert die Notizblatt-Option.")
		generator.call("_on_new_task_pressed")
		await process_frame
		if check.button_pressed:
			_fail("Neue Aufgabe erbt die Notizblatt-Option.")
		var new_types: Array = generator.get("_type_ids")
		var new_index := new_types.find("numpad")
		var new_option := generator.get("_task_type_option") as OptionButton
		if new_index >= 0 and new_option != null:
			new_option.select(new_index)
			generator.call("_on_task_type_selected", new_index)
			await process_frame
		(generator.get("_task_prompt_edit") as TextEdit).text = "Wie viel ist 3 + 3?"
		(generator.get("_task_answer_edit") as LineEdit).text = "6"
		generator.call("_on_save_task_pressed")
		await process_frame
		tasks = (generator.get("_collection") as Dictionary).get("tasks", [])
		if tasks.size() != 2:
			_fail("Zweite Aufgabe wurde nicht gespeichert (%d)." % tasks.size())
		elif bool((tasks[1] as Dictionary).get("scratchpad", false)):
			_fail("Nachfolgende Aufgabe erbt das Notizblatt.")
		generator.call("_on_edit_task_pressed", 0)
		await process_frame
		if not check.button_pressed:
			_fail("Beim Bearbeiten wird die gespeicherte Notizblatt-Option nicht wiederhergestellt.")
		var invalid := {"type": "numpad", "prompt": "Rechne 2 + 2.", "answer": "4", "scratchpad": "ja"}
		if str(generator.call("_validate_task", invalid)).is_empty():
			_fail("Ungültiger Notizblatt-Wert wird nicht abgelehnt.")
	generator.queue_free()
	await process_frame


func _check_content_packs() -> void:
	var content_packs: Variant = root.get_node_or_null("/root/ContentPacks")
	if content_packs == null:
		_fail("ContentPacks-Autoload fehlt.")
		return
	var payload := {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "test-scratchpad",
		"title": "Notizblatt-Test",
		"version": "1.0.0",
		"sections": [{
			"subject": "fill_math",
			"grade": 4,
			"section": {
				"id": "test-scratchpad-s01",
				"title": "Schriftlich rechnen",
				"type": "mixed",
				"tasks": [{
					"id": "test-scratchpad-t01",
					"type": "numpad",
					"prompt": "Rechne schriftlich: 17121 - 12515 = ?",
					"answer": "4606",
					"scratchpad": true
				}]
			}
		}]
	}
	var valid_result: Dictionary = content_packs.call("validate_payload", payload)
	if not bool(valid_result.get("ok", false)):
		_fail("ContentPacks lehnt gültige Aufgabe mit Notizblatt ab: %s" % str(valid_result.get("message", "")))
	var bad: Dictionary = payload.duplicate(true)
	var bad_section: Dictionary = ((bad["sections"] as Array)[0] as Dictionary)["section"] as Dictionary
	var bad_task: Dictionary = (bad_section["tasks"] as Array)[0] as Dictionary
	bad_task["scratchpad"] = "ja"
	var bad_result: Dictionary = content_packs.call("validate_payload", bad)
	if bool(bad_result.get("ok", false)):
		_fail("ContentPacks akzeptiert ungültigen Notizblatt-Wert.")


func _mouse_button(canvas: ScratchpadCanvas, position: Vector2, pressed: bool) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	event.position = position
	canvas.call("_gui_input", event)


func _draw_mouse(canvas: ScratchpadCanvas, from_norm: Vector2, to_norm: Vector2) -> void:
	var a := from_norm * canvas.size
	var b := to_norm * canvas.size
	_mouse_button(canvas, a, true)
	for step in range(1, 13):
		var motion := InputEventMouseMotion.new()
		motion.position = a.lerp(b, float(step) / 12.0)
		motion.button_mask = MOUSE_BUTTON_MASK_LEFT
		canvas.call("_gui_input", motion)
	_mouse_button(canvas, b, false)


func _draw_touch(canvas: ScratchpadCanvas, from_norm: Vector2, to_norm: Vector2) -> void:
	var a := from_norm * canvas.size
	var b := to_norm * canvas.size
	var press := InputEventScreenTouch.new()
	press.index = 0
	press.pressed = true
	press.position = a
	canvas.call("_gui_input", press)
	for step in range(1, 9):
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = a.lerp(b, float(step) / 8.0)
		canvas.call("_gui_input", drag)
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.pressed = false
	release.position = b
	canvas.call("_gui_input", release)


func _check_lesson_shell() -> void:
	root.size = Vector2i(1280, 720)
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		_fail("LessonShell.tscn lädt nicht.")
		return
	var shell := scene.instantiate() as Node
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("setup", {"id": "fill_math", "display_name": "Mathe"})
	var task := {
		"type": "numpad",
		"prompt": "Rechne schriftlich: 17121 - 12515 = ?",
		"spoken": "Rechne schriftlich: 17121 minus 12515.",
		"answer": "4606",
		"scratchpad": true
	}
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame
	var scratchpad_button := shell.get("_scratchpad_button") as Button
	if scratchpad_button == null:
		_fail("LessonShell hat keinen Notizblatt-Knopf.")
		shell.queue_free()
		return
	if not scratchpad_button.visible or scratchpad_button.text != "Notizblatt":
		_fail("Notizblatt-Knopf ist bei scratchpad=true nicht sichtbar.")
	shell.call("_on_scratchpad_pressed")
	await process_frame
	await process_frame
	var overlay := shell.get("_scratchpad_overlay") as ScratchpadOverlay
	if overlay == null or not overlay.visible:
		_fail("Notizblatt-Overlay wird nicht geöffnet.")
		shell.queue_free()
		return
	if overlay.z_index <= 80:
		_fail("Notizblatt-Overlay liegt nicht über Ergebnis-/Feedback-Ebenen.")
	var shell_rect := (shell as Control).get_global_rect()
	var overlay_rect := overlay.get_global_rect()
	if absf(overlay_rect.size.x - shell_rect.size.x) > 2.0 or absf(overlay_rect.size.y - shell_rect.size.y) > 2.0:
		_fail("Notizblatt-Overlay füllt nicht den Bildschirm.")
	var prompt_label := overlay.get("_prompt_label") as Label
	if prompt_label == null or prompt_label.text != task["prompt"]:
		_fail("Notizblatt zeigt den Aufgabentext nicht an.")
	var canvas := overlay.get("_canvas") as ScratchpadCanvas
	if canvas == null:
		_fail("Notizblatt hat keine Zeichenfläche.")
		shell.queue_free()
		return
	if canvas.size.x < 500.0 or canvas.size.y < 200.0:
		_fail("Zeichenfläche ist zu klein (%s)." % str(canvas.size))
	var grid_step := canvas.grid_step()
	if grid_step < 28.0 or grid_step > 42.0:
		_fail("Kästchengröße außerhalb des sinnvollen Bereichs: %.1f" % grid_step)
	var pen := overlay.get("_pen_button") as Button
	var eraser := overlay.get("_eraser_button") as Button
	var clear := overlay.get("_clear_button") as Button
	var done := overlay.get("_done_button") as Button
	if pen == null or eraser == null or clear == null or done == null:
		_fail("Notizblatt hat nicht alle vier Werkzeuge.")
		shell.queue_free()
		return
	for button in [pen, eraser, clear, done]:
		if button.custom_minimum_size.y < 56.0:
			_fail("Notizblatt-Knopf zu klein für Touch: %s" % button.text)
	if pen.text != "Stift" or eraser.text != "Radieren" or clear.text != "Löschen" or done.text != "Fertig":
		_fail("Beschriftung der Notizblatt-Knöpfe stimmt nicht.")
	if not clear.disabled:
		_fail("Löschen ist auf leerem Notizblatt aktiv.")
	if canvas.tool != ScratchpadCanvas.Tool.PEN:
		_fail("Stift ist nicht standardmäßig ausgewählt.")

	_draw_mouse(canvas, Vector2(0.2, 0.3), Vector2(0.8, 0.3))
	if not canvas.has_ink() or canvas.stroke_count() != 1:
		_fail("Maus-Zeichnen erzeugt keinen Strich (%d)." % canvas.stroke_count())
	if clear.disabled:
		_fail("Löschen bleibt nach dem Zeichnen gesperrt.")
	_draw_touch(canvas, Vector2(0.2, 0.65), Vector2(0.42, 0.65))
	if canvas.stroke_count() != 2:
		_fail("Touch-Zeichnen erzeugt keinen zweiten Strich (%d)." % canvas.stroke_count())

	eraser.pressed.emit()
	await process_frame
	if canvas.tool != ScratchpadCanvas.Tool.ERASER:
		_fail("Radierer wird nicht aktiviert.")
	var points_before := canvas.point_count()
	_draw_mouse(canvas, Vector2(0.18, 0.65), Vector2(0.44, 0.65))
	if canvas.point_count() >= points_before:
		_fail("Radierer entfernt keine Striche.")
	if clear.disabled:
		_fail("Löschen ist gesperrt, obwohl noch die erste Linie da ist.")

	pen.pressed.emit()
	await process_frame
	if canvas.tool != ScratchpadCanvas.Tool.PEN:
		_fail("Stift wird nach dem Radieren nicht wieder aktiviert.")
	clear.pressed.emit()
	await process_frame
	if canvas.has_ink() or not clear.disabled:
		_fail("Löschen leert das Notizblatt nicht.")
	_draw_mouse(canvas, Vector2(0.25, 0.5), Vector2(0.4, 0.5))
	if not canvas.has_ink():
		_fail("Nach dem Leeren lässt sich nicht weiterzeichnen.")
	done.pressed.emit()
	await process_frame
	if overlay.visible:
		_fail("Fertig schließt das Notizblatt nicht.")
	if not canvas.has_ink():
		_fail("Notizblatt verliert die Zeichnung beim Schließen.")
	shell.call("_on_scratchpad_pressed")
	await process_frame
	if not overlay.visible or not canvas.has_ink():
		_fail("Erneutes Öffnen zeigt die Zeichnung nicht mehr.")
	var escape := InputEventKey.new()
	escape.keycode = KEY_ESCAPE
	escape.pressed = true
	overlay.call("_input", escape)
	await process_frame
	if overlay.visible:
		_fail("Escape schließt das Notizblatt nicht.")

	var plain_task := task.duplicate(true)
	plain_task.erase("scratchpad")
	shell.call("set_task", plain_task, 1, 10)
	await process_frame
	if scratchpad_button.visible:
		_fail("Notizblatt-Knopf ist ohne scratchpad-Option sichtbar.")
	shell.call("_on_scratchpad_pressed")
	await process_frame
	if is_instance_valid(shell.get("_scratchpad_overlay")):
		_fail("Notizblatt lässt sich ohne scratchpad-Option öffnen.")
	shell.queue_free()
	await process_frame
