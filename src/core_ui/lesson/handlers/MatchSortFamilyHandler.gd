class_name MatchSortFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: match_pairs, memory, sort_bins, size_tap, scene_tap

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"match_pairs", "memory":
			shell._build_match_pairs()
		"sort_bins":
			shell._build_sort_bins()
		"size_tap":
			shell._build_size_tap()
		"scene_tap":
			shell._build_scene_tap()


func _build_match_pairs() -> void:
	shell._match_generation += 1
	shell._match_cards.clear()
	shell._match_selected.clear()
	shell._match_busy = false
	shell._match_memory = str(shell._task.get("type", "")).to_lower() == "memory"
	var pairs: Array = shell._task.get("pairs", [])
	if pairs.is_empty():
		return
	var box = shell._new_box(0.0)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cards_total = pairs.size() * 2
	var compact = shell.get_viewport_rect().size.y < 620.0 or shell.get_viewport_rect().size.x < 1120.0
	var card_size = Vector2(132, 110) if compact else Vector2(148, 122)
	if shell._match_memory:
		# Memory-Karten zeigen nur ein Bild oder nur ein Wort – da darf die
		# Kachel etwas groesser sein, damit die Bilder gut sichtbar sind.
		card_size = Vector2(140, 116) if compact else Vector2(156, 132)
	var grid = GridContainer.new()
	grid.columns = 3 if cards_total <= 6 else 4
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8 if compact else 10)
	grid.add_theme_constant_override("v_separation", 8 if compact else 10)
	box.add_child(grid)
	var answer_parts: Array[String] = []
	var cards: Array[Dictionary] = []
	for index in pairs.size():
		var pair: Dictionary = pairs[index]
		var left: Dictionary = pair.get("left", {})
		var right: Dictionary = pair.get("right", {})
		answer_parts.append("%s:%s" % [str(left.get("value", "")), str(right.get("value", ""))])
		cards.append({"index": index, "side": "left", "data": left})
		cards.append({"index": index, "side": "right", "data": right})
	cards.shuffle()
	for card in cards:
		shell._add_match_card(grid, int(card.get("index", 0)), str(card.get("side", "left")), card.get("data", {}), card_size)
	answer_parts.sort()
	shell._match_answer = "|".join(answer_parts)
	shell._add_centered(box)


func _add_match_card(grid: GridContainer, pair_index: int, side: String, data: Dictionary, card_size: Vector2 = Vector2(148, 122)) -> void:
	var value = str(data.get("value", data.get("label", "")))
	var label = str(data.get("label", value))
	var texture = shell._choice_image(data)
	var image_only = texture != null and label.strip_edges().is_empty()
	var accessible_label = label.strip_edges()
	if accessible_label.is_empty() and texture != null:
		# Bei reinen Bildkarten gibt es keinen sichtbaren Text. Für Tooltip und
		# Screenreader leiten wir deshalb einen lesbaren Namen aus dem Bildpfad ab.
		var image_path = str(data.get("image", data.get("path", "")))
		accessible_label = image_path.get_file().get_basename().replace("_", " ").capitalize()
	var face_pad = 5.0 if image_only else 8.0
	var button = Button.new()
	button.custom_minimum_size = card_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Im Memory-Spiel liegt die Karte verdeckt. Ein konkreter Tooltip würde die
	# Lösung verraten; beim Aufdecken wird der Name in shell._reveal_match_card gesetzt.
	var exposed_label = "Memory-Karte" if shell._match_memory else accessible_label
	button.tooltip_text = exposed_label
	button.accessibility_name = exposed_label
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 18)
	var face = VBoxContainer.new()
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_left = face_pad
	face.offset_top = face_pad
	face.offset_right = -face_pad
	face.offset_bottom = -face_pad
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(face)
	if texture != null:
		var image = TextureRect.new()
		image.texture = texture
		FillTheme.apply_icon_filter(image, texture)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if image_only:
			image.custom_minimum_size = Vector2(48, 48)
			image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			image.size_flags_vertical = Control.SIZE_EXPAND_FILL
			# Die Bild-Assets sind 96x96 Pixel. In der groesseren Memory-Kachel
			# werden sie hochskaliert, daher linear filtern statt harter Pixelkanten.
			image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		else:
			image.custom_minimum_size = Vector2(60, 48)
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face.add_child(image)
	var label_node = Label.new()
	label_node.text = label
	label_node.visible = not label.strip_edges().is_empty()
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_node.max_lines_visible = 2
	label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(label_node, 21 if shell._match_memory else 15, FillTheme.INK, true)
	face.add_child(label_node)
	var back = Label.new()
	back.text = "?"
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(back, 42, FillTheme.TEAL_DEEP)
	button.add_child(back)
	face.visible = not shell._match_memory
	back.visible = shell._match_memory
	var card = {
		"button": button,
		"face": face,
		"back": back,
		"pair": pair_index,
		"side": side,
		"value": value,
		"label": label,
		"accessible_label": accessible_label,
		"matched": false
	}
	shell._match_cards.append(card)
	button.pressed.connect(shell._on_match_card_pressed.bind(shell._match_cards.size() - 1))
	shell._action_buttons.append(button)
	grid.add_child(button)


func _on_match_card_pressed(index: int) -> void:
	if shell._input_locked or shell._match_busy or index < 0 or index >= shell._match_cards.size():
		return
	var card: Dictionary = shell._match_cards[index]
	if bool(card.get("matched", false)) or shell._match_selected.has(card):
		return
	shell._reveal_match_card(card)
	shell._set_match_card_selected(card, true)
	shell._match_selected.append(card)
	TTSManager.speak(str(card.get("label", card.get("value", ""))), shell._choice_language())
	if shell._match_selected.size() < 2:
		return
	var first: Dictionary = shell._match_selected[0]
	var second: Dictionary = shell._match_selected[1]
	var same_pair = int(first.get("pair", -1)) == int(second.get("pair", -2))
	var different_side = str(first.get("side", "")) != str(second.get("side", ""))
	if same_pair and different_side:
		first["matched"] = true
		second["matched"] = true
		for matched_card in [first, second]:
			var matched_button = matched_card.get("button") as Button
			matched_button.disabled = true
			FillTheme.apply_button_skin(matched_button, Color("#DFF3E2"), FillTheme.TEAL_DEEP, 18)
		shell._match_selected.clear()
		SFXManager.play_success()
		var all_matched = true
		for entry in shell._match_cards:
			if not bool(entry.get("matched", false)):
				all_matched = false
				break
		if all_matched:
			shell._submit_answer(shell._match_answer)
		return
	SFXManager.play_error()
	shell._match_busy = true
	var generation = shell._match_generation
	await shell.get_tree().create_timer(0.65).timeout
	if generation != shell._match_generation or not shell.is_inside_tree():
		return
	for entry in shell._match_selected:
		shell._set_match_card_selected(entry, false)
		shell._hide_match_card(entry)
	shell._match_selected.clear()
	shell._match_busy = false


func _set_match_card_selected(card: Dictionary, selected: bool) -> void:
	var button = card.get("button") as Button
	if not is_instance_valid(button) or button.disabled:
		return
	FillTheme.apply_button_skin(button, FillTheme.YELLOW if selected else FillTheme.WHITE, FillTheme.TEAL_DEEP if selected else FillTheme.INK, 18)


func _reveal_match_card(card: Dictionary) -> void:
	if shell._match_memory:
		(card.get("face") as Control).visible = true
		(card.get("back") as Control).visible = false
		var button = card.get("button") as Button
		if is_instance_valid(button):
			var label = str(card.get("accessible_label", "Memory-Karte"))
			button.tooltip_text = label
			button.accessibility_name = label


func _hide_match_card(card: Dictionary) -> void:
	if shell._match_memory:
		(card.get("face") as Control).visible = false
		(card.get("back") as Control).visible = true
		var button = card.get("button") as Button
		if is_instance_valid(button):
			button.tooltip_text = "Memory-Karte"
			button.accessibility_name = "Memory-Karte"


func _build_sort_bins() -> void:
	shell._sort_bins.clear()
	shell._sort_tiles.clear()
	shell._sort_selected = -1
	var bins: Array = shell._task.get("bins", [])
	var tiles: Array = shell._task.get("tiles", [])
	if bins.is_empty() or tiles.is_empty():
		return
	if bool(shell._task.get("shuffle", true)) and tiles.size() > 1:
		tiles = tiles.duplicate()
		tiles.shuffle()
	var box = shell._new_box(760.0)
	box.add_theme_constant_override("separation", 6)
	var has_images = false
	for tile_data in tiles:
		if tile_data is Dictionary and not str(tile_data.get("image", "")).is_empty():
			has_images = true
			break
	var hint = Label.new()
	hint.text = "Tippe ein Bild und dann den passenden Korb." if has_images else "Tippe ein Wort und dann den passenden Korb."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(hint, 13, FillTheme.MUTED, true)
	box.add_child(hint)
	var hint_continue = Label.new()
	hint_continue.text = "Erst alle einsortieren, dann „Prüfen“."
	hint_continue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_continue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint_continue, 12, FillTheme.MUTED, false)
	box.add_child(hint_continue)
	var bins_row = HBoxContainer.new()
	bins_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bins_row.add_theme_constant_override("separation", 6)
	box.add_child(bins_row)
	for bin_data in bins:
		if not (bin_data is Dictionary):
			continue
		var bin_id = str(bin_data.get("id", ""))
		var bin_label = str(bin_data.get("label", bin_id))
		var bin_panel = PanelContainer.new()
		bin_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bin_style = FillTheme.rounded_style(Color(1, 1, 1, 0.72), 18, 8, 6)
		bin_style.border_color = Color(0.85, 0.91, 0.93, 1)
		bin_style.border_width_left = 2
		bin_style.border_width_right = 2
		bin_style.border_width_top = 2
		bin_style.border_width_bottom = 2
		bin_panel.add_theme_stylebox_override("panel", bin_style)
		var bin_box = VBoxContainer.new()
		bin_box.add_theme_constant_override("separation", 4)
		bin_panel.add_child(bin_box)
		var title = Button.new()
		title.text = bin_label
		title.custom_minimum_size = Vector2(160, 36)
		title.focus_mode = Control.FOCUS_ALL
		title.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(title, FillTheme.TEAL_DEEP, FillTheme.WHITE, 14)
		FillTheme.style_button_text(title, 16, FillTheme.WHITE)
		title.pressed.connect(shell._on_sort_bin_pressed.bind(bin_id))
		shell._action_buttons.append(title)
		bin_box.add_child(title)
		var flow = HFlowContainer.new()
		flow.custom_minimum_size = Vector2(160, 48)
		flow.add_theme_constant_override("h_separation", 5)
		flow.add_theme_constant_override("v_separation", 5)
		bin_box.add_child(flow)
		bins_row.add_child(bin_panel)
		shell._sort_bins.append({"id": bin_id, "label": bin_label, "flow": flow, "title": title})
	var tray = HFlowContainer.new()
	tray.custom_minimum_size = Vector2(0, 0)
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.add_theme_constant_override("h_separation", 6)
	tray.add_theme_constant_override("v_separation", 5)
	box.add_child(tray)
	for tile_data in tiles:
		if not (tile_data is Dictionary):
			continue
		var value = str(tile_data.get("value", ""))
		var label = str(tile_data.get("label", value))
		var texture = shell._choice_image(tile_data)
		var tile_size = Vector2(96, 96) if texture != null else Vector2(108, 42)
		var button = shell._make_tile_button(value, label, texture, tile_size)
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(shell._on_sort_tile_pressed.bind(shell._sort_tiles.size()))
		shell._action_buttons.append(button)
		tray.add_child(button)
		shell._sort_tiles.append({
			"value": value, "label": label, "image": texture,
			"bin": str(tile_data.get("bin", "")),
			"button": button, "placed": "", "placed_button": null
		})
	shell._confirm_button = shell._make_confirm_button()
	shell._confirm_button.custom_minimum_size = Vector2(460, 48)
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(confirm_wrap)
	shell._add_centered(box)


func _on_sort_tile_pressed(index: int) -> void:
	if shell._input_locked or index < 0 or index >= shell._sort_tiles.size():
		return
	var tile: Dictionary = shell._sort_tiles[index]
	if not (tile.get("button") as Button).visible:
		return
	SFXManager.play_click()
	TTSManager.speak(str(tile.get("label", tile.get("value", ""))), shell._choice_language())
	shell._sort_selected = index
	for i in shell._sort_tiles.size():
		var entry: Dictionary = shell._sort_tiles[i]
		shell._highlight_tile(entry.get("button") as Button, i == index)


func _on_sort_bin_pressed(bin_id: String) -> void:
	if shell._input_locked or shell._sort_selected < 0 or shell._sort_selected >= shell._sort_tiles.size():
		return
	var tile: Dictionary = shell._sort_tiles[shell._sort_selected]
	var button = tile.get("button") as Button
	if not button.visible:
		return
	var flow: HFlowContainer = null
	for bin_entry in shell._sort_bins:
		if str(bin_entry.get("id", "")) == bin_id:
			flow = bin_entry.get("flow") as HFlowContainer
			break
	if flow == null:
		return
	SFXManager.play_click()
	button.visible = false
	tile["placed"] = bin_id
	var placed = Button.new()
	placed.text = str(tile.get("label", tile.get("value", "")))
	placed.custom_minimum_size = Vector2(96, 30)
	placed.focus_mode = Control.FOCUS_ALL
	placed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(placed, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(placed, 12, FillTheme.INK)
	var tile_index = shell._sort_selected
	placed.pressed.connect(shell._on_sort_placed_pressed.bind(tile_index))
	shell._action_buttons.append(placed)
	flow.add_child(placed)
	tile["placed_button"] = placed
	shell._sort_selected = -1
	shell._update_sort_answer()
	shell.call_deferred("_sync_input_host_height")


func _on_sort_placed_pressed(index: int) -> void:
	if shell._input_locked or index < 0 or index >= shell._sort_tiles.size():
		return
	var tile: Dictionary = shell._sort_tiles[index]
	var placed = tile.get("placed_button") as Button
	if is_instance_valid(placed):
		placed.queue_free()
	tile["placed_button"] = null
	tile["placed"] = ""
	(tile.get("button") as Button).visible = true
	shell._highlight_tile(tile.get("button") as Button, false)
	SFXManager.play_click()
	shell._update_sort_answer()
	shell.call_deferred("_sync_input_host_height")


func _update_sort_answer() -> void:
	var placed_count = 0
	for tile in shell._sort_tiles:
		if not str(tile.get("placed", "")).is_empty():
			placed_count += 1
	if placed_count < shell._sort_tiles.size():
		shell._selected_value = ""
		if shell._confirm_button != null:
			shell._confirm_button.disabled = true
		return
	var parts: Array[String] = []
	for bin_entry in shell._sort_bins:
		var bin_id = str(bin_entry.get("id", ""))
		var values: Array[String] = []
		for tile in shell._sort_tiles:
			if str(tile.get("placed", "")) == bin_id:
				values.append(str(tile.get("value", "")))
		parts.append("%s:%s" % [bin_id, ",".join(values)])
	shell._selected_value = "|".join(parts)
	if shell._confirm_button != null:
		shell._confirm_button.disabled = false


func _build_size_tap() -> void:
	var raw_items: Variant = shell._task.get("items", [])
	if not (raw_items is Array) or (raw_items as Array).is_empty():
		shell._build_choice(shell._get_choices(), false)
		return
	var shape = str(shell._task.get("shape", "dot")).to_lower()
	var board = SizeTapBoard.new()
	board.name = "SizeTapBoard"
	board.shape = shape
	board.color_name = str(shell._task.get("color", "teal")).to_lower()
	board.image_path = str(shell._task.get("image", "")).strip_edges()
	board.custom_minimum_size = Vector2(620, 360)
	board.size = Vector2(620, 360)
	for raw_item in (raw_items as Array):
		if not (raw_item is Dictionary):
			continue
		var item = raw_item as Dictionary
		var item_id = str(item.get("id", "")).strip_edges()
		if item_id.is_empty():
			continue
		board.items.append(item)
		var hit = shell._size_tap_hit_rect(item, shape)
		var button = Button.new()
		button.text = ""
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.accessibility_name = "Form"
		button.set_meta("item_id", item_id)
		button.position = hit.position
		button.size = hit.size
		button.custom_minimum_size = hit.size
		button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		var hover = FillTheme.rounded_style(Color(0.05, 0.55, 0.60, 0.10), 18, 0, 0)
		hover.border_color = Color(0.05, 0.55, 0.60, 0.32)
		hover.border_width_left = 2
		hover.border_width_right = 2
		hover.border_width_top = 2
		hover.border_width_bottom = 2
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", hover)
		button.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
		button.pressed.connect(shell._on_size_tap_item.bind(item_id))
		board.add_child(button)
		shell._action_buttons.append(button)
	shell._add_centered(board)


func _size_tap_hit_rect(item: Dictionary, shape: String) -> Rect2:
	var center = Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
	match shape:
		"bar":
			var bar_width = maxf(float(item.get("w", 200.0)), 24.0)
			var bar_height = maxf(float(item.get("h", 10.0)), 52.0)
			return Rect2(center - Vector2(bar_width * 0.5, bar_height * 0.5), Vector2(bar_width, bar_height))
		"ring":
			var ring_radius = float(item.get("r", 32.0))
			var ring_thickness = float(item.get("t", 8.0))
			var ring_side = (ring_radius + ring_thickness * 0.5) * 2.0 + 16.0
			return Rect2(center - Vector2(ring_side * 0.5, ring_side * 0.5), Vector2(ring_side, ring_side))
		"image":
			var image_side = maxf(float(item.get("size", 48.0)), 56.0) + 12.0
			return Rect2(center - Vector2(image_side * 0.5, image_side * 0.5), Vector2(image_side, image_side))
		_:
			var dot_radius = maxf(float(item.get("size", 12.0)), 28.0) + 6.0
			return Rect2(center - Vector2(dot_radius, dot_radius), Vector2(dot_radius * 2.0, dot_radius * 2.0))


func _on_size_tap_item(item_id: String) -> void:
	if shell._input_locked:
		return
	SFXManager.play_click()
	shell._submit_answer(item_id)


func _build_scene_tap() -> void:
	var items: Array = shell._task.get("items", [])
	if not items.is_empty():
		var grid = GridContainer.new()
		grid.columns = clampi(items.size(), 2, 3)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.add_theme_constant_override("h_separation", 14)
		grid.add_theme_constant_override("v_separation", 14)
		for item in items:
			if not (item is Dictionary):
				continue
			var value = str(item.get("id", item.get("value", "")))
			var label = str(item.get("label", value))
			var texture = shell._choice_image(item)
			var button = shell._make_image_button(texture, label)
			button.custom_minimum_size = Vector2(170, 150)
			button.set_meta("value", value)
			button.pressed.connect(shell._on_scene_item_pressed.bind(value))
			shell._action_buttons.append(button)
			grid.add_child(button)
		shell._add_centered(grid)
		return
	var scene_path = str(shell._task.get("scene_image", "")).strip_edges()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		shell._build_choice(shell._get_choices(), false)
		return
	var texture = load(scene_path) as Texture2D
	var frame = Control.new()
	# Hotspot-Rechtecke sind auf die Bühne 720×400 normiert. Das Bild muss
	# dieselbe Fläche exakt ausfüllen, damit Trefferflächen und Bild deckungsgleich
	# bleiben (nicht zentriert mit Letterbox).
	frame.custom_minimum_size = Vector2(720, 400)
	frame.clip_contents = true
	var background = TextureRect.new()
	background.texture = texture
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(background)
	var hotspots: Array = shell._task.get("hotspots", [])
	for spot in hotspots:
		if not (spot is Dictionary):
			continue
		var rect: Array = spot.get("rect", [0, 0, 0.1, 0.1])
		if rect.size() < 4:
			continue
		var hit = Button.new()
		hit.text = ""
		hit.focus_mode = Control.FOCUS_ALL
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.position = Vector2(float(rect[0]) * 720.0, float(rect[1]) * 400.0)
		hit.size = Vector2(float(rect[2]) * 720.0, float(rect[3]) * 400.0)
		hit.tooltip_text = str(spot.get("label", ""))
		var normal = FillTheme.rounded_style(Color(1, 1, 1, 0.04), 14, 0, 0)
		normal.border_color = Color(1, 1, 1, 0.45)
		normal.border_width_left = 2
		normal.border_width_right = 2
		normal.border_width_top = 2
		normal.border_width_bottom = 2
		var hover = normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color(1, 1, 1, 0.18)
		hit.add_theme_stylebox_override("normal", normal)
		hit.add_theme_stylebox_override("hover", hover)
		hit.add_theme_stylebox_override("pressed", hover)
		hit.add_theme_stylebox_override("focus", FillTheme.focus_style(14))
		var value = str(spot.get("id", ""))
		hit.pressed.connect(shell._on_scene_item_pressed.bind(value))
		shell._action_buttons.append(hit)
		frame.add_child(hit)
	shell._add_centered(frame)


func _on_scene_item_pressed(value: String) -> void:
	if shell._input_locked:
		return
	SFXManager.play_click()
	shell._submit_answer(value)
