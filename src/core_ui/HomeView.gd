extends Control

const PROFILE_SCENE := preload("res://src/core_ui/ProfileSetup.tscn")
const GRADE_SELECTOR_SCENE := preload("res://src/core_ui/GradeSelector.tscn")
const COMING_SOON_SCENE := preload("res://src/core_ui/ComingSoonView.tscn")
const PIN_DIALOG_SCENE := preload("res://src/parent_zone/PinDialog.tscn")
const PIN_SETUP_SCENE := preload("res://src/parent_zone/PinSetup.tscn")
const ADULT_MATH_SCENE := preload("res://src/parent_zone/AdultMathReset.tscn")
const PARENT_DASHBOARD_SCENE := preload("res://src/parent_zone/ParentDashboard.tscn")
const MINIGAME_HUB_SCENE := preload("res://src/core_ui/MinigameHub.tscn")
const REVIEW_SCENE := preload("res://src/core_ui/ReviewRunner.tscn")
const STICKER_SCENE := preload("res://src/core_ui/StickerAlbum.tscn")
const MY_LESSONS_SCENE := preload("res://src/core_ui/MyLessonsView.tscn")

const ICON_COIN := preload("res://assets/ui/icon_coin.png")
const ICON_GAMEPAD := preload("res://assets/ui/icon_gamepad.png")
const ICON_LOCK := preload("res://assets/ui/icon_lock.png")
const ICON_STAR := preload("res://assets/ui/pictures/dinge/stern.png")
const ICON_LEMON := preload("res://assets/ui/icon_lemon.png")
const BG_TEXTURE := preload("res://assets/ui/home/home_bg_garden_mainmenu_bleed.webp")

const ATTENTION_ORDER := [
	"fill_deutsch",
	"fill_code",
	"fill_english",
	"fill_medienkompetenz",
	"fill_sachunterricht",
	"fill_math",
]

# Vorerst nur visuell aus: Die Daten bleiben für Tooltip/Barrierefreiheit da.
const SHOW_SIGN_PROGRESS := false

const ICON_DEUTSCH := preload("res://assets/ui/home/icons/animated/deutsch.png")
const ICON_ENGLISCH := preload("res://assets/ui/home/icons/animated/englisch.png")
const ICON_MATHE := preload("res://assets/ui/home/icons/animated/mathe.png")
const ICON_CODE := preload("res://assets/ui/home/icons/animated/code_small.png")
const ICON_SACH := preload("res://assets/ui/home/icons/animated/sach.png")
const ICON_MEDIEN := preload("res://assets/ui/home/icons/animated/medien.png")

const FILL_RECT := Rect2(330, 360, 170, 190)

var _stage: Control
var _fill: Button
var _fill_speech_text := "Weiter mit Mathe?"
var _continue_button: HomeSignOverlay
var _daily_section: Control
var _daily_segments: Array[PanelContainer] = []
var _daily_label: Label
var _review_button: Button
var _sticker_quick: Button
var _sticker_new_badge: Label
var _play_quick: Button
var _coin_label: Label
var _profile_button: Button
var _profile_avatar: TextureRect
var _profile_name: Label
var _profile_grade: Label
var _world_buttons: Dictionary = {}
var _world_layout: Dictionary = {}
var _lessons_button: HomeSignOverlay
var _attention_timer: Timer
var _attention_tween: Tween
var _overlay: Control
var _next_subject_id := "fill_math"
var _next_grade := -1
var _profile_edit_mode := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _overlay != null:
			_close_overlay()
		else:
			get_tree().quit()
	elif what == NOTIFICATION_VISIBILITY_CHANGED:
		if is_visible_in_tree():
			call_deferred("_refresh_all")
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("_refresh_all")


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build_background()
	_build_stage()
	_build_scene()
	_build_hud()
	_build_world_buttons()
	_build_lessons_sign()
	_build_cta()
	_build_attention_timer()
	_layout()
	resized.connect(_layout)
	CoinManager.coins_changed.connect(_on_coins_changed)
	SaveManager.data_saved.connect(_refresh_all)
	SaveManager.data_loaded.connect(_refresh_all)
	SaveManager.data_reset.connect(_refresh_all)
	ReviewManager.review_changed.connect(_refresh_all)
	RewardManager.rewards_changed.connect(_refresh_all)
	FuehrerscheinManager.changed.connect(_refresh_all)
	TaskLibrary.changed.connect(_refresh_lessons_sign)
	ContentPacks.changed.connect(_refresh_lessons_sign)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	_refresh_all()
	if LessonLaunchManager.should_reopen_catalog():
		call_deferred("_open_my_lessons_overlay")
	if not SaveManager.is_profile_onboarded():
		_show_profile_setup(false)


func _open_my_lessons_overlay() -> void:
	var view := _open_overlay(MY_LESSONS_SCENE) as MyLessonsView
	if view == null:
		return
	view.back_requested.connect(_close_overlay)
	view.lesson_selected.connect(_on_my_lesson_selected)


func _build_background() -> void:
	var fill := ColorRect.new()
	fill.color = FillTheme.SKY
	fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fill)


func _build_stage() -> void:
	_stage = Control.new()
	_stage.name = "Stage"
	_stage.custom_minimum_size = Vector2(1280, 720)
	_stage.size = Vector2(1280, 720)
	_stage.clip_contents = false
	add_child(_stage)
	# Die Bühne bleibt der 1280×720-Sicherheitsbereich. Der übergroße
	# Hintergrund reicht an allen Seiten darüber hinaus und füllt so auch
	# 16:10-, 4:3- und 20:9-Bildschirme ohne doppelte Bildkanten.
	var background := TextureRect.new()
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.texture = BG_TEXTURE
	background.position = Vector2(-224, -126)
	background.size = Vector2(1728, 972)
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.material = PaperEffects.make_grain_material(0.018, 8.0, 0.0)
	_stage.add_child(background)


func _build_scene() -> void:
	# Fill ist in der gebackenen Bühne enthalten; nur die Klickfläche bleibt.
	_fill = Button.new()
	_fill.name = "Fill"
	_fill.position = FILL_RECT.position
	_fill.size = FILL_RECT.size
	_fill.focus_mode = Control.FOCUS_ALL
	_fill.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_fill.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	_fill.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
	_fill.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
	_fill.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_fill.tooltip_text = "Fill vorlesen"
	_fill.accessibility_name = "Fill vorlesen"
	_fill.pressed.connect(_on_fill_pressed)
	_stage.add_child(_fill)


func _build_hud() -> void:
	var bar := PanelContainer.new()
	bar.name = "HudBar"
	bar.position = Vector2(20, 10)
	bar.size = Vector2(1240, 78)
	var bar_style := _paper_style(Color(0.996, 0.992, 0.976, 0.97), 39, 0, 0)
	bar_style.border_color = Color("#E7D9B6")
	bar_style.border_width_left = 2
	bar_style.border_width_right = 2
	bar_style.border_width_top = 2
	bar_style.border_width_bottom = 2
	bar_style.shadow_size = 8
	bar_style.shadow_offset = Vector2(0, 4)
	bar.add_theme_stylebox_override("panel", bar_style)
	_stage.add_child(bar)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	bar.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	margin.add_child(row)
	_build_profile_widget(row)
	_build_daily_widget(row)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	_build_right_widget(row)


func _build_profile_widget(parent: HBoxContainer) -> void:
	_profile_button = Button.new()
	_profile_button.custom_minimum_size = Vector2(260, 64)
	_profile_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_profile_button.focus_mode = Control.FOCUS_ALL
	_profile_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_profile_button.tooltip_text = "Profil bearbeiten"
	_profile_button.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(1, 1, 1, 0), 28, 6, 2))
	_profile_button.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color(1, 1, 1, 0.55), 28, 6, 2))
	_profile_button.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color("#FFE9A3"), 28, 6, 2))
	_profile_button.add_theme_stylebox_override("focus", FillTheme.focus_style(28))
	_profile_button.pressed.connect(_on_profile_pressed)
	parent.add_child(_profile_button)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 6.0
	row.offset_right = -6.0
	row.offset_top = 4.0
	row.offset_bottom = -4.0
	row.add_theme_constant_override("separation", 9)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_button.add_child(row)
	var avatar_panel := PanelContainer.new()
	avatar_panel.custom_minimum_size = Vector2(52, 52)
	avatar_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 23, 0, 0))
	row.add_child(avatar_panel)
	_profile_avatar = TextureRect.new()
	_profile_avatar.custom_minimum_size = Vector2(52, 52)
	_profile_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_profile_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_profile_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_panel.add_child(_profile_avatar)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	_profile_name = Label.new()
	_profile_name.clip_text = true
	FillTheme.style_title(_profile_name, 19, FillTheme.TEAL_DEEP)
	text_box.add_child(_profile_name)
	_profile_grade = Label.new()
	FillTheme.style_label(_profile_grade, 12, FillTheme.MUTED, false)
	text_box.add_child(_profile_grade)


func _build_daily_widget(parent: HBoxContainer) -> void:
	_daily_section = HBoxContainer.new()
	_daily_section.custom_minimum_size = Vector2(300, 64)
	_daily_section.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_daily_section.add_theme_constant_override("separation", 8)
	parent.add_child(_daily_section)
	var lemon := TextureRect.new()
	lemon.custom_minimum_size = Vector2(26, 26)
	lemon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lemon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lemon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lemon.texture = ICON_LEMON
	lemon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_daily_section.add_child(lemon)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_theme_constant_override("separation", 2)
	_daily_section.add_child(box)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 4)
	box.add_child(header)
	var title := Label.new()
	title.text = "Tagesziel"
	FillTheme.style_title(title, 13, FillTheme.TEAL_DEEP)
	header.add_child(title)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)
	_daily_label = Label.new()
	FillTheme.style_title(_daily_label, 13, FillTheme.TEAL_DEEP)
	header.add_child(_daily_label)
	var segments := HBoxContainer.new()
	segments.add_theme_constant_override("separation", 2)
	box.add_child(segments)
	for index in SaveManager.get_daily_goal():
		var segment := PanelContainer.new()
		segment.custom_minimum_size = Vector2(0, 13)
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		segments.add_child(segment)
		_daily_segments.append(segment)


func _bar_icon_style(alpha: float) -> StyleBoxFlat:
	var style := FillTheme.rounded_style(Color(1, 1, 1, alpha), 32, 0, 0)
	style.border_color = Color("#E7D9B6")
	style.border_width_left = 1
	style.border_width_right = 1
	style.border_width_top = 1
	style.border_width_bottom = 1
	return style


func _build_right_widget(parent: HBoxContainer) -> void:
	var right := HBoxContainer.new()
	right.add_theme_constant_override("separation", 12)
	right.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(right)
	var coin_pill := PanelContainer.new()
	coin_pill.custom_minimum_size = Vector2(84, 64)
	coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coin_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_pill.tooltip_text = "Münzen"
	var coin_style := FillTheme.rounded_style(Color(1, 1, 1, 0.82), 32, 12, 6)
	coin_style.border_color = Color("#E7D9B6")
	coin_style.border_width_left = 1
	coin_style.border_width_right = 1
	coin_style.border_width_top = 1
	coin_style.border_width_bottom = 1
	coin_pill.add_theme_stylebox_override("panel", coin_style)
	right.add_child(coin_pill)
	var coin_row := HBoxContainer.new()
	coin_row.alignment = BoxContainer.ALIGNMENT_CENTER
	coin_row.add_theme_constant_override("separation", 6)
	coin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_pill.add_child(coin_row)
	var coin_icon := TextureRect.new()
	coin_icon.custom_minimum_size = Vector2(24, 24)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.texture = ICON_COIN
	coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_row.add_child(coin_icon)
	_coin_label = Label.new()
	FillTheme.style_title(_coin_label, 20, FillTheme.INK)
	coin_row.add_child(_coin_label)
	_sticker_quick = _make_bar_icon_button(ICON_STAR, "Sticker", _on_sticker_pressed)
	right.add_child(_sticker_quick)
	_sticker_new_badge = Label.new()
	_sticker_new_badge.position = Vector2(42, -2)
	_sticker_new_badge.size = Vector2(24, 24)
	_sticker_new_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sticker_new_badge.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_sticker_new_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sticker_new_badge.add_theme_font_override("font", FillTheme.bold_font())
	_sticker_new_badge.add_theme_font_size_override("font_size", 12)
	_sticker_new_badge.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	_sticker_new_badge.add_theme_stylebox_override("normal", FillTheme.rounded_style(FillTheme.LEMON, 12, 0, 0))
	_sticker_new_badge.visible = false
	_sticker_quick.add_child(_sticker_new_badge)
	_play_quick = _make_bar_icon_button(ICON_GAMEPAD, "Spielplatz", _on_play_pressed)
	right.add_child(_play_quick)
	_review_button = Button.new()
	_review_button.text = "↻"
	_review_button.custom_minimum_size = Vector2(64, 64)
	_review_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_review_button.focus_mode = Control.FOCUS_ALL
	_review_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_review_button.tooltip_text = "Falsche Aufgaben wiederholen"
	_review_button.accessibility_name = "Falsche Aufgaben wiederholen"
	_review_button.add_theme_stylebox_override("normal", _bar_icon_style(0.55))
	_review_button.add_theme_stylebox_override("hover", _bar_icon_style(0.85))
	_review_button.add_theme_stylebox_override("pressed", _bar_icon_style(0.95))
	_review_button.add_theme_stylebox_override("focus", FillTheme.focus_style(32))
	FillTheme.style_button_text(_review_button, 26, FillTheme.TEAL_DEEP)
	_review_button.pressed.connect(_on_review_pressed)
	_review_button.visible = false
	right.add_child(_review_button)
	var parent_button := Button.new()
	parent_button.custom_minimum_size = Vector2(160, 64)
	parent_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent_button.text = "  Eltern"
	parent_button.icon = ICON_LOCK
	parent_button.focus_mode = Control.FOCUS_ALL
	parent_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(parent_button, Color(1, 1, 1, 0.9), FillTheme.TEAL_DEEP, 32)
	FillTheme.style_button_text(parent_button, 16, FillTheme.TEAL_DEEP)
	parent_button.pressed.connect(_on_parent_pressed)
	right.add_child(parent_button)


func _make_bar_icon_button(icon: Texture2D, label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(64, 64)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label
	button.accessibility_name = label
	button.add_theme_stylebox_override("normal", _bar_icon_style(0.55))
	button.add_theme_stylebox_override("hover", _bar_icon_style(0.85))
	button.add_theme_stylebox_override("pressed", _bar_icon_style(0.95))
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(32))
	button.pressed.connect(callback)
	var icon_rect := TextureRect.new()
	icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon_rect.offset_left = 8.0
	icon_rect.offset_top = 8.0
	icon_rect.offset_right = -8.0
	icon_rect.offset_bottom = -8.0
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.texture = icon
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(icon_rect)
	return button


func _world_button_configs() -> Dictionary:
	# Die Fächer-Beschriftungen sind vorerst nur für Tooltip und
	# Barrierefreiheit aktiv. Zum Wiedereinblenden genügt pro Schild
	# "show_label": true (die Label-Rechtecke bleiben erhalten).
	return {
		"fill_deutsch": {
			"subject_id": "fill_deutsch",
			"label": "Deutsch",
			"show_label": false,
			"icon": ICON_DEUTSCH,
			"position": Vector2(330, 173),
			"size": Vector2(121, 70),
			"accent": Color("#A9563F"),
			"content_rect": Rect2(10, 7, 108, 58),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(12, 4, 108, 60),
			"icon_rect_with_label": Rect2(35, 0, 51, 34),
			"label_rect": Rect2(10, 38, 108, 23),
			"label_size": 18,
			"progress_rect": Rect2(14, 56, 100, 3),
			"hover_kind": "pulse"
		},
		"fill_english": {
			"subject_id": "fill_english",
			"label": "Englisch",
			"show_label": false,
			"icon": ICON_ENGLISCH,
			"position": Vector2(1055, 335),
			"size": Vector2(120, 110),
			"accent": Color("#3D6F9E"),
			"content_rect": Rect2(14, 15, 94, 75),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(26, 13, 68, 68),
			"icon_rect_with_label": Rect2(38, 10, 44, 44),
			"label_rect": Rect2(14, 55, 94, 23),
			"label_size": 17,
			"progress_rect": Rect2(27, 74, 68, 3),
			"hover_kind": "pulse"
		},
		"fill_math": {
			"subject_id": "fill_math",
			"label": "Mathe",
			"show_label": false,
			"icon": ICON_MATHE,
			"position": Vector2(20, 190),
			"size": Vector2(160, 145),
			"accent": Color("#2F7D86"),
			"content_rect": Rect2(32, 12, 98, 108),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(41, 34, 64, 68),
			"icon_rect_with_label": Rect2(56, 15, 48, 48),
			"label_rect": Rect2(32, 68, 98, 28),
			"label_size": 20,
			"progress_rect": Rect2(41, 96, 80, 3),
			"hover_kind": "pulse"
		},
		"fill_code": {
			"subject_id": "fill_code",
			"label": "Code",
			"spoken_label": "Programmieren",
			"show_label": false,
			"icon": ICON_CODE,
			"position": Vector2(1070, 225),
			"size": Vector2(110, 75),
			"accent": Color("#5B4B7A"),
			"content_rect": Rect2(15, 15, 77, 32),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(32, 19, 38, 32),
			"icon_rect_with_label": Rect2(15, 18, 26, 26),
			"label_rect": Rect2(41, 19, 49, 24),
			"label_size": 17,
			"progress_rect": Rect2(28, 45, 50, 2),
			"hover_kind": "spin"
		},
		"fill_sachunterricht": {
			"subject_id": "fill_sachunterricht",
			"label": "Sach-\nunterricht",
			"spoken_label": "Sachunterricht",
			"show_label": false,
			"icon": ICON_SACH,
			"position": Vector2(183, 428),
			"size": Vector2(155, 117),
			"accent": Color("#4F6B3A"),
			"content_rect": Rect2(22, 10, 125, 97),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(44, 31, 88, 88),
			"icon_rect_with_label": Rect2(61, 22, 30, 30),
			"label_rect": Rect2(22, 56, 125, 42),
			"label_size": 16,
			"progress_rect": Rect2(32, 88, 105, 3),
			"hover_kind": "pulse"
		},
		"fill_medienkompetenz": {
			"subject_id": "fill_medienkompetenz",
			"label": "Medien",
			"show_label": false,
			"icon": ICON_MEDIEN,
			"position": Vector2(1005, 440),
			"size": Vector2(160, 170),
			"accent": Color("#6B4B7A"),
			"content_rect": Rect2(13, 10, 127, 97),
			"medallion_rect": Rect2(),
			"icon_rect": Rect2(23, 5, 104, 86),
			"icon_rect_with_label": Rect2(49, 1, 62, 50),
			"label_rect": Rect2(13, 58, 127, 28),
			"label_size": 19,
			"progress_rect": Rect2(31, 82, 90, 3),
			"hover_kind": "glint"
		}
	}


func _build_world_buttons() -> void:
	_world_layout = _world_button_configs()
	_world_buttons.clear()
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		var config_value: Variant = _world_layout.get(subject_id, null)
		if not (config_value is Dictionary):
			continue
		var config: Dictionary = config_value as Dictionary
		if not SHOW_SIGN_PROGRESS:
			config["progress_rect"] = Rect2()
		var button := HomeSignOverlay.new()
		button.setup(config)
		button.position = config.get("position", Vector2(20, 200))
		button.size = config.get("size", Vector2(200, 200))
		button.pressed.connect(_on_location_pressed.bind(subject_id))
		button.pressed.connect(_on_world_button_interacted)
		button.mouse_entered.connect(_on_world_button_interacted)
		button.focus_entered.connect(_on_world_button_interacted)
		_stage.add_child(button)
		_world_buttons[subject_id] = button


func _build_lessons_sign() -> void:
	var config := {
		"subject_id": "__lessons",
		"label": "Lektionen",
		"icon": null,
		"position": Vector2(1008, 552),
		"size": Vector2(148, 46),
		"accent": Color("#6B4B7A"),
		"content_rect": Rect2(10, 6, 128, 34),
		"medallion_rect": Rect2(),
		"icon_rect": Rect2(),
		"label_rect": Rect2(10, 14, 128, 30),
		"label_size": 16,
		"label_rotation_degrees": 5.0,
		"hover_kind": "glint"
	}
	_lessons_button = HomeSignOverlay.new()
	_lessons_button.setup(config)
	_lessons_button.position = config.get("position", Vector2(1008, 552))
	_lessons_button.size = config.get("size", Vector2(148, 46))
	_lessons_button.z_index = 2
	_lessons_button.pressed.connect(_on_my_lessons_pressed)
	_stage.add_child(_lessons_button)


func _build_cta() -> void:
	var config := {
		"subject_id": "__cta",
		"label": "Weiter: Mathe",
		"icon": null,
		"position": Vector2(430, 500),
		"size": Vector2(420, 220),
		"accent": Color("#46603A"),
		"content_rect": Rect2(80, 44, 300, 100),
		"icon_rect": Rect2(),
		"label_rect": Rect2(80, 49, 300, 90),
		"label_size": 22,
		"text_color": Color("#2E4A2A"),
		"progress_rect": Rect2(),
		"hover_kind": "pulse"
	}
	_continue_button = HomeSignOverlay.new()
	_continue_button.setup(config)
	_continue_button.position = config.get("position", Vector2(430, 500))
	_continue_button.size = config.get("size", Vector2(420, 220))
	_continue_button.pressed.connect(_on_continue_pressed)
	_continue_button.mouse_entered.connect(_on_world_button_interacted)
	_continue_button.focus_entered.connect(_on_world_button_interacted)
	_stage.add_child(_continue_button)


func _build_attention_timer() -> void:
	_attention_timer = Timer.new()
	_attention_timer.one_shot = true
	_attention_timer.wait_time = 5.0
	_attention_timer.timeout.connect(_start_attention_loop)
	add_child(_attention_timer)
	_attention_timer.start(1.5)


func _on_world_button_interacted() -> void:
	_pause_attention()
	if _attention_timer != null:
		_attention_timer.start(5.0)


func _pause_attention() -> void:
	if _attention_tween != null and _attention_tween.is_valid():
		_attention_tween.kill()
	_attention_tween = null
	for value in _world_buttons.values():
		var button := value as HomeSignOverlay
		if button != null:
			button.cancel_showcase()
			button.reset_label_scale()


func _start_attention_loop() -> void:
	if SaveManager.is_reduced_motion() or _overlay != null:
		return
	_pause_attention()
	_attention_tween = create_tween().set_loops()
	_attention_tween.tween_interval(0.8)
	for subject_id in ATTENTION_ORDER:
		_attention_tween.tween_callback(_play_world_showcase.bind(subject_id))
		_attention_tween.tween_interval(1.35)
	_attention_tween.tween_interval(4.2)


func _play_world_showcase(subject_id: String) -> void:
	var button := _world_buttons.get(subject_id) as HomeSignOverlay
	if button != null:
		button.play_showcase()


func _paper_style(color: Color, radius: int, margin_x: int, margin_y: int) -> StyleBoxFlat:
	var style := FillTheme.rounded_style(color, radius, margin_x, margin_y)
	style.shadow_color = Color(0.14, 0.29, 0.22, 0.16)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 3)
	return style


func _layout() -> void:
	if _stage == null:
		return
	var safe := LayoutManager.safe_insets(size)
	var available := Vector2(
		maxf(1.0, size.x - safe.x - safe.z),
		maxf(1.0, size.y - safe.y - safe.w)
	)
	var scale_factor := minf(available.x / 1280.0, available.y / 720.0)
	_stage.scale = Vector2(scale_factor, scale_factor)
	_stage.position = Vector2(safe.x, safe.y) + (available - Vector2(1280, 720) * scale_factor) * 0.5
	for subject_id in _world_buttons.keys():
		var button := _world_buttons[subject_id] as HomeSignOverlay
		var config_value: Variant = _world_layout.get(subject_id, null)
		if button == null or not (config_value is Dictionary):
			continue
		var config: Dictionary = config_value as Dictionary
		button.position = config.get("position", Vector2(20, 200))
		button.size = config.get("size", Vector2(200, 200))


func _refresh_all() -> void:
	if _profile_name == null:
		return
	_refresh_profile()
	_refresh_coins()
	_refresh_next()
	_refresh_world_buttons()
	_refresh_daily()
	_refresh_lessons_sign()
	_refresh_sticker_badge()


func _refresh_sticker_badge() -> void:
	if _sticker_new_badge == null or _sticker_quick == null:
		return
	var new_count := RewardManager.get_new_sticker_count()
	_sticker_new_badge.visible = new_count > 0
	_sticker_new_badge.text = str(mini(new_count, 9))
	_sticker_quick.tooltip_text = "Sticker" if new_count <= 0 else "Sticker – %d neu" % new_count
	_sticker_quick.accessibility_name = _sticker_quick.tooltip_text


func _refresh_profile() -> void:
	var profile := SaveManager.get_profile()
	_profile_name.text = SaveManager.get_profile_name()
	_profile_grade.text = FuehrerscheinManager.get_grade_label(SaveManager.get_selected_grade())
	_profile_avatar.texture = AvatarComposer.texture_for_profile(profile)


func _refresh_coins() -> void:
	_coin_label.text = str(CoinManager.get_coins())


func _refresh_next() -> void:
	var last_lesson := SaveManager.get_last_lesson()
	var last_subject := str(last_lesson.get("subject_id", "")).strip_edges()
	if not last_subject.is_empty() and SubjectRegistry.has_subject(last_subject) and SubjectRegistry.is_active(last_subject):
		_next_subject_id = last_subject
	else:
		_next_subject_id = AnalyticsManager.get_last_subject_id()
		if _next_subject_id.is_empty() or not SubjectRegistry.has_subject(_next_subject_id) or not SubjectRegistry.is_active(_next_subject_id):
			var subjects := SubjectRegistry.get_active_subjects()
			_next_subject_id = str(subjects[0].get("id", "fill_math")) if not subjects.is_empty() else "fill_math"
	var fallback_grade := SaveManager.get_selected_grade()
	var stored_grade := int(last_lesson.get("grade", fallback_grade)) if str(last_lesson.get("subject_id", "")) == _next_subject_id else fallback_grade
	_next_grade = _supported_grade(_next_subject_id, stored_grade)
	var section_index := SaveManager.get_section_index(_next_subject_id, _next_grade)
	var section_title := SubjectRegistry.get_section_title(_next_subject_id, _next_grade, section_index).strip_edges()
	var display_name := FillTheme.subject_display_name(_next_subject_id, _subject_name(_next_subject_id))
	var shown_title := section_title
	if shown_title.length() > 22:
		shown_title = shown_title.substr(0, 20).strip_edges() + "…"
	if shown_title.is_empty():
		shown_title = display_name
	_fill_speech_text = "Weiter mit %s – %s?" % [display_name, section_title] if not section_title.is_empty() else "Weiter mit %s?" % display_name
	var continue_tooltip := "%s · %s" % [display_name, section_title] if not section_title.is_empty() else display_name
	_continue_button.set_label_text("Weiter: %s" % shown_title, continue_tooltip)
	_fill.tooltip_text = "Fill vorlesen: %s" % _fill_speech_text
	_fill.accessibility_name = _fill.tooltip_text


func _refresh_world_buttons() -> void:
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		var button := _world_buttons.get(subject_id) as HomeSignOverlay
		if button == null:
			continue
		var grade := _supported_grade(subject_id, SaveManager.get_selected_grade())
		var scheme := FuehrerscheinManager.get_scheme_for_subject(subject_id)
		var done := 0
		var total := 0
		if not scheme.is_empty():
			var progress := FuehrerscheinManager.get_level_progress(str(scheme.get("id", "")), grade)
			done = int(progress.get("completed", 0))
			total = int(progress.get("total", 0))
		else:
			done = SaveManager.get_section_index(subject_id, grade)
			total = SubjectRegistry.get_section_count(subject_id, grade)
		if total <= 0:
			total = 10
		button.set_progress(mini(done, total), total, subject_id == _next_subject_id)


func _refresh_lessons_sign() -> void:
	if _lessons_button == null:
		return
	var count: int = int(LessonLaunchManager.get_counts(false).get("all", 0))
	_lessons_button.tooltip_text = "Meine Lektionen (%d)" % int(count)
	_lessons_button.accessibility_name = "Meine Lektionen öffnen, %d gespeichert" % int(count)


func _refresh_daily() -> void:
	var stats := SaveManager.get_daily_stats()
	var goal := SaveManager.get_daily_goal()
	var done := mini(int(stats.get("questions", 0)), goal)
	_daily_label.text = "%d/%d" % [done, goal]
	for index in _daily_segments.size():
		var filled := index < done
		var style := FillTheme.rounded_style(FillTheme.LEMON if filled else Color("#F3E9CC"), 5, 0, 0)
		style.border_color = Color("#E0C372") if filled else Color("#E7D9B6")
		style.border_width_left = 1 if not filled else 0
		style.border_width_right = 1 if not filled else 0
		style.border_width_top = 1 if not filled else 0
		style.border_width_bottom = 1 if not filled else 0
		_daily_segments[index].add_theme_stylebox_override("panel", style)
	_daily_section.tooltip_text = "Tagesziel: %d von %d Aufgaben geschafft." % [done, goal]
	var due := ReviewManager.get_due_count()
	_review_button.visible = due > 0
	_review_button.text = "↻"
	_review_button.tooltip_text = "Falsche Aufgaben wiederholen (%d)" % due
	_review_button.accessibility_name = "Falsche Aufgaben wiederholen (%d)" % due


func _supported_grade(subject_id: String, grade: int) -> int:
	if SubjectRegistry.is_grade_supported(subject_id, grade):
		return clampi(grade, 0, 4)
	return SubjectRegistry.nearest_supported_grade(subject_id, grade)


func _subject_name(subject_id: String) -> String:
	var subject := SubjectRegistry.get_subject(subject_id)
	return str(subject.get("display_name", subject_id))


func _on_location_pressed(subject_id: String) -> void:
	SFXManager.play_pop()
	var subject := SubjectRegistry.get_subject(subject_id)
	if subject.is_empty():
		return
	if not SubjectRegistry.is_active(subject_id):
		_show_coming_soon(_subject_name(subject_id))
		return
	var scheme := FuehrerscheinManager.get_scheme_for_subject(subject_id)
	if not scheme.is_empty():
		FuehrerscheinManager.active_scheme_id = str(scheme.get("id", "medien"))
		SceneTransition.change_scene(FuehrerscheinManager.get_view_scene_path())
		return
	SceneTransition.run_wipe(_open_grade_selector.bind(subject))


func _open_grade_selector(subject: Dictionary) -> void:
	var selector := _open_overlay(GRADE_SELECTOR_SCENE) as GradeSelector
	if selector == null:
		return
	selector.setup(subject)
	selector.back_requested.connect(_close_overlay)
	selector.start_requested.connect(_on_lesson_started)


func _on_continue_pressed() -> void:
	SFXManager.play_pop()
	var grade := _next_grade if _next_grade >= 0 else _supported_grade(_next_subject_id, SaveManager.get_selected_grade())
	_start_subject(_next_subject_id, grade)


func _on_lesson_started(subject_id: String, grade: int) -> void:
	_close_overlay()
	_start_subject(subject_id, grade)


func _start_subject(subject_id: String, grade: int) -> void:
	SaveManager.set_selected_grade(grade)
	var scene_path := SubjectRegistry.get_scene_path(subject_id)
	if not scene_path.is_empty() and ResourceLoader.exists(scene_path):
		SceneTransition.change_scene(scene_path)
		return
	_show_coming_soon(_subject_name(subject_id), "Die Aufgaben für dieses Fach werden gerade vorbereitet.")


func _on_profile_pressed() -> void:
	SFXManager.play_click()
	_show_profile_setup(true)


func _show_profile_setup(is_edit: bool) -> void:
	_profile_edit_mode = is_edit
	var profile := _open_overlay(PROFILE_SCENE) as ProfileSetup
	if profile == null:
		return
	profile.configure(is_edit)
	profile.completed.connect(_on_profile_completed)
	profile.cancelled.connect(_close_overlay)


func _on_profile_completed() -> void:
	_close_overlay()
	_refresh_all()
	if _profile_edit_mode:
		_show_toast("Profil gespeichert.")
	else:
		_show_toast("Willkommen, %s!" % SaveManager.get_profile_name())


func _on_fill_pressed() -> void:
	SFXManager.play_click()
	TTSManager.speak(_fill_speech_text, "de")
	var tween := create_tween()
	tween.tween_property(_fill, "scale", Vector2(1.06, 1.06), 0.1)
	tween.tween_property(_fill, "scale", Vector2.ONE, 0.18)


func _on_my_lessons_pressed() -> void:
	SFXManager.play_pop()
	SceneTransition.run_wipe(_open_my_lessons_overlay)


func _on_my_lesson_selected(entry: Dictionary) -> void:
	if not LessonLaunchManager.start_lesson(entry):
		_show_toast("Diese Lektion konnte nicht gestartet werden.")


func _on_sticker_pressed() -> void:
	SFXManager.play_click()
	var album := _open_overlay(STICKER_SCENE) as StickerAlbum
	if album == null:
		return
	album.back_requested.connect(_close_overlay)


func _on_play_pressed() -> void:
	SFXManager.play_click()
	var hub := _open_overlay(MINIGAME_HUB_SCENE) as MinigameHub
	if hub == null:
		return
	hub.back_requested.connect(_close_overlay)
	hub.game_selected.connect(_on_minigame_selected)


func _on_minigame_selected(game_id: String, scene_path: String) -> void:
	_close_overlay()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		_show_toast("Dieses Mini-Spiel wird gerade vorbereitet.")
		return
	# Die Wimmelwelt nutzt den ganzen Bildschirm statt des TV-Gehäuses.
	if game_id == "wimmelwelt":
		SceneTransition.change_scene(scene_path)
		return
	MinigameCabinet.pending_game_path = scene_path
	SceneTransition.change_scene("res://src/core_ui/MinigameCabinet.tscn")


func _on_review_pressed() -> void:
	SFXManager.play_click()
	var runner := _open_overlay(REVIEW_SCENE) as ReviewRunner
	if runner == null:
		return
	runner.back_requested.connect(_close_overlay)


func _on_parent_pressed() -> void:
	SFXManager.play_click()
	if SaveManager.is_pin_set():
		_show_pin_dialog()
	else:
		_show_pin_setup(false)


func _show_pin_dialog() -> void:
	var dialog := _open_overlay(PIN_DIALOG_SCENE) as PinDialog
	if dialog == null:
		return
	dialog.unlocked.connect(_on_parent_unlocked)
	dialog.cancelled.connect(_close_overlay)
	dialog.reset_requested.connect(_show_adult_math)


func _show_pin_setup(is_reset: bool) -> void:
	var setup := _open_overlay(PIN_SETUP_SCENE) as PinSetup
	if setup == null:
		return
	setup.configure(is_reset)
	setup.completed.connect(_on_parent_unlocked)
	setup.cancelled.connect(_close_overlay)


func _show_adult_math() -> void:
	var math_reset := _open_overlay(ADULT_MATH_SCENE) as AdultMathReset
	if math_reset == null:
		return
	math_reset.verified.connect(_on_adult_math_verified)
	math_reset.cancelled.connect(_on_adult_math_cancelled)


func _on_adult_math_verified() -> void:
	_show_pin_setup(true)


func _on_adult_math_cancelled() -> void:
	if SaveManager.is_pin_set():
		_show_pin_dialog()
	else:
		_close_overlay()


func _on_parent_unlocked() -> void:
	_close_overlay()
	var dashboard := _open_overlay(PARENT_DASHBOARD_SCENE) as ParentDashboard
	if dashboard != null:
		dashboard.back_requested.connect(_close_overlay)


func _show_coming_soon(subject_name: String, message: String = "Dieses Fach wird gerade vorbereitet!") -> void:
	var view := _open_overlay(COMING_SOON_SCENE) as ComingSoonView
	if view == null:
		return
	view.setup(subject_name, message)
	view.back_requested.connect(_close_overlay)


func _on_coins_changed(coins: int) -> void:
	if _coin_label == null:
		return
	_coin_label.text = str(coins)
	var pill := _coin_label.get_parent().get_parent() as Control
	if pill == null:
		return
	pill.pivot_offset = pill.size * 0.5
	var tween := create_tween()
	tween.tween_property(pill, "scale", Vector2(1.07, 1.07), 0.09)
	tween.tween_property(pill, "scale", Vector2.ONE, 0.16)


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	_show_toast("Vorlesen nicht verfügbar – lies den Text.")


func _open_overlay(scene: PackedScene) -> Control:
	_pause_attention()
	if _attention_timer != null:
		_attention_timer.stop()
	_close_overlay()
	var instance := scene.instantiate() as Control
	if instance == null:
		return null
	add_child(instance)
	instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	instance.z_index = 100
	_overlay = instance
	return instance


func _close_overlay() -> void:
	TTSManager.stop()
	if is_instance_valid(_overlay):
		_overlay.queue_free()
	_overlay = null
	if _attention_timer != null and is_inside_tree():
		_attention_timer.start(1.5)
	if _profile_name != null:
		_refresh_all()


func _show_toast(message: String) -> void:
	var toast := PanelContainer.new()
	toast.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL_DEEP, 18, 20, 10))
	toast.z_index = 200
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var label := Label.new()
	label.text = message
	FillTheme.style_label(label, 18, FillTheme.WHITE, false)
	toast.add_child(label)
	add_child(toast)
	await get_tree().process_frame
	toast.position = Vector2((size.x - toast.size.x) * 0.5, size.y - toast.size.y - 30.0)
	toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.2)
	tween.tween_property(toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback(toast.queue_free)
