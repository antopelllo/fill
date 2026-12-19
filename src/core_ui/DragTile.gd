class_name DragTile
extends Button

signal preview_requested(value: String)

var value := ""

var _label_text := ""
var _image_texture: Texture2D


func setup(value_text: String, label_text: String = "", image_texture: Texture2D = null) -> void:
	value = value_text
	_label_text = label_text if not label_text.is_empty() else value_text
	_image_texture = image_texture
	theme = FillTheme.get_theme()
	custom_minimum_size = Vector2(120, 120) if _image_texture != null else Vector2(140, 56)
	if _image_texture != null:
		text = ""
		var image := TextureRect.new()
		image.texture = _image_texture
		FillTheme.apply_icon_filter(image, _image_texture)
		image.anchor_right = 1.0
		image.anchor_bottom = 1.0
		image.offset_left = 8.0
		image.offset_top = 8.0
		image.offset_right = -8.0
		image.offset_bottom = -8.0
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(image)
		tooltip_text = _label_text
	else:
		text = value_text
		tooltip_text = ""
	FillTheme.apply_button_skin(self, FillTheme.WHITE, FillTheme.INK, 18)
	FillTheme.style_button_text(self, 20, FillTheme.INK)
	for state in ["normal", "hover", "pressed"]:
		var style := get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = Color("#D3DDE2")
			style.border_width_left = 2
			style.border_width_right = 2
			style.border_width_top = 2
			style.border_width_bottom = 2
	mouse_default_cursor_shape = Control.CURSOR_DRAG
	button_down.connect(func() -> void: preview_requested.emit(value))


func _get_drag_data(_at_position: Vector2) -> Variant:
	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(120, 120) if _image_texture != null else Vector2(140, 56)
	preview.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.YELLOW, 18, 14, 10))
	if _image_texture != null:
		var image := TextureRect.new()
		image.texture = _image_texture
		FillTheme.apply_icon_filter(image, _image_texture)
		image.custom_minimum_size = Vector2(64, 64)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.add_child(image)
	else:
		var label := Label.new()
		label.text = value
		FillTheme.style_title(label, 20, FillTheme.TEAL_DEEP)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		preview.add_child(label)
	set_drag_preview(preview)
	return {"value": value, "label": _label_text, "image": _image_texture}


func get_label_text() -> String:
	return _label_text
