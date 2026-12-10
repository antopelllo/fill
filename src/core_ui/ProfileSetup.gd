class_name ProfileSetup
extends Control

signal completed
signal cancelled

const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const AVATAR_LABELS := {"girl": "Mädchen", "boy": "Junge", "neutral": "Überraschung"}

var _is_edit := false
var _avatar_id := "girl"
var _grade := 0
var _name_edit: LineEdit
var _title_label: Label
var _subtitle_label: Label
var _primary_button: Button
var _cancel_button: Button
var _avatar_buttons: Dictionary = {}
var _grade_buttons: Array[Button] = []


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()
	_load_current_profile()


func configure(is_edit: bool) -> void:
	_is_edit = is_edit
	if is_node_ready():
		_apply_mode()


func _build() -> void:
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
	box.add_child(header)
	var fill := TextureRect.new()
	fill.custom_minimum_size = Vector2(72, 72)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture = load("res://assets/mascot/hd/fill_wave.png") as Texture2D
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(fill)
	var title_box := VBoxContainer.new()
	title_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	_title_label = Label.new()
	FillTheme.style_title(_title_label, 28, FillTheme.TEAL_DEEP)
	title_box.add_child(_title_label)
	_subtitle_label = Label.new()
	FillTheme.style_label(_subtitle_label, 15, FillTheme.MUTED, false)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_box.add_child(_subtitle_label)
	var speak := Button.new()
	speak.text = "Vorlesen"
	speak.icon = load("res://assets/ui/icon_speaker.png") as Texture2D
	speak.custom_minimum_size = Vector2(110, 44)
	speak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speak.focus_mode = Control.FOCUS_ALL
	speak.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(speak, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(speak, 14, FillTheme.TEAL_DEEP)
	speak.pressed.connect(func() -> void: TTSManager.speak("Wie heißt du? Wähle deinen Avatar und deine Klasse.", "de"))
	header.add_child(speak)
	var name_label := Label.new()
	FillTheme.style_title(name_label, 16, FillTheme.INK)
	name_label.text = "Dein Name"
	box.add_child(name_label)
	_name_edit = LineEdit.new()
	_name_edit.custom_minimum_size = Vector2(0, 56)
	_name_edit.placeholder_text = "Wie heißt du?"
	_name_edit.max_length = 18
	_name_edit.add_theme_font_override("font", FillTheme.bold_font())
	_name_edit.add_theme_font_size_override("font_size", 24)
	_name_edit.add_theme_color_override("font_color", FillTheme.INK)
	_name_edit.add_theme_color_override("font_placeholder_color", FillTheme.MUTED)
	_name_edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F4F8F9"), 16, 16, 10))
	var edit_focus := FillTheme.rounded_style(FillTheme.WHITE, 16, 16, 10)
	edit_focus.border_color = FillTheme.TEAL_STRONG
	edit_focus.border_width_left = 2
	edit_focus.border_width_right = 2
	edit_focus.border_width_top = 2
	edit_focus.border_width_bottom = 2
	_name_edit.add_theme_stylebox_override("focus", edit_focus)
	box.add_child(_name_edit)
	var avatar_label := Label.new()
	FillTheme.style_title(avatar_label, 16, FillTheme.INK)
	avatar_label.text = "Wähle deinen Avatar"
	box.add_child(avatar_label)
	var avatar_row := HBoxContainer.new()
	avatar_row.alignment = BoxContainer.ALIGNMENT_CENTER
	avatar_row.add_theme_constant_override("separation", 18)
	box.add_child(avatar_row)
	for avatar_id in FillTheme.avatar_ids():
		var option := VBoxContainer.new()
		option.alignment = BoxContainer.ALIGNMENT_CENTER
		option.add_theme_constant_override("separation", 4)
		avatar_row.add_child(option)
		var button := Button.new()
		button.custom_minimum_size = Vector2(96, 96)
		button.icon = FillTheme.avatar_texture(avatar_id)
		button.expand_icon = true
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_avatar_pressed.bind(avatar_id))
		option.add_child(button)
		_avatar_buttons[avatar_id] = button
		var label := Label.new()
		label.text = str(AVATAR_LABELS.get(avatar_id, avatar_id))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		FillTheme.style_label(label, 14, FillTheme.MUTED, false)
		option.add_child(label)
	var grade_label := Label.new()
	FillTheme.style_title(grade_label, 16, FillTheme.INK)
	grade_label.text = "Deine Klasse"
	box.add_child(grade_label)
	var grade_grid := GridContainer.new()
	grade_grid.columns = 5
	grade_grid.add_theme_constant_override("h_separation", 8)
	grade_grid.add_theme_constant_override("v_separation", 8)
	box.add_child(grade_grid)
	for grade in GRADE_LABELS.size():
		var button := Button.new()
		button.text = GRADE_LABELS[grade]
		button.custom_minimum_size = Vector2(112, 54)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_grade_pressed.bind(grade))
		grade_grid.add_child(button)
		_grade_buttons.append(button)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	box.add_child(actions)
	_cancel_button = Button.new()
	_cancel_button.text = "Abbrechen"
	_cancel_button.custom_minimum_size = Vector2(150, 58)
	_cancel_button.focus_mode = Control.FOCUS_ALL
	_cancel_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_cancel_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(_cancel_button, 18, FillTheme.INK)
	_cancel_button.pressed.connect(_on_cancel_pressed)
	actions.add_child(_cancel_button)
	_primary_button = Button.new()
	_primary_button.text = "Los geht's"
	_primary_button.custom_minimum_size = Vector2(280, 58)
	_primary_button.focus_mode = Control.FOCUS_ALL
	_primary_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_primary_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 20)
	FillTheme.style_button_text(_primary_button, 21, FillTheme.WHITE)
	_primary_button.pressed.connect(_on_primary_pressed)
	actions.add_child(_primary_button)
	var privacy := Label.new()
	privacy.text = "Alles bleibt auf diesem Gerät."
	privacy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(privacy, 13, FillTheme.MUTED, false)
	box.add_child(privacy)
	_apply_mode()


func _load_current_profile() -> void:
	var profile := SaveManager.get_profile()
	_avatar_id = str(profile.get("avatar", "girl"))
	_grade = SaveManager.get_selected_grade()
	var name := str(profile.get("name", "")).strip_edges()
	if not name.is_empty():
		_name_edit.text = name
	_update_avatar_styles()
	_update_grade_styles()
	_apply_mode()


func _apply_mode() -> void:
	if _title_label == null:
		return
	if _is_edit:
		_title_label.text = "Dein Profil"
		_subtitle_label.text = "Name, Avatar und Klasse ändern."
		_primary_button.text = "Speichern"
		_cancel_button.visible = true
	else:
		_title_label.text = "Schön, dass du da bist!"
		_subtitle_label.text = "Wie heißt du? Fill merkt sich deinen Namen und deine Klasse."
		_primary_button.text = "Los geht's"
		_cancel_button.visible = false


func _on_avatar_pressed(avatar_id: String) -> void:
	SFXManager.play_click()
	_avatar_id = avatar_id
	_update_avatar_styles()


func _on_grade_pressed(grade: int) -> void:
	SFXManager.play_click()
	_grade = grade
	_update_grade_styles()


func _update_avatar_styles() -> void:
	for avatar_id in _avatar_buttons.keys():
		var button := _avatar_buttons[avatar_id] as Button
		if button == null:
			continue
		var selected := str(avatar_id) == _avatar_id
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG if selected else Color("#F4F8F9"), FillTheme.WHITE, 22)
		if selected:
			button.add_theme_stylebox_override("focus", FillTheme.focus_style(22))


func _update_grade_styles() -> void:
	for grade in _grade_buttons.size():
		var button := _grade_buttons[grade]
		var selected := grade == _grade
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG if selected else Color("#F4F8F9"), FillTheme.WHITE if selected else FillTheme.INK, 16)
		FillTheme.style_button_text(button, 16, FillTheme.WHITE if selected else FillTheme.INK)


func _on_primary_pressed() -> void:
	SFXManager.play_pop()
	var name := _name_edit.text.strip_edges()
	SaveManager.complete_profile_setup(name, _avatar_id, _grade)
	completed.emit()


func _on_cancel_pressed() -> void:
	SFXManager.play_click()
	cancelled.emit()
