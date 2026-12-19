extends SceneTree

# Prüft, dass der Elternbereich per Touch von einem Button aus scrollt
# (TouchScrollContainer + Deadzone) und dass Buttons weiterhin klickbar sind.

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var packed := load("res://src/parent_zone/ParentDashboard.tscn") as PackedScene
	if packed == null:
		_fail(["ParentDashboard.tscn lädt nicht."])
		return
	var dashboard := packed.instantiate()
	root.add_child(dashboard)
	await process_frame
	dashboard.call("show_page", 1)
	await process_frame
	await process_frame
	await create_timer(0.3).timeout

	var scroll := dashboard.get_node_or_null("RootMargin/VBox/Pages/SettingsScroll") as ScrollContainer
	if scroll == null:
		_fail(["SettingsScroll fehlt."])
		return
	var errors: Array[String] = []
	if scroll.scroll_deadzone < 8:
		errors.append("scroll_deadzone ist zu klein: %d" % scroll.scroll_deadzone)
	if scroll.get_v_scroll_bar().max_value <= scroll.get_v_scroll_bar().page:
		errors.append("SettingsScroll hat keinen scrollbaren Inhalt.")

	var button := _find_visible_button(scroll, Rect2(Vector2.ZERO, Vector2(root.size)))
	if button == null:
		errors.append("Kein sichtbarer Button im SettingsScroll.")
	else:
		if button.mouse_filter != Control.MOUSE_FILTER_PASS:
			errors.append("Button blockiert Touch-Scroll (mouse_filter=%d)." % button.mouse_filter)
		var clicks := [0]
		button.pressed.connect(func() -> void: clicks[0] += 1)
		var start := button.get_global_rect().get_center()
		await _tap(start)
		if clicks[0] != 1:
			errors.append("Button reagiert nicht auf einen normalen Tap (clicks=%d)." % clicks[0])
		var before := scroll.scroll_vertical
		await _drag(start, Vector2(0, -120))
		if scroll.scroll_vertical <= before:
			errors.append("Scrollen vom Button aus funktioniert nicht (%d -> %d)." % [before, scroll.scroll_vertical])
		if clicks[0] != 1:
			errors.append("Drag löst ungewollt einen Button-Klick aus (clicks=%d)." % clicks[0])

	# Dynamisch gebaute Barrierefreiheits-Karte: muss ebenfalls PASS bekommen.
	var reduced := dashboard.get("_reduced_button") as Button
	if reduced == null:
		errors.append("Barrierefreiheits-Button fehlt.")
	else:
		if reduced.mouse_filter != Control.MOUSE_FILTER_PASS:
			errors.append("Barrierefreiheits-Button blockiert Touch-Scroll (mouse_filter=%d)." % reduced.mouse_filter)
		scroll.ensure_control_visible(reduced)
		await process_frame
		var before_accessibility := scroll.scroll_vertical
		var access_start := reduced.get_global_rect().get_center()
		await _drag(access_start, Vector2(0, 120))
		if scroll.scroll_vertical >= before_accessibility:
			errors.append("Scrollen aus der Barrierefreiheits-Karte funktioniert nicht (%d -> %d)." % [before_accessibility, scroll.scroll_vertical])

	dashboard.queue_free()
	if errors.is_empty():
		print("check_parent_scroll: OK (Deadzone, Tap und Drag vom Button)")
		quit(0)
		return
	for message in errors:
		printerr("check_parent_scroll: " + message)
	quit(1)


func _find_visible_button(node: Node, area: Rect2) -> Button:
	for child in node.get_children():
		if child is Button and not (child is OptionButton) and (child as Button).visible:
			var button := child as Button
			if not _inside_named(button, "ChildrenCard") and area.encloses(button.get_global_rect()):
				return button
		var found := _find_visible_button(child, area)
		if found != null:
			return found
	return null


func _inside_named(node: Node, parent_name: String) -> bool:
	var current := node.get_parent()
	while current != null:
		if str(current.name) == parent_name:
			return true
		current = current.get_parent()
	return false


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


func _tap(pos: Vector2) -> void:
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.position = pos
	touch.pressed = true
	Input.parse_input_event(touch)
	await process_frame
	var release := InputEventScreenTouch.new()
	release.index = 0
	release.position = pos
	release.pressed = false
	Input.parse_input_event(release)
	await process_frame
	await create_timer(0.1).timeout


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_parent_scroll: " + message)
	quit(1)
