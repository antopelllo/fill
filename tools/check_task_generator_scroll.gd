extends SceneTree

# Prüft, dass der Aufgaben-Editor im Elternbereich auch mit dem Finger
# scrollt, wenn die Geste auf dem Formular beginnt (nicht nur auf dem
# Scrollbalken oder am Rand).
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-editor-scroll godot --headless --path . \
#     --script res://tools/check_task_generator_scroll.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var errors: Array[String] = []
	var packed := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if packed == null:
		_fail(["TaskGenerator.tscn lädt nicht."])
		return
	var generator := packed.instantiate()
	if generator == null:
		_fail(["TaskGenerator konnte nicht instanziiert werden."])
		return
	root.add_child(generator)
	await process_frame
	await process_frame
	await create_timer(0.2).timeout

	# Neue Sammlung + neue Aufgabe öffnen, damit der Editor lang genug ist.
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.call("_on_new_task_pressed")
	await process_frame
	await create_timer(0.2).timeout

	var task_editor := generator.get("_task_editor") as Control
	if task_editor == null or not task_editor.visible:
		_fail(["Der Aufgaben-Editor ist nicht sichtbar."])
		return
	var content := task_editor.get_parent()
	if content == null:
		_fail(["Der Scroll-Inhalt des Editors fehlt."])
		return
	var scroll := content.get_parent() as ScrollContainer
	if scroll == null:
		_fail(["Der Scrollbereich des Editors fehlt."])
		return
	if not scroll is TouchScrollContainer:
		errors.append("Der Editor nutzt keinen TouchScrollContainer.")
	if task_editor.mouse_filter != Control.MOUSE_FILTER_PASS:
		errors.append("Der Editor-Hintergrund blockiert Touch-Scroll (%d)." % task_editor.mouse_filter)

	var add_task := _find_button(generator, "+ Neue Aufgabe")
	if add_task == null:
		errors.append("Button „+ Neue Aufgabe“ fehlt.")
	else:
		scroll.ensure_control_visible(add_task)
		await process_frame
		var bar := scroll.get_v_scroll_bar()
		if bar.max_value <= bar.page:
			errors.append("Der Editor hat keinen scrollbaren Inhalt.")
		else:
			var start := add_task.get_global_rect().get_center()
			var before := scroll.scroll_vertical
			await _drag(start, Vector2(0, -180))
			if scroll.scroll_vertical <= before:
				errors.append("Scrollen vom Formular aus funktioniert nicht (%d -> %d)." % [before, scroll.scroll_vertical])

	generator.queue_free()
	if errors.is_empty():
		print("check_task_generator_scroll: OK (Formular, Buttons und Touch-Scroll)")
		quit(0)
		return
	_fail(errors)


func _find_button(node: Node, text: String) -> Button:
	if node is Button and str((node as Button).text) == text:
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _drag(start: Vector2, delta: Vector2) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = start
	touch.pressed = true
	Input.parse_input_event(touch)
	await process_frame
	for step in range(1, 9):
		var drag := InputEventScreenDrag.new()
		drag.index = 0
		drag.position = start + delta * (float(step) / 8.0)
		drag.relative = delta / 8.0
		Input.parse_input_event(drag)
		await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = start + delta
	release.pressed = false
	Input.parse_input_event(release)
	await process_frame
	await create_timer(0.2).timeout


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_task_generator_scroll: " + message)
	quit(1)
