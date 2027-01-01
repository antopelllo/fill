class_name ProfileSetup
extends Control

signal completed
signal cancelled

const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const CATEGORY_LABELS := {"body": "Körper", "hair": "Haare", "face": "Gesicht", "clothing": "Kleidung"}

var _is_edit := false
var _config: Dictionary = {}
var _grade := 0
var _name_edit: LineEdit
var _title_label: Label
var _subtitle_label: Label
var _primary_button: Button
var _cancel_button: Button
var _preview: TextureRect
var _category_buttons: Dictionary = {}
var _category_panels: Dictionary = {}
var _category_scroll: ScrollContainer
var _active_category := "body"
var _option_buttons: Dictionary = {}
var _swatch_buttons: Dictionary = {}
var _grade_buttons: Array[Button] = []
var _option_normal: StyleBoxFlat
var _option_hover: StyleBoxFlat
var _option_pressed: StyleBoxFlat
var _option_selected: StyleBoxFlat
var _option_disabled: StyleBoxFlat
var _option_focus: StyleBoxFlat
var _option_focus_selected: StyleBoxFlat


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
	_build_option_styles()
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(1160, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	box.add_child(_build_header())

	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 20)
	body.custom_minimum_size = Vector2(0, 450)
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(body)

	var left := VBoxContainer.new()
	left.custom_minimum_size = Vector2(280, 0)
	left.add_theme_constant_override("separation", 8)
	body.add_child(left)
	_build_left(left)

	var preview_column := VBoxContainer.new()
	preview_column.custom_minimum_size = Vector2(280, 0)
	preview_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	preview_column.add_theme_constant_override("separation", 8)
	body.add_child(preview_column)
	_build_preview(preview_column)

	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", 8)
	body.add_child(right)
	_build_builder(right)

	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 12)
	box.add_child(actions)
	_cancel_button = Button.new()
	_cancel_button.text = "Abbrechen"
	_cancel_button.custom_minimum_size = Vector2(150, 52)
	_cancel_button.focus_mode = Control.FOCUS_ALL
	_cancel_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_cancel_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(_cancel_button, 18, FillTheme.INK)
	_cancel_button.pressed.connect(_on_cancel_pressed)
	actions.add_child(_cancel_button)
	_primary_button = Button.new()
	_primary_button.text = "Los geht's"
	_primary_button.custom_minimum_size = Vector2(280, 52)
	_primary_button.focus_mode = Control.FOCUS_ALL
	_primary_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_primary_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 20)
	FillTheme.style_button_text(_primary_button, 21, FillTheme.WHITE)
	_primary_button.pressed.connect(_on_primary_pressed)
	actions.add_child(_primary_button)
	_apply_mode()
	_show_category(_active_category)


func _build_header() -> HBoxContainer:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 14)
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
	FillTheme.apply_icon_filter(speak, speak.icon)
	speak.custom_minimum_size = Vector2(110, 44)
	speak.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	speak.focus_mode = Control.FOCUS_ALL
	speak.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(speak, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(speak, 14, FillTheme.TEAL_DEEP)
	speak.pressed.connect(func() -> void: TTSManager.speak("Stelle dir deinen Avatar selbst zusammen. Wähle Hautton, Frisur, Gesicht und Kleidung.", "de"))
	header.add_child(speak)
	return header


func _build_left(parent: VBoxContainer) -> void:
	var name_label := Label.new()
	FillTheme.style_title(name_label, 16, FillTheme.INK)
	name_label.text = "Dein Name"
	parent.add_child(name_label)
	_name_edit = LineEdit.new()
	_name_edit.custom_minimum_size = Vector2(0, 46)
	_name_edit.placeholder_text = "Wie heißt du?"
	_name_edit.max_length = 18
	_name_edit.add_theme_font_override("font", FillTheme.bold_font())
	_name_edit.add_theme_font_size_override("font_size", 21)
	_name_edit.add_theme_color_override("font_color", FillTheme.INK)
	_name_edit.add_theme_color_override("font_placeholder_color", FillTheme.MUTED)
	name_label.add_theme_font_size_override("font_size", 16)
	_name_edit.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F4F8F9"), 14, 12, 8))
	var focus := FillTheme.rounded_style(FillTheme.WHITE, 14, 12, 8)
	focus.border_color = FillTheme.TEAL_STRONG
	focus.border_width_left = 2
	focus.border_width_right = 2
	focus.border_width_top = 2
	focus.border_width_bottom = 2
	_name_edit.add_theme_stylebox_override("focus", focus)
	parent.add_child(_name_edit)

	var grade_label := Label.new()
	FillTheme.style_title(grade_label, 16, FillTheme.INK)
	grade_label.text = "Deine Klasse"
	parent.add_child(grade_label)
	var grade_list := VBoxContainer.new()
	grade_list.add_theme_constant_override("separation", 4)
	parent.add_child(grade_list)
	for grade in GRADE_LABELS.size():
		var button := Button.new()
		button.text = GRADE_LABELS[grade]
		button.custom_minimum_size = Vector2(0, 40)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_grade_pressed.bind(grade))
		grade_list.add_child(button)
		_grade_buttons.append(button)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(spacer)
	var privacy := Label.new()
	privacy.text = "Alles bleibt auf diesem Gerät."
	FillTheme.style_label(privacy, 13, FillTheme.MUTED, false)
	parent.add_child(privacy)


func _build_preview(parent: VBoxContainer) -> void:
	var preview_label := Label.new()
	preview_label.text = "Dein Avatar"
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(preview_label, 16, FillTheme.INK)
	parent.add_child(preview_label)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(272, 272)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8F4F1"), 24, 8, 8))
	parent.add_child(panel)
	_preview = TextureRect.new()
	_preview.custom_minimum_size = Vector2(256, 256)
	_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_preview)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 8)
	parent.add_child(buttons)
	var random_button := Button.new()
	random_button.text = "Zufällig"
	random_button.custom_minimum_size = Vector2(120, 38)
	random_button.focus_mode = Control.FOCUS_ALL
	random_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(random_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 14)
	FillTheme.style_button_text(random_button, 13, FillTheme.WHITE)
	random_button.pressed.connect(_on_random_pressed)
	buttons.add_child(random_button)
	var reset_button := Button.new()
	reset_button.text = "Zurücksetzen"
	reset_button.custom_minimum_size = Vector2(132, 38)
	reset_button.focus_mode = Control.FOCUS_ALL
	reset_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(reset_button, Color("#E4E9EC"), FillTheme.INK, 14)
	FillTheme.style_button_text(reset_button, 13, FillTheme.INK)
	reset_button.pressed.connect(_on_reset_pressed)
	buttons.add_child(reset_button)


func _build_builder(parent: VBoxContainer) -> void:
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	parent.add_child(tabs)
	for category in ["body", "hair", "face", "clothing"]:
		var button := Button.new()
		button.text = str(CATEGORY_LABELS[category])
		button.custom_minimum_size = Vector2(108, 38)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_on_category_pressed.bind(category))
		_apply_text_option_style(button, false, false)
		tabs.add_child(button)
		_category_buttons[category] = button
	_category_scroll = ScrollContainer.new()
	_category_scroll.custom_minimum_size = Vector2(0, 384)
	_category_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_category_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(_category_scroll)
	var category_box := VBoxContainer.new()
	category_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	category_box.add_theme_constant_override("separation", 10)
	_category_scroll.add_child(category_box)
	_category_panels["body"] = _build_body_category(category_box)
	_category_panels["hair"] = _build_hair_category(category_box)
	_category_panels["face"] = _build_face_category(category_box)
	_category_panels["clothing"] = _build_clothing_category(category_box)


func _build_body_category(parent: VBoxContainer) -> VBoxContainer:
	var panel := _new_category_panel(parent)
	_add_section_label(panel, "Geschlecht")
	var gender_grid := _new_grid(panel, 2)
	_add_text_option(gender_grid, "gender", "f", "Mädchen")
	_add_text_option(gender_grid, "gender", "m", "Junge")
	_add_section_label(panel, "Hautton")
	var skin_grid := _new_grid(panel, 4)
	for skin in ["porcelain", "fair", "light", "tan", "olive", "brown", "deep", "rich"]:
		_add_swatch(skin_grid, "skin", skin, str(AvatarCatalog.SKIN_COLORS[skin]), str(AvatarCatalog.SKIN_LABELS[skin]))
	_add_section_label(panel, "Hintergrund")
	var bg_grid := _new_grid(panel, 4)
	for bg in ["cream", "mint", "sky", "peach"]:
		_add_swatch(bg_grid, "bg", bg, str(AvatarCatalog.BG_COLORS[bg]), str(AvatarCatalog.BACKGROUND_LABELS[bg]))
	return panel


func _build_hair_category(parent: VBoxContainer) -> VBoxContainer:
	var panel := _new_category_panel(parent)
	_add_section_label(panel, "Frisur")
	var style_grid := _new_grid(panel, 3)
	for style in _sorted_label_keys(AvatarCatalog.STYLE_LABELS):
		_add_text_option(style_grid, "style", style, str(AvatarCatalog.STYLE_LABELS[style]))
	_add_section_label(panel, "Haarfarbe")
	var hair_grid := _new_grid(panel, 5)
	for hair in ["black", "darkbrown", "brown", "auburn", "blonde", "platinum", "ginger", "teal", "lavender", "pink"]:
		_add_swatch(hair_grid, "hair", hair, str(AvatarCatalog.HAIR_COLORS[hair]), str(AvatarCatalog.HAIR_LABELS[hair]))
	return panel


func _build_face_category(parent: VBoxContainer) -> VBoxContainer:
	var panel := _new_category_panel(parent)
	_add_section_label(panel, "Augenfarbe")
	var eye_grid := _new_grid(panel, 5)
	for eye in ["brown", "hazel", "green", "blue", "gray"]:
		_add_swatch(eye_grid, "eye", eye, str(AvatarCatalog.EYE_COLORS[eye]), str(AvatarCatalog.EYE_LABELS[eye]))
	_add_section_label(panel, "Gesicht")
	var face_grid := _new_grid(panel, 2)
	for face in ["smile", "open", "neutral", "freckles"]:
		_add_text_option(face_grid, "face", face, str(AvatarCatalog.FACE_LABELS[face]))
	return panel


func _build_clothing_category(parent: VBoxContainer) -> VBoxContainer:
	var panel := _new_category_panel(parent)
	_add_section_label(panel, "Outfit")
	var outfit_grid := _new_grid(panel, 2)
	for outfit in _sorted_label_keys(AvatarCatalog.OUTFIT_LABELS):
		_add_text_option(outfit_grid, "outfit", outfit, str(AvatarCatalog.OUTFIT_LABELS[outfit]))
	_add_section_label(panel, "Accessoire")
	var accessory_grid := _new_grid(panel, 2)
	for accessory in _sorted_label_keys(AvatarCatalog.ACCESSORY_LABELS):
		_add_text_option(accessory_grid, "accessory", accessory, str(AvatarCatalog.ACCESSORY_LABELS[accessory]))
	return panel


func _new_category_panel(parent: VBoxContainer) -> VBoxContainer:
	var panel := VBoxContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_constant_override("separation", 8)
	parent.add_child(panel)
	return panel


func _add_section_label(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	FillTheme.style_title(label, 14, FillTheme.INK)
	parent.add_child(label)


func _new_grid(parent: VBoxContainer, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	parent.add_child(grid)
	return grid


func _add_text_option(grid: GridContainer, field: String, value: String, label: String) -> void:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(0, 36)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.add_theme_font_size_override("font_size", 13)
	button.tooltip_text = label
	button.pressed.connect(_on_option_pressed.bind(field, value))
	_apply_text_option_style(button, false, false)
	grid.add_child(button)
	if not _option_buttons.has(field):
		_option_buttons[field] = {}
	_option_buttons[field][value] = button


func _add_swatch(grid: GridContainer, field: String, value: String, color_hex: String, label: String) -> void:
	var button := Button.new()
	button.custom_minimum_size = Vector2(44, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label
	button.pressed.connect(_on_option_pressed.bind(field, value))
	button.set_meta("swatch_color", color_hex)
	grid.add_child(button)
	if not _swatch_buttons.has(field):
		_swatch_buttons[field] = {}
	_swatch_buttons[field][value] = button
	_apply_swatch_style(button, color_hex, false)


func _build_option_styles() -> void:
	_option_normal = FillTheme.rounded_style(Color("#F4F8F9"), 10, 8, 5)
	_option_normal.border_color = Color("#DCE8EA")
	_option_normal.border_width_left = 1
	_option_normal.border_width_right = 1
	_option_normal.border_width_top = 1
	_option_normal.border_width_bottom = 1
	_option_hover = FillTheme.rounded_style(Color("#E8F4F3"), 10, 8, 5)
	_option_hover.border_color = FillTheme.TEAL_STRONG
	_option_hover.border_width_left = 2
	_option_hover.border_width_right = 2
	_option_hover.border_width_top = 2
	_option_hover.border_width_bottom = 2
	_option_pressed = FillTheme.rounded_style(Color("#D5ECE9"), 10, 8, 5)
	_option_pressed.border_color = FillTheme.TEAL_DEEP
	_option_pressed.border_width_left = 2
	_option_pressed.border_width_right = 2
	_option_pressed.border_width_top = 2
	_option_pressed.border_width_bottom = 2
	_option_selected = FillTheme.rounded_style(FillTheme.TEAL_STRONG, 10, 8, 5)
	_option_selected.border_color = FillTheme.WHITE
	_option_selected.border_width_left = 2
	_option_selected.border_width_right = 2
	_option_selected.border_width_top = 2
	_option_selected.border_width_bottom = 2
	_option_disabled = FillTheme.rounded_style(Color("#E4E9EC"), 10, 8, 5)
	_option_focus = FillTheme.focus_style(10)
	_option_focus_selected = FillTheme.focus_style(10)
	_option_focus_selected.border_color = FillTheme.WHITE


func _apply_text_option_style(button: Button, selected: bool, disabled: bool) -> void:
	button.disabled = disabled
	button.add_theme_stylebox_override("normal", _option_selected if selected else (_option_disabled if disabled else _option_normal))
	button.add_theme_stylebox_override("hover", _option_selected if selected else _option_hover)
	button.add_theme_stylebox_override("pressed", _option_selected if selected else _option_pressed)
	button.add_theme_stylebox_override("disabled", _option_disabled)
	button.add_theme_stylebox_override("focus", _option_focus_selected if selected else _option_focus)
	var text_color := FillTheme.WHITE if selected else (FillTheme.MUTED if disabled else FillTheme.INK)
	button.add_theme_color_override("font_color", text_color)
	button.add_theme_color_override("font_hover_color", FillTheme.WHITE if selected else FillTheme.INK)
	button.add_theme_color_override("font_pressed_color", FillTheme.WHITE if selected else FillTheme.INK)
	button.add_theme_color_override("font_focus_color", text_color)
	button.add_theme_color_override("font_disabled_color", FillTheme.MUTED)


func _apply_swatch_style(button: Button, color_hex: String, selected: bool) -> void:
	var base := Color.from_string(color_hex, Color.WHITE)
	var normal := FillTheme.rounded_style(base, 10, 0, 0)
	normal.border_color = FillTheme.TEAL_DEEP if selected else Color("#DCE8EA")
	normal.border_width_left = 3 if selected else 2
	normal.border_width_right = 3 if selected else 2
	normal.border_width_top = 3 if selected else 2
	normal.border_width_bottom = 3 if selected else 2
	var hover := FillTheme.rounded_style(base, 10, 0, 0)
	hover.border_color = FillTheme.WHITE if selected else FillTheme.TEAL_STRONG
	hover.border_width_left = 3
	hover.border_width_right = 3
	hover.border_width_top = 3
	hover.border_width_bottom = 3
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", _option_focus_selected if selected else _option_focus)


func _sorted_label_keys(labels: Dictionary) -> Array:
	var keys := labels.keys()
	keys.sort_custom(func(a: Variant, b: Variant) -> bool:
		return str(labels[a]).naturalnocasecmp_to(str(labels[b])) < 0
	)
	return keys


func _load_current_profile() -> void:
	var profile := SaveManager.get_profile()
	_grade = SaveManager.get_selected_grade()
	var name := str(profile.get("name", "")).strip_edges()
	if not name.is_empty():
		_name_edit.text = name
	_config = AvatarComposer.config_for_profile(profile)
	_update_grade_styles()
	_refresh_options()
	_show_category("body")
	_apply_mode()


func _apply_mode() -> void:
	if _title_label == null:
		return
	if _is_edit:
		_title_label.text = "Dein Profil"
		_subtitle_label.text = "Stelle deinen Avatar neu zusammen."
		_primary_button.text = "Speichern"
		_cancel_button.visible = true
	else:
		_title_label.text = "Schön, dass du da bist!"
		_subtitle_label.text = "Wie heißt du? Stelle dir deinen Avatar selbst zusammen."
		_primary_button.text = "Los geht's"
		_cancel_button.visible = false


func _on_category_pressed(category: String) -> void:
	SFXManager.play_click()
	_show_category(category)


func _show_category(category: String) -> void:
	_active_category = category
	for key in _category_panels.keys():
		(_category_panels[key] as Control).visible = str(key) == category
	for key in _category_buttons.keys():
		var button := _category_buttons[key] as Button
		_apply_text_option_style(button, str(key) == category, false)
	if _category_scroll != null:
		_category_scroll.scroll_vertical = 0


func _on_option_pressed(field: String, value: String) -> void:
	SFXManager.play_click()
	_config[field] = value
	if field == "style" and not AvatarComposer.accessory_fits(value, str(_config.get("accessory", "none"))):
		_config["accessory"] = "none"
	_config = AvatarComposer.sanitize(_config)
	_refresh_options()


func _on_random_pressed() -> void:
	SFXManager.play_click()
	_config = AvatarComposer.random_config()
	_refresh_options()


func _on_reset_pressed() -> void:
	SFXManager.play_click()
	_config = AvatarComposer.fresh_config(str(_config.get("gender", "f")))
	_refresh_options()


func _refresh_options() -> void:
	for field in _option_buttons.keys():
		var group: Dictionary = _option_buttons[field]
		for value in group.keys():
			var button := group[value] as Button
			var selected := str(_config.get(field, "")) == str(value)
			var disabled := false
			if field == "accessory":
				disabled = not AvatarComposer.accessory_fits(str(_config.get("style", "")), str(value))
				button.tooltip_text = "Passt nicht zu dieser Frisur" if disabled else str(AvatarCatalog.ACCESSORY_LABELS.get(value, value))
			_apply_text_option_style(button, selected, disabled)
	for field in _swatch_buttons.keys():
		var group: Dictionary = _swatch_buttons[field]
		for value in group.keys():
			var button := group[value] as Button
			_apply_swatch_style(button, str(button.get_meta("swatch_color")), str(_config.get(field, "")) == str(value))
	_preview.texture = AvatarComposer.texture_for_config(_config)


func _on_grade_pressed(grade: int) -> void:
	SFXManager.play_click()
	_grade = grade
	_update_grade_styles()


func _update_grade_styles() -> void:
	for grade in _grade_buttons.size():
		var button := _grade_buttons[grade]
		var selected := grade == _grade
		FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG if selected else Color("#F4F8F9"), FillTheme.WHITE if selected else FillTheme.INK, 14)
		FillTheme.style_button_text(button, 14, FillTheme.WHITE if selected else FillTheme.INK)


func _on_primary_pressed() -> void:
	SFXManager.play_pop()
	var name := _name_edit.text.strip_edges()
	SaveManager.complete_profile_setup(name, "custom", _grade, _config)
	completed.emit()


func _on_cancel_pressed() -> void:
	SFXManager.play_click()
	cancelled.emit()
