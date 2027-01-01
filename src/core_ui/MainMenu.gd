extends Control

const SUBJECT_TILE_SCENE := preload("res://src/core_ui/SubjectTile.tscn")
const COMING_SOON_SCENE := preload("res://src/core_ui/ComingSoonView.tscn")
const GRADE_SELECTOR_SCENE := preload("res://src/core_ui/GradeSelector.tscn")
const PIN_DIALOG_SCENE := preload("res://src/parent_zone/PinDialog.tscn")
const PIN_SETUP_SCENE := preload("res://src/parent_zone/PinSetup.tscn")
const ADULT_MATH_SCENE := preload("res://src/parent_zone/AdultMathReset.tscn")
const PARENT_DASHBOARD_SCENE := preload("res://src/parent_zone/ParentDashboard.tscn")
const MINIGAME_HUB_SCENE := preload("res://src/core_ui/MinigameHub.tscn")
const REVIEW_SCENE := preload("res://src/core_ui/ReviewRunner.tscn")
const STICKER_SCENE := preload("res://src/core_ui/StickerAlbum.tscn")
const PROFILE_SCENE := preload("res://src/core_ui/ProfileSetup.tscn")

const ICON_COIN := preload("res://assets/ui/icon_coin.png")
const ICON_GAMEPAD := preload("res://assets/ui/icon_gamepad_gezeichnet.png")
const ICON_PARENT := preload("res://assets/ui/icon_parent.png")
const ICON_STAR := preload("res://assets/ui/icon_stern_gezeichnet.png")
const ICON_TROPHY := preload("res://assets/ui/icon_trophy.png")
const ICON_CALENDAR := preload("res://assets/ui/icon_calendar.png")
const ICON_PLAY := preload("res://assets/ui/icon_play.png")
const ICON_PLAY_WHITE := preload("res://assets/ui/icon_play_white.png")
const ICON_LOCK := preload("res://assets/ui/icon_lock_gezeichnet.png")
const FILL_HD := preload("res://assets/mascot/hd/fill_wave.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")

var _overlay: Control
var _fill_tween: Tween
var _coin_tween: Tween

var _root_vbox: VBoxContainer
var _content_margin: MarginContainer
var _layout_grid: GridContainer
var _left_column: VBoxContainer
var _sidebar: VBoxContainer
var _profile_button: Button
var _profile_avatar: TextureRect
var _profile_name: Label
var _profile_grade: Label
var _coin_label: Label
var _coin_pill: PanelContainer
var _play_button: Button
var _sticker_button: Button
var _parent_button: Button
var _fill_button: TextureButton
var _speech_bubble: PanelContainer
var _speech_label: Label
var _hero: PanelContainer
var _next_card: PanelContainer
var _next_icon: TextureRect
var _next_title: Label
var _next_subtitle: Label
var _next_progress: ProgressBar
var _next_progress_label: Label
var _continue_button: Button
var _subject_grid: GridContainer
var _subject_cards: Dictionary = {}
var _today_card: PanelContainer
var _daily_ring: DailyRing
var _daily_value: Label
var _daily_caption: Label
var _review_button: Button
var _sticker_card: PanelContainer
var _sticker_row: HBoxContainer
var _sticker_count_label: Label
var _next_subject_id := "fill_math"
var _profile_edit_mode := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _overlay != null:
			_close_overlay()
		else:
			get_tree().quit()


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build_background()
	_build_root()
	_build_header()
	_build_content()
	_on_resized()
	resized.connect(_on_resized)
	CoinManager.coins_changed.connect(_on_coins_changed)
	ReviewManager.review_changed.connect(_refresh_all)
	RewardManager.rewards_changed.connect(_refresh_all)
	SaveManager.data_saved.connect(_refresh_all)
	SaveManager.data_loaded.connect(_refresh_all)
	SaveManager.data_reset.connect(_refresh_all)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	_refresh_all()
	if not SaveManager.is_profile_onboarded():
		_show_profile_setup(false)


func _build_background() -> void:
	var background := ColorRect.new()
	background.color = FillTheme.OFF_WHITE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var warm := Panel.new()
	warm.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	warm.offset_left = -140.0
	warm.offset_top = -360.0
	warm.offset_right = 300.0
	warm.offset_bottom = 80.0
	warm.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var warm_style := FillTheme.rounded_style(Color("#FFF4C7"), 240, 0, 0)
	warm.add_theme_stylebox_override("panel", warm_style)
	add_child(warm)
	var cool := Panel.new()
	cool.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	cool.offset_left = -420.0
	cool.offset_top = -180.0
	cool.offset_right = 120.0
	cool.offset_bottom = 340.0
	cool.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var cool_style := FillTheme.rounded_style(Color("#E4F7F9"), 220, 0, 0)
	cool.add_theme_stylebox_override("panel", cool_style)
	add_child(cool)


func _build_root() -> void:
	_root_vbox = VBoxContainer.new()
	_root_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root_vbox.add_theme_constant_override("separation", 0)
	add_child(_root_vbox)


func _build_header() -> void:
	var header := PanelContainer.new()
	header.custom_minimum_size = Vector2(0, 72)
	header.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.HEADER_TEAL, 0, 0, 0))
	_root_vbox.add_child(header)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 7)
	margin.add_theme_constant_override("margin_bottom", 7)
	header.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	margin.add_child(row)
	_profile_button = Button.new()
	_profile_button.custom_minimum_size = Vector2(250, 58)
	_profile_button.focus_mode = Control.FOCUS_ALL
	_profile_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_profile_button.tooltip_text = "Profil bearbeiten"
	_style_transparent_button(_profile_button)
	_profile_button.pressed.connect(_on_profile_pressed)
	row.add_child(_profile_button)
	var profile_row := HBoxContainer.new()
	profile_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	profile_row.offset_left = 8.0
	profile_row.offset_top = 4.0
	profile_row.offset_right = -8.0
	profile_row.offset_bottom = -4.0
	profile_row.add_theme_constant_override("separation", 10)
	profile_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_profile_button.add_child(profile_row)
	var avatar_panel := PanelContainer.new()
	avatar_panel.custom_minimum_size = Vector2(48, 48)
	avatar_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	avatar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 24, 0, 0))
	profile_row.add_child(avatar_panel)
	_profile_avatar = TextureRect.new()
	_profile_avatar.custom_minimum_size = Vector2(48, 48)
	_profile_avatar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_profile_avatar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_profile_avatar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	avatar_panel.add_child(_profile_avatar)
	_profile_name = Label.new()
	_profile_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_profile_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_profile_name.clip_text = true
	_profile_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_profile_name, 23, FillTheme.WHITE)
	profile_row.add_child(_profile_name)
	var grade_pill := PanelContainer.new()
	grade_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grade_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grade_pill.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1, 1, 1, 0.18), 14, 10, 4))
	profile_row.add_child(grade_pill)
	_profile_grade = Label.new()
	_profile_grade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_profile_grade, 14, FillTheme.WHITE)
	grade_pill.add_child(_profile_grade)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(spacer)
	_coin_pill = PanelContainer.new()
	_coin_pill.custom_minimum_size = Vector2(86, 46)
	_coin_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_coin_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_pill.tooltip_text = "Münzen"
	_coin_pill.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 23, 12, 4))
	row.add_child(_coin_pill)
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", 6)
	coin_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_coin_pill.add_child(coin_row)
	var coin_icon := TextureRect.new()
	coin_icon.custom_minimum_size = Vector2(30, 30)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.texture = ICON_COIN
	FillTheme.apply_icon_filter(coin_icon, ICON_COIN)
	coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin_row.add_child(coin_icon)
	_coin_label = Label.new()
	_coin_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_coin_label, 20, FillTheme.INK)
	coin_row.add_child(_coin_label)
	_play_button = _make_header_button("Spielen", ICON_GAMEPAD, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 128)
	_play_button.pressed.connect(_on_game_pressed)
	row.add_child(_play_button)
	_sticker_button = _make_header_button("Sticker", ICON_STAR, FillTheme.WHITE, FillTheme.TEAL_DEEP, 120)
	_sticker_button.pressed.connect(_on_sticker_pressed)
	row.add_child(_sticker_button)
	_parent_button = _make_header_button("Eltern", ICON_LOCK, Color(1, 1, 1, 0.18), FillTheme.WHITE, 110)
	_parent_button.pressed.connect(_on_parent_pressed)
	row.add_child(_parent_button)


func _build_content() -> void:
	_content_margin = MarginContainer.new()
	_content_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content_margin.add_theme_constant_override("margin_left", 20)
	_content_margin.add_theme_constant_override("margin_top", 14)
	_content_margin.add_theme_constant_override("margin_right", 20)
	_content_margin.add_theme_constant_override("margin_bottom", 14)
	_root_vbox.add_child(_content_margin)
	_layout_grid = GridContainer.new()
	_layout_grid.name = "LayoutGrid"
	_layout_grid.columns = 2
	_layout_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_layout_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_layout_grid.add_theme_constant_override("h_separation", 12)
	_layout_grid.add_theme_constant_override("v_separation", 14)
	_content_margin.add_child(_layout_grid)
	_left_column = VBoxContainer.new()
	_left_column.name = "LeftColumn"
	_left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_left_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_left_column.add_theme_constant_override("separation", 8)
	_layout_grid.add_child(_left_column)
	_build_hero()
	var title := Label.new()
	title.text = "Deine Fächer"
	FillTheme.style_title(title, 22, FillTheme.TEAL_DEEP)
	_left_column.add_child(title)
	_subject_grid = GridContainer.new()
	_subject_grid.columns = 3
	_subject_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_subject_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_subject_grid.add_theme_constant_override("h_separation", 8)
	_subject_grid.add_theme_constant_override("v_separation", 8)
	_left_column.add_child(_subject_grid)
	_build_subject_cards()
	_build_sidebar()
	_layout_grid.add_child(_sidebar)


func _build_hero() -> void:
	_hero = PanelContainer.new()
	_hero.name = "Hero"
	_hero.custom_minimum_size = Vector2(0, 220)
	_hero.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_hero.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 24, 14, 8))
	_left_column.add_child(_hero)
	var hero_box := HBoxContainer.new()
	hero_box.add_theme_constant_override("separation", 16)
	_hero.add_child(hero_box)
	_fill_button = TextureButton.new()
	_fill_button.name = "FillButton"
	_fill_button.custom_minimum_size = Vector2(140, 140)
	_fill_button.texture_normal = FILL_HD
	_fill_button.ignore_texture_size = true
	_fill_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fill_button.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	_fill_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_fill_button.tooltip_text = "Fill vorlesen lassen"
	_fill_button.pressed.connect(_on_fill_pressed)
	hero_box.add_child(_fill_button)
	var speech_column := VBoxContainer.new()
	speech_column.custom_minimum_size = Vector2(220, 0)
	speech_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	speech_column.alignment = BoxContainer.ALIGNMENT_CENTER
	speech_column.add_theme_constant_override("separation", 8)
	hero_box.add_child(speech_column)
	_speech_bubble = PanelContainer.new()
	_speech_bubble.name = "SpeechBubble"
	_speech_bubble.mouse_filter = Control.MOUSE_FILTER_STOP
	_speech_bubble.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_speech_bubble.tooltip_text = "Vorlesen"
	_speech_bubble.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8F8FA"), 20, 14, 8))
	_speech_bubble.gui_input.connect(_on_speech_bubble_input)
	speech_column.add_child(_speech_bubble)
	_speech_label = Label.new()
	_speech_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_speech_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_speech_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_speech_label, 18, FillTheme.TEAL_DEEP)
	_speech_bubble.add_child(_speech_label)
	_next_card = PanelContainer.new()
	_next_card.name = "NextCard"
	_next_card.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_next_card.custom_minimum_size = Vector2(280, 0)
	_next_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#DDF4F7"), 20, 10, 6))
	hero_box.add_child(_next_card)
	var next_box := VBoxContainer.new()
	next_box.add_theme_constant_override("separation", 8)
	_next_card.add_child(next_box)
	var next_top := HBoxContainer.new()
	next_top.add_theme_constant_override("separation", 10)
	next_box.add_child(next_top)
	_next_icon = TextureRect.new()
	_next_icon.custom_minimum_size = Vector2(40, 40)
	_next_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_next_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_next_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	next_top.add_child(_next_icon)
	var next_text := VBoxContainer.new()
	next_text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	next_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_text.add_theme_constant_override("separation", 0)
	next_top.add_child(next_text)
	_next_title = Label.new()
	FillTheme.style_title(_next_title, 19, FillTheme.TEAL_DEEP)
	next_text.add_child(_next_title)
	_next_subtitle = Label.new()
	FillTheme.style_label(_next_subtitle, 12, FillTheme.INK, false)
	_next_subtitle.autowrap_mode = TextServer.AUTOWRAP_OFF
	next_text.add_child(_next_subtitle)
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 8)
	next_box.add_child(progress_row)
	_next_progress = ProgressBar.new()
	_next_progress.custom_minimum_size = Vector2(0, 8)
	_next_progress.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_next_progress.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_next_progress.show_percentage = false
	_next_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress_row.add_child(_next_progress)
	_next_progress_label = Label.new()
	_next_progress_label.custom_minimum_size = Vector2(52, 0)
	_next_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	FillTheme.style_title(_next_progress_label, 13, FillTheme.TEAL_DEEP)
	progress_row.add_child(_next_progress_label)
	_continue_button = Button.new()
	_continue_button.text = "Weiterlernen"
	_continue_button.icon = ICON_PLAY_WHITE
	_continue_button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_continue_button.custom_minimum_size = Vector2(0, 40)
	_continue_button.focus_mode = Control.FOCUS_ALL
	_continue_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_continue_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 20)
	FillTheme.style_button_text(_continue_button, 20, FillTheme.WHITE)
	_continue_button.pressed.connect(_on_continue_pressed)
	next_box.add_child(_continue_button)


func _build_subject_cards() -> void:
	_subject_cards.clear()
	for child in _subject_grid.get_children():
		child.queue_free()
	for subject in SubjectRegistry.get_active_subjects():
		var card := SUBJECT_TILE_SCENE.instantiate() as SubjectTile
		_subject_grid.add_child(card)
		card.setup(subject)
		card.subject_selected.connect(_on_subject_selected)
		_subject_cards[str(subject.get("id", ""))] = card


func _build_sidebar() -> void:
	_sidebar = VBoxContainer.new()
	_sidebar.name = "Sidebar"
	_sidebar.custom_minimum_size = Vector2(280, 0)
	_sidebar.size_flags_horizontal = Control.SIZE_SHRINK_END
	_sidebar.add_theme_constant_override("separation", 10)
	_today_card = PanelContainer.new()
	_today_card.add_theme_stylebox_override("panel", FillTheme.card_style())
	_sidebar.add_child(_today_card)
	var today_box := VBoxContainer.new()
	today_box.add_theme_constant_override("separation", 8)
	_today_card.add_child(today_box)
	var today_header := HBoxContainer.new()
	today_header.add_theme_constant_override("separation", 8)
	today_box.add_child(today_header)
	var cal := TextureRect.new()
	cal.custom_minimum_size = Vector2(26, 26)
	cal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cal.texture = ICON_CALENDAR
	cal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	today_header.add_child(cal)
	var today_title := Label.new()
	today_title.text = "Heute"
	FillTheme.style_title(today_title, 21, FillTheme.TEAL_DEEP)
	today_header.add_child(today_title)
	var ring_holder := Control.new()
	ring_holder.custom_minimum_size = Vector2(172, 172)
	ring_holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	today_box.add_child(ring_holder)
	_daily_ring = DailyRing.new()
	_daily_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring_holder.add_child(_daily_ring)
	var ring_center := CenterContainer.new()
	ring_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring_holder.add_child(ring_center)
	var ring_text := VBoxContainer.new()
	ring_text.custom_minimum_size = Vector2(112, 0)
	ring_text.alignment = BoxContainer.ALIGNMENT_CENTER
	ring_text.add_theme_constant_override("separation", 2)
	ring_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring_center.add_child(ring_text)
	_daily_value = Label.new()
	_daily_value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_daily_value, 36, FillTheme.TEAL_DEEP)
	ring_text.add_child(_daily_value)
	_daily_caption = Label.new()
	_daily_caption.text = "Aufgaben\ngeschafft"
	_daily_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_daily_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_daily_caption.max_lines_visible = 2
	FillTheme.style_label(_daily_caption, 12, FillTheme.MUTED, false)
	ring_text.add_child(_daily_caption)
	_review_button = Button.new()
	_review_button.custom_minimum_size = Vector2(0, 40)
	_review_button.focus_mode = Control.FOCUS_ALL
	_review_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_review_button, Color("#E8F8FA"), FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_review_button, 14, FillTheme.TEAL_DEEP)
	_review_button.pressed.connect(_on_review_pressed)
	_review_button.visible = false
	today_box.add_child(_review_button)
	_sticker_card = PanelContainer.new()
	_sticker_card.add_theme_stylebox_override("panel", FillTheme.card_style())
	_sidebar.add_child(_sticker_card)
	var sticker_box := VBoxContainer.new()
	sticker_box.add_theme_constant_override("separation", 8)
	_sticker_card.add_child(sticker_box)
	var sticker_header := HBoxContainer.new()
	sticker_header.add_theme_constant_override("separation", 8)
	sticker_box.add_child(sticker_header)
	var star := TextureRect.new()
	star.custom_minimum_size = Vector2(26, 26)
	star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	star.texture = ICON_STAR
	FillTheme.apply_icon_filter(star, ICON_STAR)
	star.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sticker_header.add_child(star)
	var sticker_title := Label.new()
	sticker_title.text = "Meine Sticker"
	FillTheme.style_title(sticker_title, 21, FillTheme.TEAL_DEEP)
	sticker_header.add_child(sticker_title)
	_sticker_count_label = Label.new()
	_sticker_count_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sticker_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	FillTheme.style_title(_sticker_count_label, 14, FillTheme.TEAL_DEEP)
	sticker_header.add_child(_sticker_count_label)
	_sticker_row = HBoxContainer.new()
	_sticker_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_sticker_row.add_theme_constant_override("separation", 10)
	sticker_box.add_child(_sticker_row)


func _make_header_button(text: String, icon: Texture2D, bg: Color, text_color: Color, min_width: int) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(min_width, 48)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, bg, text_color, 24)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10.0
	row.offset_right = -10.0
	row.offset_top = 4.0
	row.offset_bottom = -4.0
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(row)
	var icon_rect := TextureRect.new()
	icon_rect.custom_minimum_size = Vector2(22, 22)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.texture = icon
	FillTheme.apply_icon_filter(icon_rect, icon)
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon_rect)
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, 17, text_color)
	row.add_child(label)
	return button


func _style_transparent_button(button: Button) -> void:
	var normal := FillTheme.rounded_style(Color(1, 1, 1, 0.0), 29, 8, 4)
	var hover := FillTheme.rounded_style(Color(1, 1, 1, 0.12), 29, 8, 4)
	var pressed := FillTheme.rounded_style(Color(1, 1, 1, 0.2), 29, 8, 4)
	var focus := FillTheme.focus_style(29)
	focus.border_color = FillTheme.WHITE
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", focus)
	button.add_theme_color_override("font_color", FillTheme.WHITE)


func _refresh_all() -> void:
	if _profile_name == null:
		return
	_refresh_profile()
	_refresh_coins()
	_refresh_hero()
	_refresh_subjects()
	_refresh_daily()
	_refresh_review()
	_refresh_stickers()


func _refresh_profile() -> void:
	var profile := SaveManager.get_profile()
	_profile_name.text = SaveManager.get_profile_name()
	_profile_grade.text = _grade_label(SaveManager.get_selected_grade())
	_profile_avatar.texture = AvatarComposer.texture_for_profile(profile)


func _refresh_coins() -> void:
	_coin_label.text = str(CoinManager.get_coins())
	_coin_pill.visible = SaveManager.is_minigames_enabled()


func _refresh_hero() -> void:
	_next_subject_id = AnalyticsManager.get_last_subject_id()
	if _next_subject_id.is_empty() or not SubjectRegistry.has_subject(_next_subject_id):
		_next_subject_id = _first_subject_id()
	var grade := _supported_grade(_next_subject_id, SaveManager.get_selected_grade())
	var section_index := SaveManager.get_section_index(_next_subject_id, grade)
	var section_title := SubjectRegistry.get_section_title(_next_subject_id, grade, section_index)
	var display_name := FillTheme.subject_display_name(_next_subject_id, _subject_name(_next_subject_id))
	if section_title.is_empty():
		_speech_label.text = "Weiter mit %s?" % display_name
	else:
		_speech_label.text = "Weiter mit %s – %s?" % [display_name, section_title]
	_next_title.text = display_name
	_next_subtitle.text = section_title if not section_title.is_empty() else "Neue Aufgaben warten auf dich"
	_next_icon.texture = FillTheme.subject_illustration(_next_subject_id)
	FillTheme.apply_icon_filter(_next_icon, _next_icon.texture)
	var total := SubjectRegistry.get_section_count(_next_subject_id, grade)
	if total <= 0:
		total = 10
	var completed := clampi(section_index, 0, total)
	_next_progress.max_value = total
	_next_progress.value = completed
	_next_progress_label.text = "%d/%d" % [completed, total]
	var accent := FillTheme.subject_style(_next_subject_id).get("accent", FillTheme.TEAL_STRONG) as Color
	var bg := FillTheme.subject_style(_next_subject_id).get("bg", Color("#DDF4F7")) as Color
	_next_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(bg, 20, 10, 6))
	_next_progress.add_theme_stylebox_override("background", FillTheme.rounded_style(Color(1, 1, 1, 0.7), 5, 0, 0))
	_next_progress.add_theme_stylebox_override("fill", FillTheme.rounded_style(accent, 5, 0, 0))
	_next_progress_label.add_theme_color_override("font_color", accent)
	_next_title.add_theme_color_override("font_color", accent)
	_continue_button.add_theme_stylebox_override("normal", FillTheme.rounded_style(accent, 20, 18, 12))
	_continue_button.add_theme_stylebox_override("hover", FillTheme.rounded_style(accent.lightened(0.08), 20, 18, 12))
	_continue_button.add_theme_stylebox_override("pressed", FillTheme.rounded_style(accent.darkened(0.08), 20, 18, 12))
	_continue_button.add_theme_color_override("font_color", FillTheme.WHITE)
	_continue_button.add_theme_color_override("font_hover_color", FillTheme.WHITE)
	_continue_button.add_theme_color_override("font_pressed_color", FillTheme.WHITE)
	_continue_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
	_continue_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
	_continue_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)


func _refresh_subjects() -> void:
	for subject in SubjectRegistry.get_active_subjects():
		var subject_id := str(subject.get("id", ""))
		var card := _subject_cards.get(subject_id) as SubjectTile
		if card == null:
			continue
		var grade := _supported_grade(subject_id, SaveManager.get_selected_grade())
		var completed := SaveManager.get_section_index(subject_id, grade)
		var total := SubjectRegistry.get_section_count(subject_id, grade)
		if total <= 0:
			total = 10
		card.update_progress(mini(completed, total), total)


func _refresh_daily() -> void:
	var stats := SaveManager.get_daily_stats()
	var goal := SaveManager.get_daily_goal()
	var done := int(stats.get("questions", 0))
	_daily_ring.set_progress(mini(done, goal), goal)
	_daily_value.text = "%d/%d" % [mini(done, goal), goal]
	_daily_caption.text = "Aufgaben\ngeschafft" if done < goal else "Tagesziel\ngeschafft!"


func _refresh_review() -> void:
	var due := ReviewManager.get_due_count()
	_review_button.visible = due > 0
	_review_button.text = "Wiederholen (%d)" % due


func _refresh_stickers() -> void:
	for child in _sticker_row.get_children():
		child.queue_free()
	var stickers := RewardManager.get_recent_stickers(3)
	var count := RewardManager.get_sticker_count()
	var total := RewardManager.get_total_sticker_count()
	var new_count := RewardManager.get_new_sticker_count()
	_sticker_count_label.text = "%d/%d" % [count, total]
	_sticker_count_label.tooltip_text = "%d neue Sticker" % new_count if new_count > 0 else ""
	_sticker_count_label.add_theme_color_override(
		"font_color",
		FillTheme.LEMON_DARK if new_count > 0 else FillTheme.TEAL_DEEP
	)
	for index in 3:
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(68, 68)
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var filled := index < stickers.size()
		var style := FillTheme.rounded_style(Color("#F4F8F9") if filled else Color("#F8FAFB"), 18, 0, 0)
		style.border_color = Color("#D7E2E7") if not filled else Color(1, 1, 1, 0)
		style.border_width_left = 2 if not filled else 0
		style.border_width_right = 2 if not filled else 0
		style.border_width_top = 2 if not filled else 0
		style.border_width_bottom = 2 if not filled else 0
		slot.add_theme_stylebox_override("panel", style)
		_sticker_row.add_child(slot)
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(58, 58)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if filled:
			icon.texture = _sticker_icon(stickers[index])
		else:
			icon.texture = ICON_STAR
			icon.modulate = Color(1, 1, 1, 0.25)
		FillTheme.apply_icon_filter(icon, icon.texture)
		slot.add_child(icon)


func _sticker_icon(sticker: Dictionary) -> Texture2D:
	var art := str(sticker.get("art", ""))
	if not art.is_empty() and ResourceLoader.exists(art):
		return load(art) as Texture2D
	if str(sticker.get("kind", "")) == "quest":
		return ICON_TROPHY
	var subject_id := str(sticker.get("subject", ""))
	var icon := FillTheme.subject_icon(subject_id)
	return icon if icon != null else ICON_STAR


func _grade_label(grade: int) -> String:
	return ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"][clampi(grade, 0, 4)]


func _first_subject_id() -> String:
	var subjects := SubjectRegistry.get_active_subjects()
	if subjects.is_empty():
		return "fill_math"
	return str(subjects[0].get("id", "fill_math"))


func _subject_name(subject_id: String) -> String:
	var subject := SubjectRegistry.get_subject(subject_id)
	return str(subject.get("display_name", subject_id))


func _supported_grade(subject_id: String, grade: int) -> int:
	if SubjectRegistry.is_grade_supported(subject_id, grade):
		return clampi(grade, 0, 4)
	for candidate in range(5):
		if SubjectRegistry.is_grade_supported(subject_id, candidate):
			return candidate
	return 0


func _on_resized() -> void:
	if _layout_grid == null:
		return
	var width := size.x
	if width >= 1120.0:
		_layout_grid.columns = 2
		_sidebar.size_flags_horizontal = Control.SIZE_SHRINK_END
	else:
		_layout_grid.columns = 1
		_sidebar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var compact := width < 1100.0 or size.y < 680.0
	var hero_height := 160.0 if compact else 220.0
	if _hero != null:
		_hero.custom_minimum_size = Vector2(0, hero_height)
	if _fill_button != null:
		_fill_button.custom_minimum_size = Vector2(110, 110) if compact else Vector2(140, 140)
	if _speech_label != null:
		FillTheme.style_title(_speech_label, 16 if compact else 18, FillTheme.TEAL_DEEP)
	if _subject_grid != null:
		var columns := 6 if width >= 1120.0 else (3 if width >= 760.0 else 2)
		_subject_grid.columns = columns
		var rows := 1 if columns == 6 else (2 if columns == 3 else 3)
		var available := size.y - 72.0 - 28.0 - hero_height - 46.0
		var card_height := clampf(available / float(rows), 120.0, 270.0)
		for card_value in _subject_cards.values():
			var card := card_value as SubjectTile
			if card == null:
				continue
			card.custom_minimum_size = Vector2(0, card_height)
			card.set_compact(compact or card_height < 220.0)
	if _profile_button != null:
		_profile_button.custom_minimum_size = Vector2(250 if width >= 1100.0 else 210, 58)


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


func _on_subject_selected(subject_id: String) -> void:
	var subject := SubjectRegistry.get_subject(subject_id)
	if subject.is_empty():
		return
	if not SubjectRegistry.is_active(subject_id):
		_show_coming_soon(_subject_name(subject_id))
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
	var grade := _supported_grade(_next_subject_id, SaveManager.get_selected_grade())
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


func _show_coming_soon(subject_name: String, message: String = "Dieses Fach wird gerade vorbereitet!") -> void:
	var view := _open_overlay(COMING_SOON_SCENE) as ComingSoonView
	if view == null:
		return
	view.setup(subject_name, message)
	view.back_requested.connect(_close_overlay)


func _on_sticker_pressed() -> void:
	SFXManager.play_click()
	var album := _open_overlay(STICKER_SCENE) as StickerAlbum
	if album == null:
		return
	album.back_requested.connect(_close_overlay)


func _on_review_pressed() -> void:
	SFXManager.play_click()
	var runner := _open_overlay(REVIEW_SCENE) as ReviewRunner
	if runner == null:
		return
	runner.back_requested.connect(_close_overlay)


func _on_game_pressed() -> void:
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


func _on_coins_changed(coins: int) -> void:
	if _coin_label == null:
		return
	_coin_label.text = str(coins)
	_coin_pill.visible = SaveManager.is_minigames_enabled()
	if not _coin_pill.visible:
		return
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	_coin_pill.pivot_offset = _coin_pill.size * 0.5
	_coin_tween = create_tween()
	_coin_tween.tween_property(_coin_pill, "scale", Vector2(1.08, 1.08), 0.09)
	_coin_tween.tween_property(_coin_pill, "scale", Vector2.ONE, 0.16)


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	_show_toast("Vorlesen nicht verfügbar – lies den Text.")


func _on_speech_bubble_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_on_fill_pressed()
	elif event is InputEventScreenTouch and event.pressed:
		_on_fill_pressed()


func _on_fill_pressed() -> void:
	SFXManager.play_click()
	TTSManager.speak(_speech_label.text, "de")
	_speech_bubble.pivot_offset = _speech_bubble.size * 0.5
	var tween := create_tween()
	tween.tween_property(_speech_bubble, "scale", Vector2(1.04, 1.04), 0.1)
	tween.tween_property(_speech_bubble, "scale", Vector2.ONE, 0.18)
	_fill_button.pivot_offset = _fill_button.size * 0.5
	var fill_tween := create_tween()
	fill_tween.tween_property(_fill_button, "scale", Vector2(1.05, 1.05), 0.12)
	fill_tween.tween_property(_fill_button, "scale", Vector2.ONE, 0.16)


func _open_overlay(scene: PackedScene) -> Control:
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
