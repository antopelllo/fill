class_name HomeSignOverlay
extends Button

const GLOW_TEXTURE := preload("res://assets/ui/home/world/glow_soft.png")
const BRUSH_DAB := preload("res://assets/ui/home/world/brush_dab.png")
const DEFAULT_TEXT_COLOR := Color("#1F4A45")

var _config: Dictionary = {}
var _glow: TextureRect
var _content: Control
var _medallion: TextureRect
var _icon: TextureRect
var _label: Label
var _progress_track: Panel
var _progress_fill: Panel
var _hovered := false
var _is_next := false
var _hover_tween: Tween
var _glow_tween: Tween
var _label_tween: Tween


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	mouse_entered.connect(_set_hovered.bind(true))
	mouse_exited.connect(_set_hovered.bind(false))
	focus_entered.connect(_set_hovered.bind(true))
	focus_exited.connect(_set_hovered.bind(false))
	resized.connect(_update_pivots)
	_build()
	_update_pivots()
	if not _config.is_empty():
		_apply()


func setup(config: Dictionary) -> void:
	_config = config.duplicate(true)
	if is_node_ready():
		_apply()
	else:
		call_deferred("_apply")


func set_progress(done: int, total: int, is_next: bool) -> void:
	if _progress_track == null:
		return
	var safe_total := maxi(1, total)
	var ratio := clampf(float(done) / float(safe_total), 0.0, 1.0)
	var rect: Rect2 = _config.get("progress_rect", Rect2())
	var has_progress := rect.size.x > 0.0 and rect.size.y > 0.0
	_progress_track.visible = has_progress
	_progress_fill.visible = has_progress and ratio > 0.0
	if has_progress:
		_progress_fill.size = Vector2(rect.size.x * ratio, rect.size.y)
	_is_next = is_next
	_update_glow()
	var label := str(_config.get("spoken_label", _config.get("label", "")))
	tooltip_text = "%s · %d/%d" % [label, mini(done, safe_total), safe_total]
	accessibility_name = "%s öffnen, %d von %d geschafft" % [label, mini(done, safe_total), safe_total]


func set_label_text(text: String) -> void:
	if _label == null:
		return
	_label.text = text
	_apply_label_font()
	tooltip_text = text
	accessibility_name = text


func pulse_label() -> void:
	if _label == null or SaveManager.is_reduced_motion():
		return
	if _label_tween != null and _label_tween.is_valid():
		_label_tween.kill()
	_label.pivot_offset = _label.size * 0.5
	_label.scale = Vector2.ONE
	_label_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_label_tween.tween_property(_label, "scale", Vector2(1.2, 1.2), 0.22)
	_label_tween.tween_interval(0.10)
	_label_tween.tween_property(_label, "scale", Vector2.ONE, 0.22)


func reset_label_scale() -> void:
	if _label_tween != null and _label_tween.is_valid():
		_label_tween.kill()
	if _label != null:
		_label.scale = Vector2.ONE


func _build() -> void:
	_glow = TextureRect.new()
	_glow.texture = GLOW_TEXTURE
	_glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_glow.stretch_mode = TextureRect.STRETCH_SCALE
	_glow.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_glow.modulate = Color(1, 1, 1, 0)
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.offset_left = -18.0
	_glow.offset_top = -18.0
	_glow.offset_right = 18.0
	_glow.offset_bottom = 18.0
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_glow)

	_content = Control.new()
	_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)

	_medallion = TextureRect.new()
	_medallion.texture = BRUSH_DAB
	_medallion.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_medallion.stretch_mode = TextureRect.STRETCH_SCALE
	_medallion.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_medallion.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_medallion)

	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_icon)

	_label = Label.new()
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_label.clip_text = false
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_label)

	_progress_track = Panel.new()
	_progress_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_progress_track)
	_progress_fill = Panel.new()
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_content.add_child(_progress_fill)


func _apply() -> void:
	if _config.is_empty() or _content == null:
		return
	var size_value: Vector2 = _config.get("size", Vector2(200, 160))
	custom_minimum_size = size_value
	size = size_value

	var accent: Color = _config.get("accent", FillTheme.TEAL_DEEP)
	var content_rect: Rect2 = _config.get("content_rect", Rect2(Vector2.ZERO, size_value))
	_content.pivot_offset = content_rect.position + content_rect.size * 0.5
	_content.rotation = 0.0

	var medallion_rect: Rect2 = _config.get("medallion_rect", Rect2())
	_medallion.visible = medallion_rect.size.x > 0.0 and medallion_rect.size.y > 0.0
	_medallion.position = medallion_rect.position
	_medallion.size = medallion_rect.size
	_medallion.modulate = Color(accent.r, accent.g, accent.b, 0.96)

	var icon_value: Variant = _config.get("icon", null)
	_icon.texture = icon_value if icon_value is Texture2D else null
	_icon.visible = icon_value is Texture2D
	var icon_rect: Rect2 = _config.get("icon_rect", Rect2())
	_icon.position = icon_rect.position
	_icon.size = icon_rect.size

	var label_rect: Rect2 = _config.get("label_rect", Rect2())
	_label.position = label_rect.position
	_label.size = label_rect.size
	_label.text = str(_config.get("label", ""))
	_label.add_theme_font_override("font", FillTheme.display_font())
	_apply_label_font()
	_label.add_theme_color_override("font_color", _config.get("text_color", DEFAULT_TEXT_COLOR))
	_label.add_theme_color_override("font_shadow_color", Color(0.08, 0.10, 0.07, 0.18))
	_label.add_theme_constant_override("shadow_offset_x", 0)
	_label.add_theme_constant_override("shadow_offset_y", 1)
	_label.add_theme_constant_override("outline_size", 0)

	var progress_rect: Rect2 = _config.get("progress_rect", Rect2())
	var has_progress := progress_rect.size.x > 0.0 and progress_rect.size.y > 0.0
	_progress_track.visible = has_progress
	_progress_fill.visible = has_progress
	_progress_track.position = progress_rect.position
	_progress_track.size = progress_rect.size
	_progress_fill.position = progress_rect.position
	_progress_fill.size = Vector2(0, progress_rect.size.y)
	if has_progress:
		_progress_track.add_theme_stylebox_override(
			"panel",
			FillTheme.rounded_style(Color(accent.r, accent.g, accent.b, 0.20), 2, 0, 0)
		)
		_progress_fill.add_theme_stylebox_override(
			"panel",
			FillTheme.rounded_style(accent, 2, 0, 0)
		)

	tooltip_text = str(_config.get("tooltip", _config.get("spoken_label", _config.get("label", ""))))
	accessibility_name = tooltip_text
	_update_pivots()
	_update_glow()


func _apply_label_font() -> void:
	if _label == null:
		return
	var font := FillTheme.display_font()
	var text := _label.text
	var max_size := int(_config.get("label_size", 20))
	var content_rect: Rect2 = _config.get("content_rect", Rect2(Vector2.ZERO, size))
	var face_width := maxf(1.0, content_rect.size.x)
	var fitted := max_size
	while fitted > 12:
		var measured := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, fitted).x
		if measured * 1.2 <= face_width:
			break
		fitted -= 1
	_label.add_theme_font_size_override("font_size", fitted)


func _update_pivots() -> void:
	pivot_offset = size * 0.5
	if _icon != null:
		_icon.pivot_offset = _icon.size * 0.5
	if _label != null:
		_label.pivot_offset = _label.size * 0.5
	if _content != null:
		var content_rect: Rect2 = _config.get("content_rect", Rect2(Vector2.ZERO, size))
		_content.pivot_offset = content_rect.position + content_rect.size * 0.5


func _update_glow() -> void:
	if _glow == null:
		return
	var target := 0.0
	if _hovered:
		target = 0.42
	elif _is_next:
		target = 0.20
	if _glow_tween != null and _glow_tween.is_valid():
		_glow_tween.kill()
	_glow_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_glow_tween.tween_property(_glow, "modulate:a", target, 0.18)


func _set_hovered(hovered: bool) -> void:
	if _hovered == hovered:
		return
	_hovered = hovered
	_update_glow()
	if hovered:
		_start_hover_animation()
	else:
		_stop_hover_animation()


func _start_hover_animation() -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	if _icon == null or not _icon.visible:
		return
	var kind := str(_config.get("hover_kind", "pulse"))
	match kind:
		"swing":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_content, "scale", Vector2(1.025, 1.025), 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_content, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"spin":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "rotation", 0.22, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_icon, "rotation", 0.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		"glint":
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "modulate", Color(1.35, 1.25, 0.9, 1), 0.35)
			_hover_tween.tween_property(_icon, "modulate", Color.WHITE, 0.55)
		_:
			_hover_tween = create_tween().set_loops()
			_hover_tween.tween_property(_icon, "scale", Vector2(1.08, 1.08), 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
			_hover_tween.tween_property(_icon, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _stop_hover_animation() -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	if _content != null:
		_content.scale = Vector2.ONE
	if _icon != null:
		_icon.rotation = 0.0
		_icon.scale = Vector2.ONE
		_icon.modulate = Color.WHITE
