class_name HomeSignButton
extends Button

signal subject_pressed(subject_id: String)

const SIGN_FRAME := preload("res://assets/ui/home/sign_frame_wood.png")
const NEXT_LEAF := preload("res://assets/ui/home/ornament_leaf.png")
const DESIGN_SIZE := Vector2(190, 213)
const PLATE_RECT := Rect2(17, 37, 156, 76)

var subject_id := ""

var _accent := FillTheme.TEAL_DEEP
var _bg := FillTheme.PAPER
var _frame: TextureRect
var _plate: Panel
var _icon: TextureRect
var _name_label: Label
var _progress_track: Panel
var _progress_fill: Panel
var _next_leaf: TextureRect
var _hover_tween: Tween


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = DESIGN_SIZE
	size = DESIGN_SIZE
	var transparent := FillTheme.rounded_style(Color(0, 0, 0, 0), 18, 0, 0)
	var hover := FillTheme.rounded_style(Color(1, 1, 1, 0.10), 18, 0, 0)
	var pressed_style := FillTheme.rounded_style(Color(1, 1, 1, 0.16), 18, 0, 0)
	add_theme_stylebox_override("normal", transparent)
	add_theme_stylebox_override("hover", hover)
	add_theme_stylebox_override("pressed", pressed_style)
	add_theme_stylebox_override("focus", FillTheme.focus_style(18))
	pressed.connect(_on_pressed)
	mouse_entered.connect(_on_hover.bind(true))
	mouse_exited.connect(_on_hover.bind(false))
	resized.connect(_update_pivot)
	_build()
	_update_pivot()
	if not subject_id.is_empty():
		_apply()


func setup(subject: Dictionary) -> void:
	subject_id = str(subject.get("id", ""))
	var style := FillTheme.subject_style(subject_id)
	_accent = style.get("accent", FillTheme.TEAL_DEEP) as Color
	_bg = style.get("soft", style.get("bg", FillTheme.PAPER)) as Color
	if is_node_ready():
		_apply()


func set_progress(display_name: String, done: int, total: int, is_next: bool, has_scheme: bool) -> void:
	if _name_label == null:
		return
	var safe_total := maxi(1, total)
	_name_label.text = display_name
	_name_label.add_theme_color_override("font_color", _accent)
	var ratio := clampf(float(done) / float(safe_total), 0.0, 1.0)
	if _progress_fill != null:
		_progress_fill.size = Vector2(124.0 * ratio, 5)
		_progress_fill.visible = ratio > 0.0
		_progress_fill.add_theme_stylebox_override("panel", FillTheme.rounded_style(_accent, 2, 0, 0))
	if _next_leaf != null:
		_next_leaf.visible = is_next
	var border := FillTheme.LEMON if is_next else _accent
	var style := FillTheme.rounded_style(_bg, 12, 0, 0)
	style.border_color = border
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	_plate.add_theme_stylebox_override("panel", style)
	var kind := "Module" if has_scheme else "Pfad"
	tooltip_text = "%s · %s %d/%d" % [display_name, kind, mini(done, safe_total), safe_total]
	accessibility_name = "%s öffnen, %s %d von %d" % [display_name, kind, mini(done, safe_total), safe_total]


func _build() -> void:
	var base_shadow := Panel.new()
	base_shadow.position = Vector2(44, 200)
	base_shadow.size = Vector2(102, 13)
	base_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	base_shadow.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(0.10, 0.07, 0.03, 0.20), 6, 0, 0))
	add_child(base_shadow)
	_frame = TextureRect.new()
	_frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_frame.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_frame.texture = SIGN_FRAME
	_frame.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame)
	_plate = Panel.new()
	_plate.position = PLATE_RECT.position
	_plate.size = PLATE_RECT.size
	_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_plate.add_theme_stylebox_override("panel", FillTheme.rounded_style(_bg, 12, 0, 0))
	add_child(_plate)
	_icon = TextureRect.new()
	_icon.position = Vector2(PLATE_RECT.position.x + (PLATE_RECT.size.x - 28.0) * 0.5, PLATE_RECT.position.y + 4.0)
	_icon.size = Vector2(28, 28)
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_icon)
	_name_label = Label.new()
	_name_label.position = Vector2(PLATE_RECT.position.x + 4.0, PLATE_RECT.position.y + 32.0)
	_name_label.size = Vector2(PLATE_RECT.size.x - 8.0, 19)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.clip_text = true
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_name_label, 13, _accent)
	add_child(_name_label)
	_progress_track = Panel.new()
	_progress_track.position = Vector2(PLATE_RECT.position.x + 16.0, PLATE_RECT.position.y + 64.0)
	_progress_track.size = Vector2(124, 5)
	_progress_track.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_track.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1, 1, 1, 0.55), 2, 0, 0))
	add_child(_progress_track)
	_progress_fill = Panel.new()
	_progress_fill.position = _progress_track.position
	_progress_fill.size = Vector2(0, 5)
	_progress_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_progress_fill.add_theme_stylebox_override("panel", FillTheme.rounded_style(_accent, 2, 0, 0))
	add_child(_progress_fill)
	_next_leaf = TextureRect.new()
	_next_leaf.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_next_leaf.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_next_leaf.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_next_leaf.texture = NEXT_LEAF
	_next_leaf.position = Vector2(DESIGN_SIZE.x - 38.0, 22.0)
	_next_leaf.size = Vector2(24, 24)
	_next_leaf.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_next_leaf.visible = false
	add_child(_next_leaf)


func _apply() -> void:
	var icon := FillTheme.subject_icon(subject_id)
	_icon.texture = icon
	FillTheme.apply_icon_filter(_icon, icon)
	_name_label.text = FillTheme.subject_display_name(subject_id, subject_id)
	_name_label.add_theme_color_override("font_color", _accent)
	var style := FillTheme.rounded_style(_bg, 12, 0, 0)
	style.border_color = _accent
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	_plate.add_theme_stylebox_override("panel", style)
	_progress_track.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1, 1, 1, 0.55), 2, 0, 0))
	_progress_fill.add_theme_stylebox_override("panel", FillTheme.rounded_style(_accent, 2, 0, 0))
	tooltip_text = _name_label.text
	accessibility_name = _name_label.text


func _update_pivot() -> void:
	pivot_offset = size * 0.5


func _on_hover(hovered: bool) -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	z_index = 5 if hovered else 0
	_hover_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(self, "scale", Vector2(1.04, 1.04) if hovered else Vector2.ONE, 0.12)


func _on_pressed() -> void:
	if not subject_id.is_empty():
		subject_pressed.emit(subject_id)
