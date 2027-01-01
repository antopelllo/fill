extends SceneTree

# Prüft das Stickerbuch: Es öffnet auf der Doppelseite mit dem neuen Sticker,
# Wischen blättert vor und zurück (auch wenn die Geste auf einem Sticker
# beginnt, ohne ihn einzukleben), Tippen klebt einen neuen Sticker ein
# (= gesehen), ein leerer Platz öffnet den Zettel mit Fortschritt, eine volle
# Seite bekommt ihren Stempel, und Pfeile, Reiter und Tastatur blättern.
# Außerdem: Jede austauschbare Grafik steht in assets/ui/stickerbook/README.md.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-sticker-book godot --headless --path . \
#     --script res://tools/check_sticker_book.gd

var _errors: Array[String] = []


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
	for trophy_art in ["res://assets/ui/stickers/weekly_trophy.png", "res://assets/ui/stickers/weekly_trophy_alt.png"]:
		if not ResourceLoader.exists(trophy_art):
			_errors.append("Wochen-Trophäen-Art fehlt: %s" % trophy_art)

	# Ein neuer Sticker in Klasse 1, damit das Buch nicht auf der Titelseite öffnet.
	var sticker_id := "set_deutsch_k1"
	var entry: Dictionary = reward.call("get_catalog_entry", sticker_id)
	if entry.is_empty():
		_fail(["Sticker %s fehlt im Katalog." % sticker_id])
		return
	save.set_root("stickers", {sticker_id: {"kind": str(entry.get("kind", "")), "title": str(entry.get("title", "")), "date": int(Time.get_unix_time_from_system()), "seen": false}})
	save.set_root("weekly_quest", {"week": int(Time.get_unix_time_from_system() / 604800), "sections": 0, "rewarded": true})

	var packed := load("res://src/core_ui/StickerAlbum.tscn") as PackedScene
	if packed == null:
		_fail(["StickerAlbum.tscn lädt nicht."])
		return
	var album := packed.instantiate() as Control
	root.add_child(album)
	album.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await _settle()

	var total: int = album.call("spread_count")
	if total < 4:
		_errors.append("Das Buch hat nur %d Doppelseiten." % total)
	var start_spread: int = album.call("spread_of_chapter", "grade", 1)
	if int(album.call("current_spread")) != start_spread:
		_errors.append("Buch öffnet auf Doppelseite %d statt auf der mit dem neuen Sticker (%d)." % [album.call("current_spread"), start_spread])

	var slot := _slot(album, sticker_id)
	if slot == null:
		_errors.append("Klebeplatz für den neuen Sticker nicht gefunden.")
	else:
		if slot.disabled or not bool(slot.get_meta("earned", false)):
			_errors.append("Gesammelter Sticker ist nicht antippbar.")
		var locked := _slot(album, "set_math_k1")
		if locked == null or bool(locked.get_meta("earned", true)):
			_errors.append("Nicht gesammelter Sticker hat keinen leeren Klebeplatz.")
		else:
			locked.pressed.emit()
			await _settle()
			if not bool(album.call("is_note_open")):
				_errors.append("Leerer Klebeplatz öffnet keinen Zettel.")
			elif album.find_child("NoteCount", true, false) == null:
				_errors.append("Zettel zeigt keinen Fortschritt (x von y Abschnitten).")
			var close := InputEventKey.new()
			close.keycode = KEY_ESCAPE
			close.pressed = true
			Input.parse_input_event(close)
			await _settle()
			if bool(album.call("is_note_open")):
				_errors.append("Escape legt den Zettel nicht weg.")
		# Wischen nach links, beginnend auf dem Sticker: weiterblättern, nicht einkleben.
		await _drag(slot.get_global_rect().get_center(), Vector2(-220, 10))
		await _settle()
		if int(album.call("current_spread")) != start_spread + 1:
			_errors.append("Wischen nach links blättert nicht weiter (%d)." % album.call("current_spread"))
		if _seen(save, sticker_id):
			_errors.append("Wischen klebt den Sticker ungewollt ein.")
		await _drag(Vector2(640, 360), Vector2(220, 0))
		await _settle()
		if int(album.call("current_spread")) != start_spread:
			_errors.append("Wischen nach rechts blättert nicht zurück (%d)." % album.call("current_spread"))
		# Tippen klebt ein.
		slot = _slot(album, sticker_id)
		if slot == null:
			_errors.append("Klebeplatz nach dem Zurückblättern nicht gefunden.")
		else:
			await _tap(slot.get_global_rect().get_center())
			await _settle()
			if not _seen(save, sticker_id):
				_errors.append("Tippen klebt den neuen Sticker nicht ein.")

	# Volle Seite: Vorschule komplett, letzter Sticker wird eingeklebt -> Stempel.
	var now := int(Time.get_unix_time_from_system())
	var full: Dictionary = save.get_root("stickers", {})
	for id in ["set_math_k0", "set_deutsch_k0", "set_sach_k0", "set_code_k0", "set_medien_k0", "grade_k0"]:
		var item: Dictionary = (reward.call("get_catalog_entry", id) as Dictionary).duplicate(true)
		item["date"] = now
		item["seen"] = id != "grade_k0"
		full[id] = item
	save.set_root("stickers", full)
	album.call("go_to_spread", 0)
	await _settle()
	album.call("_render")
	await _settle()
	var medal := _slot(album, "grade_k0")
	if medal == null:
		_errors.append("Klassen-Medaille der Vorschule nicht gefunden.")
	else:
		if album.find_child("CompleteStamp", true, false) != null:
			_errors.append("Stempel „Seite voll!“ erscheint, bevor alles eingeklebt ist.")
		medal.pressed.emit()
		await _settle()
		if album.find_child("CompleteStamp", true, false) == null:
			_errors.append("Volle Seite bekommt keinen Stempel „Seite voll!“.")
	var progress: Dictionary = reward.call("get_sticker_progress", "set_math_k1")
	if int(progress.get("total", 0)) <= 0:
		_errors.append("get_sticker_progress liefert keine Abschnittszahl.")
	var readme := FileAccess.get_file_as_string("res://assets/ui/stickerbook/README.md")
	for slot_name in StickerbookArt.SLOTS:
		var listed := readme.contains("`%s.png`" % slot_name) or (str(slot_name).begins_with("tape_") and readme.contains("`tape_1.png`")) or (str(slot_name).begins_with("page_") and readme.contains("`page_left.png`"))
		if not listed:
			_errors.append("Stickerbuch-Grafik %s fehlt in assets/ui/stickerbook/README.md." % slot_name)

	# Pfeiltaste, Weiter-Knopf, Reiter.
	album.call("go_to_spread", 0)
	await _settle()
	var next := album.get_node("Footer/NextButton") as Button
	var prev := album.get_node("Footer/PrevButton") as Button
	if not prev.disabled:
		_errors.append("Zurückblättern ist auf der ersten Doppelseite nicht gesperrt.")
	next.pressed.emit()
	await _settle()
	if int(album.call("current_spread")) != 1:
		_errors.append("Weiter-Knopf blättert nicht.")
	var key := InputEventKey.new()
	key.keycode = KEY_LEFT
	key.pressed = true
	Input.parse_input_event(key)
	await _settle()
	if int(album.call("current_spread")) != 0:
		_errors.append("Pfeiltaste links blättert nicht zurück.")
	var mastery_page := -1
	var mastery_spread: int = album.call("spread_of_chapter", "mastery")
	for child in album.get_node("Book").get_children():
		if child is Button and str(child.name).begins_with("Tab_") and int(str(child.name).substr(4)) / 2 == mastery_spread:
			mastery_page = int(str(child.name).substr(4))
			(child as Button).pressed.emit()
			break
	await _settle()
	if mastery_page < 0:
		_errors.append("Reiter für die Meister-Sticker fehlt.")
	elif int(album.call("current_spread")) != mastery_spread:
		_errors.append("Reiter springt nicht zu den Meister-Stickern.")
	album.call("go_to_spread", total - 1)
	await _settle()
	if not (album.get_node("Footer/NextButton") as Button).disabled:
		_errors.append("Weiterblättern ist auf der letzten Doppelseite nicht gesperrt.")

	album.queue_free()
	await process_frame
	if _errors.is_empty():
		print("check_sticker_book: OK (Öffnen auf neuem Sticker, Wischen, Einkleben, Zettel, Stempel, Pfeile, Reiter, Grafik-Liste)")
		quit(0)
		return
	_fail(_errors)


func _settle() -> void:
	for _i in 3:
		await process_frame
	await create_timer(0.55).timeout


func _seen(save: Node, sticker_id: String) -> bool:
	var stored: Dictionary = save.get_root("stickers", {})
	return bool((stored.get(sticker_id, {}) as Dictionary).get("seen", false))


func _slot(album: Node, sticker_id: String) -> Button:
	for button in _collect_buttons(album):
		if str(button.get_meta("sticker_id", "")) == sticker_id and button.is_visible_in_tree():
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


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_sticker_book: " + message)
	quit(1)
