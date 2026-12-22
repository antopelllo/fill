class_name DragOrderFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: drag, drag_count, order, number_line

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	match type_id:
		"drag":
			shell._build_drag(shell._get_choices())
		"drag_count":
			shell._build_drag_count()
		"order":
			shell._build_order()
		"number_line":
			shell._build_number_line()


func _build_drag(options: Array) -> void:
	shell._add_centered(shell._make_drag_box(options))


func _make_drag_box(options: Array) -> VBoxContainer:
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 12)
	var spoken_target = shell._spoken_target()
	if not spoken_target.is_empty():
		var audio_label = shell._spoken_button_label(spoken_target)
		var audio_button = shell._make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = shell.SPEAKER_ICON
		FillTheme.apply_icon_filter(audio_button, shell.SPEAKER_ICON)
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(shell._play_task_audio)
		shell._action_buttons.append(audio_button)
		box.add_child(audio_button)
	var zone = DropZone.new()
	box.add_child(zone)
	zone.custom_minimum_size = Vector2(560, 84)
	zone.dropped.connect(shell._on_dropped)
	shell._drop_zone = zone
	var tray_wrap = CenterContainer.new()
	var tray = HBoxContainer.new()
	tray.add_theme_constant_override("separation", 12)
	tray_wrap.add_child(tray)
	box.add_child(tray_wrap)
	for option in options:
		var tile = DragTile.new()
		tray.add_child(tile)
		var value_text = shell._choice_value(option)
		tile.setup(value_text, shell._choice_label(option), shell._choice_image(option))
		tile.preview_requested.connect(shell._on_drag_preview)
		tile.pressed.connect(shell._on_drag_tile_pressed.bind(value_text))
		shell._action_buttons.append(tile)
	shell._confirm_button = shell._make_confirm_button()
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(confirm_wrap)
	return box


func _build_drag_count() -> void:
	var icon_path = str(shell._task.get("item_image", "res://assets/ui/icon_lemon.png"))
	var texture: Texture2D = null
	if ResourceLoader.exists(icon_path):
		texture = load(icon_path) as Texture2D
	if texture == null:
		texture = load("res://assets/ui/icon_lemon.png") as Texture2D
	var item_label = str(shell._task.get("item_label", "Zitrone"))
	var item_plural = str(shell._task.get("item_plural", item_label))
	var container_label = str(shell._task.get("container_label", "Korb"))
	var available = clampi(int(shell._task.get("available", 5)), 1, 8)
	var box = VBoxContainer.new()
	box.custom_minimum_size = Vector2(620, 0)
	box.add_theme_constant_override("separation", 10)
	var zone = DropZone.new()
	zone.setup_count_mode(texture, available, item_plural, container_label)
	zone.dropped.connect(shell._on_dropped)
	zone.custom_minimum_size = Vector2(560, 132)
	box.add_child(zone)
	shell._drop_zone = zone
	var tray_wrap = CenterContainer.new()
	var tray = HBoxContainer.new()
	tray.add_theme_constant_override("separation", 8)
	tray_wrap.add_child(tray)
	box.add_child(tray_wrap)
	for _index in available:
		var tile = DragTile.new()
		tray.add_child(tile)
		tile.setup(item_label, item_label, texture)
		tile.custom_minimum_size = Vector2(82, 82)
		tile.preview_requested.connect(shell._on_drag_preview)
		tile.pressed.connect(shell._on_count_tile_pressed)
		shell._action_buttons.append(tile)
	shell._confirm_button = shell._make_confirm_button()
	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var clear_button = Button.new()
	clear_button.text = "Leeren"
	clear_button.custom_minimum_size = Vector2(150, 52)
	clear_button.focus_mode = Control.FOCUS_ALL
	clear_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(clear_button, FillTheme.NEUTRAL_BG, FillTheme.INK, 18)
	FillTheme.style_button_text(clear_button, 18, FillTheme.INK)
	clear_button.pressed.connect(shell._on_clear_count_pressed)
	actions.add_child(clear_button)
	actions.add_child(shell._confirm_button)
	shell._action_buttons.append(clear_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(actions)
	shell._add_centered(box)


func _build_order() -> void:
	var raw_tiles: Variant = shell._task.get("tiles", [])
	if not (raw_tiles is Array):
		return
	var values: Array[String] = []
	for raw_tile in raw_tiles:
		values.append(str(raw_tile))
	if values.size() > 6:
		values.resize(6)
	if values.is_empty():
		return
	values.shuffle()
	var box = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	var slot_row = HFlowContainer.new()
	slot_row.alignment = FlowContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("h_separation", 8)
	slot_row.add_theme_constant_override("v_separation", 8)
	box.add_child(slot_row)
	for index in values.size():
		var slot = DropZone.new()
		slot.setup_order_slot()
		slot.slot_activated.connect(shell._on_order_slot_activated.bind(index))
		slot.dropped.connect(shell._on_order_slot_dropped.bind(index))
		slot_row.add_child(slot)
		shell._order_slots.append(slot)
		shell._order_slot_values.append("")
		shell._order_slot_tiles.append(-1)
	var tray = HFlowContainer.new()
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.add_theme_constant_override("h_separation", 8)
	tray.add_theme_constant_override("v_separation", 8)
	box.add_child(tray)
	for index in values.size():
		var tile = DragTile.new()
		tray.add_child(tile)
		tile.setup(values[index], values[index], null)
		tile.custom_minimum_size = Vector2(120, 56)
		tile.add_theme_font_size_override("font_size", 18)
		tile.preview_requested.connect(shell._on_order_preview)
		tile.pressed.connect(shell._on_order_tile_pressed.bind(index))
		shell._order_tiles.append(tile)
		shell._action_buttons.append(tile)
	shell._confirm_button = shell._make_confirm_button()
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(confirm_wrap)
	shell._add_centered(box)


func _on_order_tile_pressed(tile_index: int) -> void:
	if shell._input_locked or tile_index < 0 or tile_index >= shell._order_tiles.size():
		return
	if not shell._order_tiles[tile_index].visible:
		return
	var slot_index = shell._first_empty_order_slot()
	if slot_index < 0:
		SFXManager.play_error()
		return
	shell._place_order_tile(tile_index, slot_index)


func _on_order_slot_activated(slot_index: int) -> void:
	if shell._input_locked or slot_index < 0 or slot_index >= shell._order_slots.size():
		return
	var tile_index = shell._order_slot_tiles[slot_index]
	if tile_index < 0:
		return
	shell._order_slot_values[slot_index] = ""
	shell._order_slot_tiles[slot_index] = -1
	var slot = shell._order_slots[slot_index]
	slot.clear_value()
	slot.set_drop_enabled(true)
	if tile_index < shell._order_tiles.size():
		shell._order_tiles[tile_index].visible = true
	SFXManager.play_click()
	shell._update_order_answer()


func _on_order_slot_dropped(value: String, slot_index: int) -> void:
	if shell._input_locked or slot_index < 0 or slot_index >= shell._order_slots.size():
		return
	if not shell._order_slot_values[slot_index].is_empty():
		return
	var tile_index = shell._find_unused_order_tile(value)
	if tile_index < 0:
		var slot = shell._order_slots[slot_index]
		slot.clear_value()
		slot.set_drop_enabled(true)
		return
	shell._place_order_tile(tile_index, slot_index)


func _on_order_preview(value: String) -> void:
	if not shell._input_locked:
		TTSManager.speak(value, shell._choice_language())


func _place_order_tile(tile_index: int, slot_index: int) -> void:
	if tile_index < 0 or tile_index >= shell._order_tiles.size():
		return
	if slot_index < 0 or slot_index >= shell._order_slots.size():
		return
	if not shell._order_slot_values[slot_index].is_empty():
		return
	var tile = shell._order_tiles[tile_index]
	if not tile.visible:
		return
	var value = str(tile.value)
	shell._order_slot_values[slot_index] = value
	shell._order_slot_tiles[slot_index] = tile_index
	tile.visible = false
	var slot = shell._order_slots[slot_index]
	slot.set_value(value)
	slot.set_drop_enabled(false)
	SFXManager.play_click()
	shell._update_order_answer()


func _find_unused_order_tile(value: String) -> int:
	for index in shell._order_tiles.size():
		var tile = shell._order_tiles[index]
		if tile.visible and str(tile.value) == value:
			return index
	return -1


func _first_empty_order_slot() -> int:
	for index in shell._order_slot_values.size():
		if shell._order_slot_values[index].is_empty():
			return index
	return -1


func _update_order_answer() -> void:
	var all_filled = not shell._order_slot_values.is_empty()
	var parts = PackedStringArray()
	for value in shell._order_slot_values:
		if value.is_empty():
			all_filled = false
		parts.append(value)
	if not all_filled:
		shell._selected_value = ""
		if shell._confirm_button != null:
			shell._confirm_button.disabled = true
		return
	shell._selected_value = str(shell._task.get("joiner", "")).join(parts)
	if shell._confirm_button != null:
		shell._confirm_button.disabled = false


func _build_number_line() -> void:
	var minimum = int(shell._task.get("min", 0))
	var maximum = int(shell._task.get("max", 10))
	if maximum <= minimum:
		maximum = minimum + 1
	var box = shell._new_box(700.0)
	var value_caption = Label.new()
	value_caption.text = "Aktuelle Zahl"
	value_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(value_caption, 14, FillTheme.MUTED, true)
	box.add_child(value_caption)
	shell._number_line_value_label = Label.new()
	shell._number_line_value_label.text = str(minimum)
	shell._number_line_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(shell._number_line_value_label, 44, FillTheme.TEAL_DEEP)
	box.add_child(shell._number_line_value_label)
	var line = HSlider.new()
	line.min_value = minimum
	line.max_value = maximum
	line.step = 1
	line.value = minimum
	line.custom_minimum_size = Vector2(620, 48)
	line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	line.accessibility_name = "Zahlenstrahl von %d bis %d" % [minimum, maximum]
	FillTheme.style_slider(line)
	shell._extra_sliders.append(line)
	box.add_child(line)
	var scale = HBoxContainer.new()
	scale.custom_minimum_size = Vector2(620, 0)
	var span = maximum - minimum
	var divisions = 4 if span % 4 == 0 else (2 if span % 2 == 0 else 1)
	for index in range(divisions + 1):
		var tick_label = Label.new()
		tick_label.text = str(minimum + int(round(float(span) * float(index) / float(divisions))))
		if index == 0:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		elif index == divisions:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tick_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		FillTheme.style_label(tick_label, 18, FillTheme.MUTED, true)
		scale.add_child(tick_label)
	box.add_child(scale)
	shell._confirm_button = shell._make_confirm_button()
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	box.add_child(confirm_wrap)
	line.value_changed.connect(shell._on_number_line_changed.bind(line))
	shell._on_number_line_changed(float(minimum), line)
	shell._add_centered(box)


func _on_number_line_changed(_value: float, line: HSlider) -> void:
	if shell._input_locked:
		return
	var current = int(round(line.value))
	shell._selected_value = str(current)
	if shell._number_line_value_label != null and is_instance_valid(shell._number_line_value_label):
		shell._number_line_value_label.text = str(current)
	if shell._confirm_button != null:
		shell._confirm_button.disabled = false
