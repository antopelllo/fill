class_name SubjectTile
extends Button

signal subject_selected(subject_id: String)

var subject_id: String = ""

var _subject: Dictionary = {}
var _style: Dictionary = {}
var _hover_tween: Tween
var _illustration: TextureRect
var _name_label: Label
var _subtitle_label: Label
var _progress_bar: ProgressBar
var _progress_label: Label


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	custom_minimum_size = Vector2(0, 186)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	pressed.connect(_on_pressed)
	resized.connect(_update_pivot)
	mouse_entered.connect(_on_hover_changed.bind(true))
	mouse_exited.connect(_on_hover_changed.bind(false))
	if not _subject.is_empty():
		_apply()


func setup(subject: Dictionary) -> void:
	_subject = subject.duplicate(true)
	subject_id = str(_subject.get("id", ""))
	_style = FillTheme.subject_style(subject_id)
	if is_node_ready():
		_apply()


func update_progress(completed: int, total: int) -> void:
	if _progress_bar == null or _progress_label == null:
		return
	var safe_total := maxi(1, total)
	var safe_completed := clampi(completed, 0, safe_total)
	_progress_bar.max_value = safe_total
	_progress_bar.value = safe_completed
	_progress_label.text = "%d/%d" % [safe_completed, safe_total]


func _apply() -> void:
	var bg := _style.get("bg", Color("#DDF4F7")) as Color
	var accent := _style.get("accent", FillTheme.TEAL_DEEP) as Color
	FillTheme.apply_button_skin(self, bg, accent, 24)
	_build_content()
	_illustration.texture = FillTheme.subject_illustration(subject_id)
	_name_label.text = FillTheme.subject_display_name(subject_id, str(_subject.get("display_name", "Fach")))
	_subtitle_label.text = str(_style.get("subtitle", _subject.get("tagline", "")))
	_name_label.add_theme_color_override("font_color", accent)
	_progress_bar.add_theme_stylebox_override("background", FillTheme.rounded_style(Color(1, 1, 1, 0.72), 5, 0, 0))
	_progress_bar.add_theme_stylebox_override("fill", FillTheme.rounded_style(accent, 5, 0, 0))
	_progress_label.add_theme_color_override("font_color", accent)
	tooltip_text = "%s – %s" % [_name_label.text, _subtitle_label.text]


func _build_content() -> void:
	if _illustration != null:
		return
	var content := MarginContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("margin_left", 10)
	content.add_theme_constant_override("margin_top", 8)
	content.add_theme_constant_override("margin_right", 10)
	content.add_theme_constant_override("margin_bottom", 8)
	add_child(content)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(box)
	_illustration = TextureRect.new()
	_illustration.custom_minimum_size = Vector2(0, 74)
	_illustration.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_illustration.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_illustration.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_illustration)
	_name_label = Label.new()
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_name_label, 22)
	box.add_child(_name_label)
	_subtitle_label = Label.new()
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	_subtitle_label.clip_text = true
	_subtitle_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(_subtitle_label, 13, FillTheme.INK, false)
	box.add_child(_subtitle_label)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(spacer)
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 8)
	progress_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(progress_row)
	_progress_bar = ProgressBar.new()
	_progress_bar.custom_minimum_size = Vector2(0, 8)
	_progress_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_progress_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_progress_bar.show_percentage = false
	_progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_row.add_child(_progress_bar)
	_progress_label = Label.new()
	_progress_label.custom_minimum_size = Vector2(44, 0)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_progress_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_progress_label, 14)
	progress_row.add_child(_progress_label)
	var arrow := PanelContainer.new()
	arrow.custom_minimum_size = Vector2(26, 26)
	arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var arrow_style := FillTheme.rounded_style(_style.get("accent", FillTheme.TEAL_DEEP), 16, 0, 0)
	arrow.add_theme_stylebox_override("panel", arrow_style)
	progress_row.add_child(arrow)
	var arrow_label := Label.new()
	arrow_label.text = "›"
	arrow_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	arrow_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	arrow_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(arrow_label, 16, FillTheme.WHITE)
	arrow.add_child(arrow_label)


func _on_pressed() -> void:
	SFXManager.play_pop()
	subject_selected.emit(subject_id)


func _on_hover_changed(hovered: bool) -> void:
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()
	z_index = 5 if hovered else 0
	_hover_tween = create_tween()
	_hover_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(self, "scale", Vector2(1.02, 1.02) if hovered else Vector2.ONE, 0.12)


func _update_pivot() -> void:
	pivot_offset = size * 0.5
