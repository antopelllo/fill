extends SceneTree

# Prüft, dass der Wochenreport im Elternbereich mit dem Finger scrollt,
# auch wenn die Geste auf einer Karte oder einem Button beginnt.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-report-scroll godot --headless --path . \
#     --script res://tools/check_learning_report_scroll.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var errors: Array[String] = []
	var packed := load("res://src/parent_zone/ParentDashboard.tscn") as PackedScene
	if packed == null:
		_fail(["ParentDashboard.tscn lädt nicht."])
		return
	var dashboard := packed.instantiate()
	if dashboard == null:
		_fail(["ParentDashboard konnte nicht instanziiert werden."])
		return
	root.add_child(dashboard)
	await process_frame
	await process_frame
	await create_timer(0.3).timeout

	var report := dashboard.find_child("ReportScroll", true, false)
	var scroll := report as ScrollContainer
	if scroll == null:
		_fail(["ReportScroll fehlt."])
		return
	if not scroll is TouchScrollContainer:
		errors.append("Der Wochenreport nutzt keinen TouchScrollContainer.")
	var bar := scroll.get_v_scroll_bar()
	if bar.max_value <= bar.page:
		errors.append("Der Wochenreport hat keinen scrollbaren Inhalt.")
	else:
		var content := scroll.get_child(0) as Control
		var card: Control = null
		if content != null and content.get_child_count() > 0:
			card = content.get_child(0) as Control
		if card == null:
			errors.append("Erste Report-Karte fehlt.")
		else:
			scroll.ensure_control_visible(card)
			await process_frame
			var start := card.get_global_rect().position + Vector2(8, 8)
			var before := scroll.scroll_vertical
			await _drag(start, Vector2(0, -180))
			if scroll.scroll_vertical <= before:
				errors.append("Scrollen von einer Report-Karte aus funktioniert nicht (%d -> %d)." % [before, scroll.scroll_vertical])
	dashboard.queue_free()
	if errors.is_empty():
		print("check_learning_report_scroll: OK (Wochenreport, Karten und Touch-Scroll)")
		quit(0)
		return
	_fail(errors)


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
		printerr("check_learning_report_scroll: " + message)
	quit(1)
