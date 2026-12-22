extends SceneTree

# Prüft, dass das Sticker-Album mit dem Finger scrollt, auch wenn die Geste
# auf einer Sticker-Karte beginnt, und dass Tippen weiterhin einen Sticker
# als angesehen markiert.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-sticker-scroll godot --headless --path . \
#     --script res://tools/check_sticker_scroll.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var save: Node = root.get_node_or_null("/root/SaveManager")
	var reward: Node = root.get_node_or_null("/root/RewardManager")
	if save == null or reward == null:
		_fail(["SaveManager oder RewardManager fehlt."])
		return
	save.reset_data()
	save.complete_profile_setup("Lena", "girl", 0)
	await process_frame

	var catalog: Array = reward.call("get_catalog")
	if catalog.is_empty():
		_fail(["Sticker-Katalog ist leer."])
		return
	var entry: Dictionary = (catalog[0] as Dictionary).duplicate(true)
	var sticker_id := str(entry.get("id", ""))
	var earned_sticker := {
		"kind": str(entry.get("kind", "")),
		"title": str(entry.get("title", "")),
		"date": int(Time.get_unix_time_from_system()),
		"seen": false
	}
	save.set_root("stickers", {sticker_id: earned_sticker})
	# Wochenauftrag ruhig halten, damit das Album nicht zusätzlich wächst.
	save.set_root("weekly_quest", {"week": int(Time.get_unix_time_from_system() / 604800), "sections": 0, "rewarded": true})

	var packed := load("res://src/core_ui/StickerAlbum.tscn") as PackedScene
	if packed == null:
		_fail(["StickerAlbum.tscn lädt nicht."])
		return
	var album := packed.instantiate() as Control
	if album == null:
		_fail(["StickerAlbum konnte nicht instanziiert werden."])
		return
	root.add_child(album)
	await process_frame
	await process_frame
	await create_timer(0.2).timeout

	var errors: Array[String] = []
	var scroll := album.get_node_or_null("Center/Card/VBox/Scroll") as ScrollContainer
	if scroll == null:
		_fail(["Scrollbereich des Sticker-Albums fehlt."])
		return
	if not scroll is TouchScrollContainer:
		errors.append("Das Sticker-Album nutzt keinen TouchScrollContainer.")
	if scroll.scroll_deadzone < 8:
		errors.append("scroll_deadzone ist zu klein: %d" % scroll.scroll_deadzone)
	var bar := scroll.get_v_scroll_bar()
	if bar.max_value <= bar.page:
		errors.append("Das Sticker-Album hat keinen scrollbaren Inhalt.")
	else:
		scroll.scroll_vertical = 0
		await process_frame
		await create_timer(0.1).timeout
		var active := _first_card_button(scroll, false)
		var locked := _first_card_button(scroll, true)
		if active == null:
			errors.append("Keine sichtbare freigeschaltete Sticker-Karte gefunden.")
		elif active.mouse_filter != Control.MOUSE_FILTER_PASS:
			errors.append("Aktive Sticker-Karte blockiert Touch-Scroll (mouse_filter=%d)." % active.mouse_filter)
		if locked == null:
			errors.append("Keine sichtbare gesperrte Sticker-Karte gefunden.")
		elif locked.mouse_filter != Control.MOUSE_FILTER_PASS:
			errors.append("Gesperrte Sticker-Karte blockiert Touch-Scroll (mouse_filter=%d)." % locked.mouse_filter)

		if locked != null:
			scroll.scroll_vertical = 0
			await process_frame
			var before_locked := scroll.scroll_vertical
			await _drag(locked.get_global_rect().get_center(), Vector2(0, -140))
			if scroll.scroll_vertical <= before_locked:
				errors.append("Scrollen von einer gesperrten Sticker-Karte aus funktioniert nicht (%d -> %d)." % [before_locked, scroll.scroll_vertical])

		if active != null:
			scroll.scroll_vertical = 0
			await process_frame
			await create_timer(0.1).timeout
			var before_active := scroll.scroll_vertical
			await _drag(active.get_global_rect().get_center(), Vector2(0, -140))
			if scroll.scroll_vertical <= before_active:
				errors.append("Scrollen von einer aktiven Sticker-Karte aus funktioniert nicht (%d -> %d)." % [before_active, scroll.scroll_vertical])
			var stored: Dictionary = save.get_root("stickers", {})
			var stored_entry: Dictionary = stored.get(sticker_id, {}) as Dictionary
			if bool(stored_entry.get("seen", false)):
				errors.append("Drag löst ungewollt einen Sticker-Klick aus.")

			scroll.scroll_vertical = 0
			await process_frame
			await create_timer(0.1).timeout
			var tap_target := _first_card_button(scroll, false)
			if tap_target == null:
				errors.append("Aktive Sticker-Karte nach dem Scrollen nicht auffindbar.")
			else:
				await _tap(tap_target.get_global_rect().get_center())
				await process_frame
				await process_frame
				stored = save.get_root("stickers", {})
				stored_entry = stored.get(sticker_id, {}) as Dictionary
				if not bool(stored_entry.get("seen", false)):
					errors.append("Sticker-Karte reagiert nicht auf einen normalen Tap.")

	album.queue_free()
	await process_frame
	if errors.is_empty():
		print("check_sticker_scroll: OK (Sticker-Karten, Tap und Touch-Scroll)")
		quit(0)
		return
	_fail(errors)


func _first_card_button(scroll: ScrollContainer, want_disabled: bool) -> Button:
	var area := scroll.get_global_rect()
	for button in _collect_buttons(scroll):
		if button.disabled != want_disabled or not button.is_visible_in_tree():
			continue
		var rect := button.get_global_rect()
		if rect.size.x <= 0.0 or rect.size.y <= 0.0:
			continue
		if area.has_point(rect.get_center()):
			return button
	return null


func _collect_buttons(node: Node) -> Array[Button]:
	var result: Array[Button] = []
	if node is Button:
		result.append(node as Button)
	for child in node.get_children():
		result.append_array(_collect_buttons(child))
	return result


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
		printerr("check_sticker_scroll: " + message)
	quit(1)
