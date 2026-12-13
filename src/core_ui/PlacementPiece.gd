class_name PlacementPiece
extends Button

signal piece_pressed(piece_id: String)
signal preview_requested(label_text: String)
signal drag_started(piece_id: String)
signal drag_finished(piece_id: String)

var piece_id := ""
var piece_label := ""
var piece_value := ""
var piece_texture: Texture2D

var _used := false
var _enabled := true
var _selected := false
var _dragging := false
var _image: TextureRect


func setup(data: Dictionary) -> void:
	piece_id = str(data.get("id", "")).strip_edges()
	piece_label = str(data.get("label", piece_id))
	piece_value = str(data.get("value", piece_id)).strip_edges()
	if piece_value.is_empty():
		piece_value = piece_id
	piece_texture = data.get("image", null) as Texture2D
	theme = FillTheme.get_theme()
	custom_minimum_size = Vector2(90, 82)
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	tooltip_text = "%s – an die richtige Stelle ziehen." % piece_label
	accessibility_name = piece_label
	text = ""
	FillTheme.apply_button_skin(self, FillTheme.WHITE, FillTheme.INK, 14)
	_apply_border(FillTheme.INK, 2)

	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 4.0
	box.offset_top = 4.0
	box.offset_right = -4.0
	box.offset_bottom = -3.0
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 1)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)

	_image = TextureRect.new()
	_image.texture = piece_texture
	_image.custom_minimum_size = Vector2(36, 36)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_image)

	var label_node := Label.new()
	label_node.text = piece_label
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_node.custom_minimum_size = Vector2(0, 18)
	label_node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_node.max_lines_visible = 2
	label_node.clip_text = true
	label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(label_node, 10, FillTheme.INK, true)
	box.add_child(label_node)

	pressed.connect(_on_pressed)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)


func get_drag_payload() -> Dictionary:
	if not _enabled or _used:
		return {}
	return {
		"placement_piece": piece_id,
		"placement_value": piece_value,
		"label": piece_label,
		"image": piece_texture
	}


func _get_drag_data(_at_position: Vector2) -> Variant:
	var payload := get_drag_payload()
	if payload.is_empty():
		return null
	_dragging = true
	drag_started.emit(piece_id)
	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(92, 92)
	preview.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.YELLOW, 16, 8, 8))
	var image := TextureRect.new()
	image.texture = piece_texture
	image.custom_minimum_size = Vector2(72, 72)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	preview.add_child(image)
	set_drag_preview(preview)
	return payload


func set_selected(value: bool) -> void:
	_selected = value
	_refresh_style()


func is_selected() -> bool:
	return _selected


func set_used(value: bool) -> void:
	_used = value
	_refresh_style()


func is_used() -> bool:
	return _used


func set_enabled_state(enabled: bool) -> void:
	_enabled = enabled
	_refresh_style()


func _on_pressed() -> void:
	if not _enabled or _used:
		return
	piece_pressed.emit(piece_id)


func _on_button_down() -> void:
	if not _enabled or _used:
		return
	preview_requested.emit(piece_label)


func _on_button_up() -> void:
	if _dragging:
		call_deferred("_finish_drag")


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_finish_drag()


func _finish_drag() -> void:
	if not _dragging:
		return
	_dragging = false
	drag_finished.emit(piece_id)


func _refresh_style() -> void:
	var enabled := _enabled and not _used
	disabled = not enabled
	modulate = Color(1, 1, 1, 0.42) if _used else Color.WHITE
	if _selected:
		FillTheme.apply_button_skin(self, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 14)
		_apply_border(FillTheme.TEAL_DEEP, 4)
	else:
		FillTheme.apply_button_skin(self, FillTheme.WHITE, FillTheme.INK, 14)
		_apply_border(Color("#D3DDE2"), 2)


func _apply_border(color: Color, width: int) -> void:
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style := get_theme_stylebox(state) as StyleBoxFlat
		if style == null:
			continue
		style.border_color = color
		style.border_width_left = width
		style.border_width_right = width
		style.border_width_top = width
		style.border_width_bottom = width
