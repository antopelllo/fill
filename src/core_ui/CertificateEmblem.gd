class_name CertificateEmblem
extends VBoxContainer

signal pressed

const LOCK_BADGE := preload("res://assets/ui/fuehrerschein/badges/lock.png")

var _button: Button
var _image: TextureRect
var _badge: TextureRect
var _title: Label
var _state: Label
var _color_texture: Texture2D
var _gray_texture: Texture2D
var _unlocked := false
var _pulse: Tween
var _built := false
var show_labels := false


func _ready() -> void:
	_ensure_built()
	_apply()


func setup(color_texture: Texture2D, gray_texture: Texture2D) -> void:
	_color_texture = color_texture
	_gray_texture = gray_texture
	_ensure_built()
	_apply()


func set_state(unlocked: bool, state_text: String, tooltip: String) -> void:
	_unlocked = unlocked
	_ensure_built()
	if _state != null:
		_state.text = state_text
		_state.add_theme_color_override("font_color", FillTheme.LEAF_DARK if unlocked else FillTheme.MUTED)
	if _button != null:
		_button.disabled = not unlocked
		_button.tooltip_text = tooltip
		_button.accessibility_name = "Zertifikat. " + tooltip
		_button.focus_mode = Control.FOCUS_ALL if unlocked else Control.FOCUS_NONE
	_apply()
	if unlocked:
		_start_pulse()
	else:
		_kill_pulse()


func _ensure_built() -> void:
	if _built:
		return
	_built = true
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 2)
	custom_minimum_size = Vector2(220, 220 if show_labels else 200)
	_button = Button.new()
	_button.custom_minimum_size = Vector2(190, 190)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.focus_mode = Control.FOCUS_ALL
	_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_button.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
	_button.add_theme_stylebox_override("focus", FillTheme.focus_style(80))
	_button.pressed.connect(func() -> void: pressed.emit())
	add_child(_button)
	_image = TextureRect.new()
	_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button.add_child(_image)
	_badge = TextureRect.new()
	_badge.position = Vector2(146, 146)
	_badge.size = Vector2(38, 38)
	_badge.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_badge.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_badge.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_badge.texture = LOCK_BADGE
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_button.add_child(_badge)
	_title = Label.new()
	_title.text = "Dein Zertifikat"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.visible = show_labels
	FillTheme.style_title(_title, 16, FillTheme.TEAL_DEEP)
	add_child(_title)
	_state = Label.new()
	_state.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_state.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_state.visible = show_labels
	FillTheme.style_label(_state, 12, FillTheme.MUTED, false)
	add_child(_state)
	resized.connect(_update_pivot)
	_update_pivot()


func _update_pivot() -> void:
	if _image != null:
		_image.pivot_offset = _image.size * 0.5


func _apply() -> void:
	if not _built:
		return
	var texture := _color_texture if _unlocked else _gray_texture
	if texture == null:
		texture = _color_texture
	_image.texture = texture
	_badge.visible = not _unlocked


func _start_pulse() -> void:
	if SaveManager.is_reduced_motion():
		return
	_kill_pulse()
	if _image == null:
		return
	_image.pivot_offset = _image.size * 0.5
	_pulse = create_tween().set_loops()
	_pulse.tween_property(_image, "scale", Vector2(1.04, 1.04), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(_image, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _kill_pulse() -> void:
	if _pulse != null and _pulse.is_valid():
		_pulse.kill()
	_pulse = null
	if _image != null:
		_image.scale = Vector2.ONE


func _exit_tree() -> void:
	_kill_pulse()
