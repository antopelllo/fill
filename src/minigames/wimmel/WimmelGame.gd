class_name WimmelGame
extends Control

## Ein vollständiges Wimmelbild-Spiel: Suchen, Finden, Fakten hören, Sterne.
## Kann frei im Wimmel-Katalog oder als Aufgabe in einer Lektion laufen.

signal completed
signal closed
signal back_requested

const FILL_WAVE := preload("res://assets/mascot/hd/fill_wave.png")
const FILL_CHEER := preload("res://assets/mascot/hd/fill_cheer.png")
const FILL_THINKING := preload("res://assets/mascot/hd/fill_thinking.png")
const CHECK_ICON := preload("res://assets/ui/icon_check.png")
const SPEAKER_ICON := preload("res://assets/ui/icon_speaker.png")

const COLOR_PAPER := Color("#FFF8E7")
const COLOR_PANEL := Color("#FFFDF6")
const COLOR_HINT := Color("#FFE9A3")

var _task: Dictionary = {}
var _scene_id := ""
var _missions: Array[Dictionary] = []
var _mission_index := 0
var _mission: Dictionary = {}
var _target_items: Array[Dictionary] = []
var _target_ids: Array[String] = []
var _found_ids: Dictionary = {}
var _hints := 0
var _locked := true
var _finished := false
var _standalone := false
var _preview := false
var _persist := true
var _language := "de"

var _texture: Texture2D
## Ausgemalte Fassung (nur gesetzt, wenn sie genau so groß ist wie _texture).
var _color_texture: Texture2D
var _image_size := Vector2.ZERO

var _canvas: WimmelCanvas
var _prompt_label: Label
var _progress_label: Label
var _speak_prompt_button: Button
var _sound_button: Button
var _sound_player: AudioStreamPlayer
var _sound_cache: Dictionary = {}
var _listen_mode := false
var _hint_button: Button
var _zoom_label: Label
var _tray_host: HBoxContainer
var _tray_panel: PanelContainer
var _tray_hint_label: Label
var _title_label: Label

var _intro_overlay: Control
var _target_overlay: Control
var _target_preview_image: TextureRect
var _target_preview_title: Label
var _target_preview_text: Label
var _target_preview_speak: Button
var _target_preview_open := false
var _target_preview_speech := ""
var _fact_overlay: Control
var _result_overlay: Control
var _error_overlay: Control
var _toast_panel: PanelContainer
var _toast_label: Label
var _toast_timer: Timer
var _idle_timer: Timer

var _fact_item: Dictionary = {}
var _fact_title_label: Label
var _fact_text_label: Label
var _fact_more_label: Label
var _fact_more_button: Button
var _fact_speak_button: Button
var _fact_continue_button: Button
var _fact_image: TextureRect

var _result_title: Label
var _result_message: Label
var _result_stars: HBoxContainer
var _result_buttons: HBoxContainer
var _result_fill: TextureRect
var _coins_for_result := 0

var _ui_built := false


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _target_preview_open:
			_close_target_preview()
		elif _fact_overlay != null and _fact_overlay.visible:
			_on_fact_continue()
		else:
			_on_back_pressed()


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	if not _task.is_empty():
		_start_ready_task()


func setup(
	task_value: Dictionary,
	standalone_mode: bool = false,
	mission_index: int = 0,
	persist_progress: bool = true,
	preview_mode: bool = false
) -> void:
	if not _ui_built:
		_build_ui()
	_task = WimmelSchema.normalize(task_value)
	_standalone = standalone_mode
	_preview = preview_mode
	_persist = persist_progress
	_language = str(_task.get("language", "de"))
	_scene_id = str(_task.get("id", "")).strip_edges()
	if _scene_id.is_empty():
		_scene_id = "wimmel_scene"
	_missions = WimmelSchema.get_missions(_task)
	if _missions.is_empty():
		_missions = [{
			"id": "mission_1",
			"label": "Auftrag",
			"prompt": str(_task.get("prompt", "")),
			"spoken": str(_task.get("prompt", "")),
			"targets": [],
			"hint": str(_task.get("hint", ""))
		}]
	_mission_index = clampi(mission_index, 0, _missions.size() - 1)
	_mission = _missions[_mission_index]
	_title_label.text = str(_task.get("title", "Fills Wimmelwelt"))
	_setup_audio_signals()
	_start_ready_task()


func _setup_audio_signals() -> void:
	if not TTSManager.speak_finished.is_connected(_on_tts_finished):
		TTSManager.speak_finished.connect(_on_tts_finished)
	if not TTSManager.speak_unavailable.is_connected(_on_tts_unavailable):
		TTSManager.speak_unavailable.connect(_on_tts_unavailable)


func _start_ready_task() -> void:
	if not _ui_built:
		return
	var image_path := str(_task.get("scene_image", "")).strip_edges()
	_texture = WimmelStore.load_texture(image_path)
	if _texture == null:
		_show_error("Das Bild für dieses Wimmelbild fehlt oder ist beschädigt.")
		return
	_image_size = Vector2.ZERO
	var image_size_value: Variant = _task.get("image_size", [])
	if image_size_value is Array and (image_size_value as Array).size() >= 2:
		_image_size = Vector2(float((image_size_value as Array)[0]), float((image_size_value as Array)[1]))
	if _image_size.x <= 0.0 or _image_size.y <= 0.0:
		_image_size = WimmelStore.get_texture_size(_texture)
	var items := WimmelSchema.get_items(_task)
	_canvas.set_image(_texture, _image_size)
	_canvas.set_items(items)
	_canvas.set_found(_found_ids)
	_setup_color_reveal()
	_canvas.set_blocked(true)
	_show_intro()


## Schwarz-Weiß-Szenen mit ausgemalter Fassung: Bereits gefundene Objekte
## (Fundbuch, alle Aufträge) sind sofort farbig, neue Funde färben sich ein.
func _setup_color_reveal() -> void:
	var color_path := str(_task.get("scene_image_color", "")).strip_edges()
	var color_texture: Texture2D = null
	if not color_path.is_empty():
		color_texture = WimmelStore.load_texture(color_path)
	if color_texture != null and _texture != null and color_texture.get_size() != _texture.get_size():
		push_warning("Wimmelbild %s: Farbfassung hat eine andere Größe als das Schwarz-Weiß-Bild." % _scene_id)
		color_texture = null
	_color_texture = color_texture
	_canvas.set_color_image(color_texture)
	if color_texture == null:
		return
	if _persist:
		_canvas.reveal_items(WimmelProgress.get_album_item_ids(_scene_id), false)
	_update_full_reveal(false)


## Bildquelle für Vorschau, Wissenskarte und Ziel-Leiste: eingefärbte
## Objekte zeigen ihren Ausschnitt aus der Farbfassung.
func _item_texture_source(item_id: String) -> Texture2D:
	if _color_texture != null and _canvas.get_revealed_ids().has(item_id):
		return _color_texture
	return _texture


func _reveal_found_item(item_id: String) -> void:
	if not _canvas.has_color_reveal():
		return
	_canvas.reveal_item(item_id, true)
	_update_full_reveal(true)


func _update_full_reveal(animate: bool) -> void:
	if not _canvas.has_color_reveal() or _canvas.is_fully_revealed():
		return
	var revealed := _canvas.get_revealed_ids()
	var items := WimmelSchema.get_items(_task)
	if items.is_empty():
		return
	for item in items:
		if not revealed.has(str(item.get("id", ""))):
			return
	_canvas.reveal_all(animate)


func _build_ui() -> void:
	if _ui_built:
		return
	_ui_built = true
	var background := ColorRect.new()
	background.color = COLOR_PAPER
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 10)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	margin.add_child(root)

	var top_bar := HBoxContainer.new()
	top_bar.custom_minimum_size = Vector2(0, 50)
	top_bar.add_theme_constant_override("separation", 8)
	root.add_child(top_bar)

	var back_button := _make_button("", FillTheme.WHITE, FillTheme.TEAL_DEEP, 50)
	back_button.name = "BackButton"
	back_button.custom_minimum_size = Vector2(56, 50)
	back_button.tooltip_text = "Zurück"
	back_button.accessibility_name = "Zurück"
	back_button.pressed.connect(_on_back_pressed)
	GameKit.add_home_icon(back_button, 5.0)
	top_bar.add_child(back_button)

	_title_label = Label.new()
	_title_label.text = "Fills Wimmelwelt"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.clip_text = true
	_title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	FillTheme.style_title(_title_label, 24, FillTheme.TEAL_DEEP)
	top_bar.add_child(_title_label)

	var zoom_out := _make_button("−", FillTheme.WHITE, FillTheme.TEAL_DEEP, 40)
	zoom_out.tooltip_text = "Verkleinern"
	zoom_out.accessibility_name = "Verkleinern"
	zoom_out.pressed.connect(_on_zoom_out)
	top_bar.add_child(zoom_out)

	_zoom_label = Label.new()
	_zoom_label.text = "100 %"
	_zoom_label.custom_minimum_size = Vector2(58, 0)
	_zoom_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zoom_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(_zoom_label, 13, FillTheme.MUTED, true)
	top_bar.add_child(_zoom_label)

	var zoom_in := _make_button("+", FillTheme.WHITE, FillTheme.TEAL_DEEP, 40)
	zoom_in.tooltip_text = "Vergrößern"
	zoom_in.accessibility_name = "Vergrößern"
	zoom_in.pressed.connect(_on_zoom_in)
	top_bar.add_child(zoom_in)

	_hint_button = _make_button("Tipp", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 42)
	_hint_button.tooltip_text = "Einen Tipp anzeigen"
	_hint_button.accessibility_name = "Tipp anzeigen"
	_hint_button.pressed.connect(_on_hint_pressed)
	top_bar.add_child(_hint_button)

	var prompt_panel := PanelContainer.new()
	prompt_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(COLOR_PANEL, 16, 12, 6))
	root.add_child(prompt_panel)
	var prompt_row := HBoxContainer.new()
	prompt_row.add_theme_constant_override("separation", 10)
	prompt_panel.add_child(prompt_row)
	_prompt_label = Label.new()
	_prompt_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_prompt_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_label(_prompt_label, 20, FillTheme.INK, true)
	prompt_row.add_child(_prompt_label)
	_sound_button = _make_button("Ton abspielen", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 40)
	_sound_button.tooltip_text = "Den Suchton noch einmal hören"
	_sound_button.accessibility_name = "Ton abspielen"
	_sound_button.visible = false
	_sound_button.pressed.connect(_on_sound_pressed)
	prompt_row.add_child(_sound_button)
	_speak_prompt_button = _make_button("Vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 40)
	_speak_prompt_button.pressed.connect(_on_speak_prompt)
	prompt_row.add_child(_speak_prompt_button)
	_progress_label = Label.new()
	_progress_label.custom_minimum_size = Vector2(74, 0)
	_progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_progress_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(_progress_label, 20, FillTheme.TEAL_DEEP)
	prompt_row.add_child(_progress_label)

	var canvas_panel := PanelContainer.new()
	canvas_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	canvas_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E8E2D5"), 20, 0, 0))
	root.add_child(canvas_panel)
	_canvas = WimmelCanvas.new()
	_canvas.name = "Canvas"
	_canvas.custom_minimum_size = Vector2(0, 260)
	_canvas.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_canvas.item_tapped.connect(_on_item_tapped)
	_canvas.empty_tapped.connect(_on_empty_tapped)
	_canvas.zoom_changed.connect(_on_zoom_changed)
	canvas_panel.add_child(_canvas)

	_tray_panel = PanelContainer.new()
	_tray_panel.custom_minimum_size = Vector2(0, 124)
	_tray_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(COLOR_PANEL, 16, 10, 4))
	root.add_child(_tray_panel)
	var tray_box := VBoxContainer.new()
	tray_box.add_theme_constant_override("separation", 2)
	_tray_panel.add_child(tray_box)
	_tray_hint_label = Label.new()
	_tray_hint_label.text = "Tippe ein Ziel an, um es groß zu sehen."
	_tray_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(_tray_hint_label, 11, FillTheme.MUTED, true)
	tray_box.add_child(_tray_hint_label)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tray_box.add_child(scroll)
	_tray_host = HBoxContainer.new()
	_tray_host.add_theme_constant_override("separation", 8)
	_tray_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_tray_host)

	_sound_player = AudioStreamPlayer.new()
	_sound_player.name = "WimmelSound"
	add_child(_sound_player)

	_build_intro_overlay()
	_build_target_preview_overlay()
	_build_fact_overlay()
	_build_result_overlay()
	_build_toast()
	_build_idle_timer()


func _build_intro_overlay() -> void:
	_intro_overlay = Control.new()
	_intro_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_overlay.z_index = 80
	_intro_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_intro_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(680, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var fill := TextureRect.new()
	fill.texture = FILL_WAVE
	fill.custom_minimum_size = Vector2(118, 118)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(fill)
	var title := Label.new()
	title.name = "IntroTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(title, 28, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var prompt := Label.new()
	prompt.name = "IntroPrompt"
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(prompt, 20, FillTheme.INK, false)
	box.add_child(prompt)
	var hint := Label.new()
	hint.name = "IntroHint"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 14, FillTheme.MUTED, false)
	box.add_child(hint)
	var missions := VBoxContainer.new()
	missions.name = "IntroMissions"
	missions.add_theme_constant_override("separation", 6)
	box.add_child(missions)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	var speak := _make_button("Vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 42)
	speak.pressed.connect(_on_speak_intro)
	buttons.add_child(speak)
	var back := _make_button("Zurück", Color("#E4E9EC"), FillTheme.INK, 42)
	back.pressed.connect(_on_back_pressed)
	buttons.add_child(back)
	var start := _make_button("Los geht's", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 54)
	start.name = "IntroStart"
	start.pressed.connect(_on_intro_start)
	box.add_child(start)


func _build_target_preview_overlay() -> void:
	_target_overlay = Control.new()
	_target_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_target_overlay.z_index = 85
	_target_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_target_overlay.visible = false
	add_child(_target_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_target_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_target_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(660, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	_target_preview_title = Label.new()
	_target_preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_preview_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(_target_preview_title, 25, FillTheme.TEAL_DEEP)
	box.add_child(_target_preview_title)
	var image_panel := PanelContainer.new()
	image_panel.custom_minimum_size = Vector2(580, 320)
	image_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4EEDF"), 18, 10, 10))
	box.add_child(image_panel)
	_target_preview_image = TextureRect.new()
	_target_preview_image.custom_minimum_size = Vector2(560, 300)
	_target_preview_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_target_preview_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_target_preview_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_target_preview_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image_panel.add_child(_target_preview_image)
	_target_preview_text = Label.new()
	_target_preview_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_target_preview_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_target_preview_text, 16, FillTheme.INK, false)
	box.add_child(_target_preview_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 12)
	box.add_child(buttons)
	_target_preview_speak = _make_button("Vorlesen", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 42)
	_target_preview_speak.pressed.connect(_on_target_preview_speak)
	buttons.add_child(_target_preview_speak)
	var close_button := _make_button("Weiter suchen", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 46)
	close_button.pressed.connect(_close_target_preview)
	buttons.add_child(close_button)


func _build_fact_overlay() -> void:
	_fact_overlay = Control.new()
	_fact_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fact_overlay.z_index = 90
	_fact_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_fact_overlay.visible = false
	add_child(_fact_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fact_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fact_overlay.add_child(center)
	var card := PanelContainer.new()
	card.name = "FactCard"
	card.custom_minimum_size = Vector2(760, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 16)
	box.add_child(top)
	_fact_image = TextureRect.new()
	_fact_image.custom_minimum_size = Vector2(176, 176)
	_fact_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fact_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_fact_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_fact_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(_fact_image)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 4)
	top.add_child(text_box)
	_fact_title_label = Label.new()
	_fact_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(_fact_title_label, 26, FillTheme.TEAL_DEEP)
	text_box.add_child(_fact_title_label)
	_fact_text_label = Label.new()
	_fact_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_fact_text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	FillTheme.style_label(_fact_text_label, 21, FillTheme.INK, false)
	text_box.add_child(_fact_text_label)
	_fact_more_label = Label.new()
	_fact_more_label.visible = false
	_fact_more_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_fact_more_label, 17, FillTheme.MUTED, false)
	text_box.add_child(_fact_more_label)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	box.add_child(bottom)
	_fact_speak_button = _make_button("Nochmal hören", FillTheme.WHITE, FillTheme.TEAL_DEEP, 42)
	_fact_speak_button.pressed.connect(_on_fact_speak)
	bottom.add_child(_fact_speak_button)
	_fact_more_button = _make_button("Mehr erfahren", Color("#E4F6F7"), FillTheme.TEAL_DEEP, 42)
	_fact_more_button.visible = false
	_fact_more_button.pressed.connect(_on_fact_more)
	bottom.add_child(_fact_more_button)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(spacer)
	_fact_continue_button = _make_button("Weiter", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 54)
	_fact_continue_button.pressed.connect(_on_fact_continue)
	bottom.add_child(_fact_continue_button)


func _build_result_overlay() -> void:
	_result_overlay = Control.new()
	_result_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.z_index = 95
	_result_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_result_overlay.visible = false
	add_child(_result_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_result_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(620, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	card.add_child(box)
	_result_fill = TextureRect.new()
	_result_fill.texture = FILL_CHEER
	_result_fill.custom_minimum_size = Vector2(150, 150)
	_result_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_result_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_result_fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_result_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_result_fill)
	_result_title = Label.new()
	_result_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_result_title, 30, FillTheme.TEAL_DEEP)
	box.add_child(_result_title)
	_result_stars = HBoxContainer.new()
	_result_stars.alignment = BoxContainer.ALIGNMENT_CENTER
	_result_stars.add_theme_constant_override("separation", 2)
	box.add_child(_result_stars)
	_result_message = Label.new()
	_result_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_result_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_result_message, 19, FillTheme.INK, false)
	box.add_child(_result_message)
	_result_buttons = HBoxContainer.new()
	_result_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_result_buttons.add_theme_constant_override("separation", 10)
	box.add_child(_result_buttons)


func _build_toast() -> void:
	_toast_panel = PanelContainer.new()
	_toast_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_toast_panel.offset_left = -180
	_toast_panel.offset_right = 180
	_toast_panel.offset_top = 112
	_toast_panel.offset_bottom = 160
	_toast_panel.z_index = 70
	_toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toast_panel.visible = false
	_toast_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color(1.0, 0.93, 0.72, 0.96), 16, 14, 8))
	add_child(_toast_panel)
	_toast_label = Label.new()
	_toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_toast_label, 15, FillTheme.TEAL_DEEP, true)
	_toast_panel.add_child(_toast_label)
	_toast_timer = Timer.new()
	_toast_timer.one_shot = true
	_toast_timer.timeout.connect(func() -> void: _toast_panel.visible = false)
	add_child(_toast_timer)


func _build_idle_timer() -> void:
	_idle_timer = Timer.new()
	_idle_timer.one_shot = true
	_idle_timer.wait_time = 22.0
	_idle_timer.timeout.connect(_on_idle_timeout)
	add_child(_idle_timer)


func _show_intro() -> void:
	_locked = true
	_finished = false
	_listen_mode = WimmelSchema.is_listen_mission(_mission)
	_stop_sound()
	if _sound_button != null:
		_sound_button.visible = false
	_canvas.set_blocked(true)
	_intro_overlay.visible = true
	_target_overlay.visible = false
	_target_preview_open = false
	_result_overlay.visible = false
	_fact_overlay.visible = false
	_idle_timer.stop()
	var title := _intro_overlay.find_child("IntroTitle", true, false) as Label
	var prompt := _intro_overlay.find_child("IntroPrompt", true, false) as Label
	var hint := _intro_overlay.find_child("IntroHint", true, false) as Label
	var missions := _intro_overlay.find_child("IntroMissions", true, false) as VBoxContainer
	var start := _intro_overlay.find_child("IntroStart", true, false) as Button
	if title != null:
		title.text = str(_task.get("title", "Fills Wimmelwelt"))
	var choice_mode := _standalone and not _preview and _missions.size() > 1
	if prompt != null:
		prompt.text = "Wähle einen Auftrag." if choice_mode else str(_mission.get("prompt", _task.get("prompt", "")))
	if hint != null:
		if _listen_mode:
			hint.text = "Höre den Ton und finde das passende Ding. Tippe unten auf den Ton, um ihn noch einmal zu hören. Zu jedem Fund hörst du einen Fakt."
		else:
			hint.text = "Tippe die Dinge an, die gesucht sind. Tippe unten auf ein Ziel, um es groß zu sehen. Zu jedem Fund hörst du einen Fakt."
	if missions != null:
		for child in missions.get_children():
			child.queue_free()
		var allow_choice := choice_mode
		missions.visible = allow_choice
		if allow_choice:
			var choose_label := Label.new()
			choose_label.text = "Wähle einen Auftrag:"
			choose_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			FillTheme.style_label(choose_label, 15, FillTheme.MUTED, true)
			missions.add_child(choose_label)
			for index in _missions.size():
				var mission := _missions[index]
				var mission_button := _make_button(
					str(mission.get("label", "Auftrag %d" % (index + 1))),
					Color("#E4F6F7"),
					FillTheme.TEAL_DEEP,
					46
				)
				mission_button.pressed.connect(_on_intro_choose_mission.bind(index))
				missions.add_child(mission_button)
	if start != null:
		start.visible = not choice_mode
		start.text = "Los geht's"
	if SaveManager.is_tts_enabled():
		var intro_text := "Wähle einen Auftrag." if choice_mode else str(_mission.get("spoken", _mission.get("prompt", "")))
		call_deferred("_speak_intro_if_visible", intro_text)


func _on_intro_choose_mission(index: int) -> void:
	SFXManager.play_click()
	_mission_index = clampi(index, 0, _missions.size() - 1)
	_mission = _missions[_mission_index]
	_start_mission()


func _on_intro_start() -> void:
	SFXManager.play_click()
	_start_mission()


func _start_mission() -> void:
	TTSManager.stop()
	_stop_sound()
	_intro_overlay.visible = false
	_target_overlay.visible = false
	_target_preview_open = false
	_fact_overlay.visible = false
	_result_overlay.visible = false
	_locked = false
	_finished = false
	_hints = 0
	_found_ids.clear()
	_mission = _missions[clampi(_mission_index, 0, _missions.size() - 1)]
	_listen_mode = WimmelSchema.is_listen_mission(_mission)
	if _sound_button != null:
		_sound_button.visible = _listen_mode
	_target_items = WimmelSchema.mission_target_items(_task, _mission)
	_target_ids.clear()
	for item in _target_items:
		_target_ids.append(str(item.get("id", "")))
	if _persist:
		var stored := WimmelProgress.get_mission(_scene_id, str(_mission.get("id", "mission_1")))
		if not bool(stored.get("completed", false)):
			_hints = int(stored.get("hints", 0))
			var stored_found: Variant = stored.get("found", [])
			if stored_found is Array:
				for raw_id in (stored_found as Array):
					var found_id := str(raw_id)
					if _target_ids.has(found_id):
						_found_ids[found_id] = true
	_canvas.set_items(WimmelSchema.get_items(_task))
	_canvas.set_found(_found_ids)
	if _canvas.has_color_reveal():
		_canvas.reveal_items(_found_ids.keys(), false)
		_update_full_reveal(false)
	_canvas.set_blocked(false)
	_canvas.grab_focus()
	_prompt_label.text = str(_mission.get("prompt", _task.get("prompt", "")))
	_hint_button.disabled = false
	_refresh_progress()
	_refresh_tray()
	_idle_timer.start()
	if _found_ids.size() >= _target_ids.size() and not _target_ids.is_empty():
		call_deferred("_finish_mission")
	elif _listen_mode:
		call_deferred("_play_current_sound")
	else:
		call_deferred("_speak_mission_if_ready", str(_mission.get("spoken", _mission.get("prompt", ""))))


func _on_item_tapped(item_id: String) -> void:
	if _locked or _finished or item_id.is_empty():
		return
	var item := WimmelSchema.find_item(_task, item_id)
	if item.is_empty():
		return
	if _target_ids.has(item_id):
		if _listen_mode:
			if _found_ids.has(item_id):
				_show_toast("Das hast du schon gefunden.")
				return
			var current_item := _current_listen_item()
			if item_id != str(current_item.get("id", "")):
				_show_toast("Das klingt anders. Höre noch einmal genau hin!")
				SFXManager.play_pop()
				_idle_timer.start()
				return
		var is_new := not _found_ids.has(item_id)
		if is_new:
			_found_ids[item_id] = true
			SFXManager.play_success()
			_reveal_found_item(item_id)
			_refresh_progress()
			_refresh_tray()
			_canvas.set_found(_found_ids)
			_save_current_progress()
			WimmelProgress.record_album(_scene_id, item)
		_show_fact(item, is_new)
		return
	# Markierter Nicht-Ziel-Gegenstand: freundlicher Hinweis, kein Fakt.
	var wrong_hint := str(item.get("wrong_hint", "")).strip_edges()
	if wrong_hint.is_empty():
		wrong_hint = "Das ist nicht gesucht. Schau weiter!"
	_show_toast(wrong_hint)
	SFXManager.play_pop()


func _current_listen_item() -> Dictionary:
	for item in _target_items:
		var item_id := str(item.get("id", ""))
		if not item_id.is_empty() and not _found_ids.has(item_id):
			return item
	return {}


func _stop_sound() -> void:
	if _sound_player != null:
		_sound_player.stop()


func _play_current_sound() -> void:
	if not _listen_mode or _locked or _finished:
		return
	var item := _current_listen_item()
	if item.is_empty():
		return
	var sound_path := str(item.get("sound", "")).strip_edges()
	if sound_path.is_empty() or not sound_path.begins_with("res://assets/audio/"):
		return
	TTSManager.stop()
	_stop_sound()
	var stream: AudioStream = _sound_cache.get(sound_path) as AudioStream
	if stream == null:
		if not ResourceLoader.exists(sound_path):
			return
		var resource: Variant = load(sound_path)
		if not (resource is AudioStream):
			return
		stream = resource as AudioStream
		_sound_cache[sound_path] = stream
	_sound_player.stream = stream
	var media_volume := clampf(SFXManager.get_media_volume(), 0.0001, 1.0)
	_sound_player.volume_db = linear_to_db(media_volume)
	_sound_player.play()
	if not _idle_timer.is_stopped():
		_idle_timer.start()


func _on_sound_pressed() -> void:
	if _locked or _finished or not _listen_mode:
		return
	SFXManager.play_click()
	_play_current_sound()


func _on_target_preview_requested(item: Dictionary) -> void:
	if _locked or _finished or _target_overlay == null:
		return
	var item_id := str(item.get("id", ""))
	if item_id.is_empty():
		return
	SFXManager.play_click()
	TTSManager.stop()
	_show_toast_close()
	_canvas.set_blocked(true)
	_idle_timer.stop()
	var found := _found_ids.has(item_id)
	var label := str(item.get("label", "Etwas"))
	var fact := str(item.get("fact", "")).strip_edges()
	_target_preview_title.text = ("Schon gefunden: " if found else "Das suche ich: ") + label
	if found and not fact.is_empty():
		_target_preview_text.text = fact
		_target_preview_speech = label + ". " + fact
	else:
		_target_preview_text.text = "Schau genau hin und tippe es im Bild an."
		_target_preview_speech = "Suche: " + label + "."
	var crop := WimmelSchema.crop_rect_for_item(item, _image_size)
	if crop.size.x > 0.0 and crop.size.y > 0.0:
		var atlas := AtlasTexture.new()
		atlas.atlas = _item_texture_source(str(item.get("id", "")))
		atlas.region = crop
		_target_preview_image.texture = atlas
	else:
		_target_preview_image.texture = _texture
	_target_preview_speak.text = "Vorlesen"
	_target_preview_open = true
	_target_overlay.visible = true


func _on_target_preview_speak() -> void:
	if _target_preview_speech.strip_edges().is_empty():
		return
	if TTSManager.is_speaking():
		TTSManager.stop()
		_target_preview_speak.text = "Vorlesen"
		return
	TTSManager.speak(_target_preview_speech, _language)
	_target_preview_speak.text = "Stopp"


func _close_target_preview() -> void:
	if not _target_preview_open:
		return
	SFXManager.play_click()
	TTSManager.stop()
	_target_preview_open = false
	if _target_overlay != null:
		_target_overlay.visible = false
	if _fact_overlay != null and _fact_overlay.visible:
		return
	if _result_overlay != null and _result_overlay.visible:
		return
	if not _locked and not _finished:
		_canvas.set_blocked(false)
		_canvas.grab_focus()
		_idle_timer.start()


func _show_toast_close() -> void:
	if _toast_panel != null:
		_toast_panel.visible = false


func _show_fact(item: Dictionary, is_new: bool) -> void:
	_locked = true
	_stop_sound()
	_target_overlay.visible = false
	_target_preview_open = false
	_fact_item = item
	_canvas.set_blocked(true)
	_intro_overlay.visible = false
	_result_overlay.visible = false
	_fact_overlay.visible = true
	_idle_timer.stop()
	TTSManager.stop()
	var label := str(item.get("label", "Etwas gefunden"))
	var fact := str(item.get("fact", "")).strip_edges()
	_fact_title_label.text = ("Gefunden: " if is_new else "") + label
	_fact_text_label.text = fact if not fact.is_empty() else "Das ist ein besonderes Ding."
	_fact_more_label.text = ""
	_fact_more_label.visible = false
	var more := str(item.get("fact_more", "")).strip_edges()
	_fact_more_button.visible = not more.is_empty()
	_fact_speak_button.text = "Nochmal hören"
	_fact_continue_button.text = "Weiter"
	var crop := WimmelSchema.crop_rect_for_item(item, _image_size)
	if crop.size.x > 0.0 and crop.size.y > 0.0:
		var atlas := AtlasTexture.new()
		atlas.atlas = _item_texture_source(str(item.get("id", "")))
		atlas.region = crop
		_fact_image.texture = atlas
	else:
		_fact_image.texture = _texture
	if SaveManager.is_tts_enabled() and not fact.is_empty():
		TTSManager.speak(fact, _language)
		_fact_speak_button.text = "Stopp"
	else:
		_fact_speak_button.text = "Vorlesen" if not fact.is_empty() else "Kein Text"


func _on_fact_speak() -> void:
	var text := str(_fact_item.get("fact", "")).strip_edges()
	if _fact_more_label.visible and not _fact_more_label.text.strip_edges().is_empty():
		text = str(_fact_item.get("fact_more", _fact_more_label.text)).strip_edges()
	if text.is_empty():
		return
	if TTSManager.is_speaking():
		TTSManager.stop()
		_fact_speak_button.text = "Nochmal hören"
		return
	TTSManager.speak(text, _language)
	_fact_speak_button.text = "Stopp"


func _on_fact_more() -> void:
	var more := str(_fact_item.get("fact_more", "")).strip_edges()
	if more.is_empty():
		return
	_fact_more_label.text = more
	_fact_more_label.visible = true
	_fact_more_button.visible = false
	TTSManager.stop()
	if SaveManager.is_tts_enabled():
		TTSManager.speak(more, _language)
		_fact_speak_button.text = "Stopp"


func _on_fact_continue() -> void:
	SFXManager.play_click()
	TTSManager.stop()
	_fact_overlay.visible = false
	_fact_item = {}
	_locked = false
	_canvas.set_blocked(false)
	_canvas.grab_focus()
	_save_current_progress()
	if _target_ids.size() > 0 and _found_ids.size() >= _target_ids.size():
		call_deferred("_finish_mission")
	elif _listen_mode:
		_idle_timer.start()
		call_deferred("_play_current_sound")
	else:
		_idle_timer.start()


func _finish_mission() -> void:
	if _finished:
		return
	_target_overlay.visible = false
	_target_preview_open = false
	_finished = true
	_locked = true
	_idle_timer.stop()
	_stop_sound()
	if _sound_button != null:
		_sound_button.visible = false
	_canvas.set_blocked(true)
	TTSManager.stop()
	var stars := WimmelProgress.stars_for_hints(_hints)
	if _persist:
		WimmelProgress.complete_mission(_scene_id, str(_mission.get("id", "mission_1")), _found_ids.keys(), _hints, stars)
		for item in _target_items:
			WimmelProgress.record_album(_scene_id, item)
	var coins_awarded := false
	_coins_for_result = 0
	if _standalone and not _preview and _persist:
		var rewards: Variant = _task.get("rewards", {})
		var coins := 2
		if rewards is Dictionary:
			coins = int((rewards as Dictionary).get("coins", 2))
		coins_awarded = WimmelProgress.award_coins_once(_scene_id, str(_mission.get("id", "mission_1")), coins)
		if coins_awarded and SaveManager.is_minigames_enabled():
			_coins_for_result = coins
			SFXManager.play_coin()
	_show_result(stars, coins_awarded)


func _show_result(stars: int, coins_awarded: bool) -> void:
	_intro_overlay.visible = false
	_fact_overlay.visible = false
	_result_overlay.visible = true
	_result_title.text = "Geschafft!"
	_result_fill.texture = FILL_CHEER
	for child in _result_stars.get_children():
		child.queue_free()
	for index in 3:
		var star := Label.new()
		star.text = "★"
		star.add_theme_font_override("font", FillTheme.display_font())
		star.add_theme_font_size_override("font_size", 44)
		star.add_theme_color_override("font_color", FillTheme.YELLOW if index < stars else Color("#D5D9DC"))
		_result_stars.add_child(star)
	var found_count := 0
	for target_id in _target_ids:
		if _found_ids.has(target_id):
			found_count += 1
	var message := "Du hast %d von %d Dingen gefunden." % [found_count, _target_ids.size()]
	if coins_awarded and _coins_for_result > 0 and SaveManager.is_minigames_enabled():
		message += "\n+%d Münzen für dein Fundbuch." % _coins_for_result
	_result_message.text = message
	for child in _result_buttons.get_children():
		child.queue_free()
	if _preview:
		var back := _make_button("Zurück zum Editor", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 50)
		back.pressed.connect(_on_close_pressed)
		_result_buttons.add_child(back)
		return
	if not _standalone:
		var next := _make_button("Weiter", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 54)
		next.pressed.connect(_on_completed_pressed)
		_result_buttons.add_child(next)
		return
	var retry := _make_button("Nochmal", Color("#E4E9EC"), FillTheme.INK, 46)
	retry.pressed.connect(_on_retry_pressed)
	_result_buttons.add_child(retry)
	if _mission_index < _missions.size() - 1:
		var next_mission := _make_button("Nächster Auftrag", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 50)
		next_mission.pressed.connect(_on_next_mission_pressed)
		_result_buttons.add_child(next_mission)
	else:
		var done := _make_button("Fertig", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 50)
		done.pressed.connect(_on_close_pressed)
		_result_buttons.add_child(done)


func _on_retry_pressed() -> void:
	SFXManager.play_click()
	if _persist:
		WimmelProgress.reset_mission(_scene_id, str(_mission.get("id", "mission_1")))
	_result_overlay.visible = false
	_start_mission()


func _on_next_mission_pressed() -> void:
	SFXManager.play_click()
	_mission_index = mini(_mission_index + 1, _missions.size() - 1)
	_result_overlay.visible = false
	_start_mission()


func _on_completed_pressed() -> void:
	SFXManager.play_click()
	_stop_sound()
	completed.emit()


func _on_close_pressed() -> void:
	SFXManager.play_click()
	_stop_sound()
	closed.emit()


func _on_back_pressed() -> void:
	SFXManager.play_click()
	_stop_sound()
	TTSManager.stop()
	if _preview:
		closed.emit()
	else:
		back_requested.emit()


func _on_speak_prompt() -> void:
	if TTSManager.is_speaking():
		TTSManager.stop()
		return
	_speak_intro_text(str(_mission.get("spoken", _mission.get("prompt", ""))))


func _on_speak_intro() -> void:
	if TTSManager.is_speaking():
		TTSManager.stop()
		return
	var text := str(_mission.get("spoken", _mission.get("prompt", "")))
	if _standalone and not _preview and _missions.size() > 1:
		text = "Wähle einen Auftrag."
	_speak_intro_text(text)


func _speak_intro_if_visible(text: String) -> void:
	if _intro_overlay != null and _intro_overlay.visible:
		_speak_intro_text(text)


func _speak_mission_if_ready(text: String) -> void:
	if _locked:
		return
	if _fact_overlay != null and _fact_overlay.visible:
		return
	_speak_intro_text(text)


func _speak_intro_text(text: String) -> void:
	var clean := text.strip_edges()
	if clean.is_empty() or not SaveManager.is_tts_enabled():
		return
	_stop_sound()
	TTSManager.speak(clean, _language)


func _on_tts_finished() -> void:
	if _fact_overlay != null and _fact_overlay.visible and _fact_speak_button != null:
		_fact_speak_button.text = "Nochmal hören"
	if _target_preview_open and _target_preview_speak != null:
		_target_preview_speak.text = "Vorlesen"


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	if _fact_overlay != null and _fact_overlay.visible and _fact_speak_button != null:
		_fact_speak_button.text = "Vorlesen"
	if _target_preview_open and _target_preview_speak != null:
		_target_preview_speak.text = "Vorlesen"


func _on_idle_timeout() -> void:
	if _locked or _finished:
		return
	_hint_button.text = "Tipp?"
	_hint_button.modulate = Color(1.0, 0.93, 0.65)
	_show_toast("Brauchst du einen Tipp?")


func _on_hint_pressed() -> void:
	if _locked or _finished:
		return
	SFXManager.play_click()
	_hints += 1
	_hint_button.text = "Tipp"
	_hint_button.modulate = Color.WHITE
	_save_current_progress()
	var hint_text := str(_mission.get("hint", "")).strip_edges()
	if hint_text.is_empty():
		hint_text = "Schau genau hin. Eines der gesuchten Dinge ist noch nicht gefunden."
	_show_toast(hint_text)
	var unfound: Array[Dictionary] = []
	if _listen_mode:
		var current_item := _current_listen_item()
		if not current_item.is_empty():
			unfound.append(current_item)
	else:
		for item in _target_items:
			var item_id := str(item.get("id", ""))
			if not _found_ids.has(item_id):
				unfound.append(item)
	if not unfound.is_empty():
		var target := unfound[randi() % unfound.size()]
		var crop := WimmelSchema.crop_rect_for_item(target, _image_size)
		if crop.size.x > 0.0:
			_canvas.show_hint(crop.grow(maxf(18.0, minf(crop.size.x, crop.size.y) * 0.25)), 2.6)
	_idle_timer.start()


func _on_zoom_in() -> void:
	_canvas.zoom_by(1.18)


func _on_zoom_out() -> void:
	_canvas.zoom_by(1.0 / 1.18)


func _on_zoom_changed(percent: int) -> void:
	_zoom_label.text = "%d %%" % percent


func _on_empty_tapped() -> void:
	SFXManager.play_pop()


func _show_toast(text: String) -> void:
	if _toast_panel == null:
		return
	_toast_label.text = text
	_toast_panel.visible = true
	_toast_timer.start(2.8)


func _refresh_progress() -> void:
	var found_count := 0
	for target_id in _target_ids:
		if _found_ids.has(target_id):
			found_count += 1
	_progress_label.text = "%d / %d" % [found_count, _target_ids.size()]
	if found_count >= _target_ids.size() and not _target_ids.is_empty():
		_hint_button.disabled = true


func _refresh_tray() -> void:
	if _tray_host == null:
		return
	for child in _tray_host.get_children():
		_tray_host.remove_child(child)
		child.queue_free()
	if _target_items.is_empty():
		_tray_panel.visible = false
		return
	_tray_panel.visible = true
	if _tray_hint_label != null:
		if _listen_mode:
			_tray_hint_label.text = "Höre den Ton und finde das passende Ding. Tippe auf „Jetzt hören“, um ihn zu wiederholen."
		else:
			_tray_hint_label.text = "Tippe ein Ziel an, um es groß zu sehen."
	if _listen_mode:
		_refresh_listen_tray()
		return
	var cell_width := 112
	var cell_height := 100
	var image_height := 78
	if _target_items.size() > 5:
		cell_width = 92
		cell_height = 92
		image_height = 70
	for item in _target_items:
		var item_id := str(item.get("id", ""))
		var found := _found_ids.has(item_id)
		var cell := Button.new()
		cell.custom_minimum_size = Vector2(cell_width, cell_height)
		cell.focus_mode = Control.FOCUS_ALL
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cell.tooltip_text = "Groß ansehen"
		cell.accessibility_name = "Groß ansehen: %s" % str(item.get("label", ""))
		FillTheme.apply_button_skin(cell, Color.WHITE, FillTheme.TEAL_DEEP, 12)
		cell.pressed.connect(_on_target_preview_requested.bind(item))
		_tray_host.add_child(cell)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 4
		box.offset_top = 4
		box.offset_right = -4
		box.offset_bottom = -4
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_theme_constant_override("separation", 1)
		cell.add_child(box)
		var image_wrap := Control.new()
		image_wrap.custom_minimum_size = Vector2(cell_width - 14, image_height)
		image_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(image_wrap)
		var image := TextureRect.new()
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var crop := WimmelSchema.crop_rect_for_item(item, _image_size)
		if crop.size.x > 0.0:
			var atlas := AtlasTexture.new()
			atlas.atlas = _item_texture_source(item_id)
			atlas.region = crop
			image.texture = atlas
		# Farbig eingefärbte Funde bleiben gut sichtbar, sonst blass.
		var found_alpha := 0.8 if _color_texture != null else 0.45
		image.modulate = Color(1, 1, 1, found_alpha if found else 1.0)
		image_wrap.add_child(image)
		if found:
			var check := TextureRect.new()
			check.texture = CHECK_ICON
			FillTheme.apply_icon_filter(check, CHECK_ICON)
			check.custom_minimum_size = Vector2(26, 26)
			check.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			check.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			check.set_anchors_preset(Control.PRESET_CENTER)
			check.position = Vector2((cell_width - 14) * 0.5 - 13, image_height * 0.5 - 13)
			check.mouse_filter = Control.MOUSE_FILTER_IGNORE
			image_wrap.add_child(check)
		var label := Label.new()
		label.text = str(item.get("label", ""))
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(label, 11, FillTheme.MUTED, true)
		box.add_child(label)


func _refresh_listen_tray() -> void:
	var cell_width := 112
	var cell_height := 100
	if _target_items.size() > 5:
		cell_width = 92
		cell_height = 92
	var current_item := _current_listen_item()
	var current_id := str(current_item.get("id", ""))
	for item in _target_items:
		var item_id := str(item.get("id", ""))
		var found := _found_ids.has(item_id)
		var is_current := not found and item_id == current_id
		var cell := Button.new()
		cell.custom_minimum_size = Vector2(cell_width, cell_height)
		cell.focus_mode = Control.FOCUS_ALL
		cell.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		if found:
			cell.tooltip_text = "Schon gefunden: groß ansehen"
			cell.accessibility_name = "Schon gefunden: %s" % str(item.get("label", "Ding"))
			FillTheme.apply_button_skin(cell, Color("#E4F6F7"), FillTheme.TEAL_DEEP, 12)
			cell.pressed.connect(_on_target_preview_requested.bind(item))
		elif is_current:
			cell.tooltip_text = "Suchton noch einmal abspielen"
			cell.accessibility_name = "Suchton noch einmal abspielen"
			FillTheme.apply_button_skin(cell, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 12)
			cell.pressed.connect(_on_sound_pressed)
		else:
			cell.disabled = true
			cell.focus_mode = Control.FOCUS_NONE
			cell.mouse_default_cursor_shape = Control.CURSOR_ARROW
			cell.tooltip_text = "Dieser Ton kommt später."
			cell.accessibility_name = "Späterer Ton"
			FillTheme.apply_button_skin(cell, Color.WHITE, FillTheme.TEAL_DEEP, 12)
			cell.modulate = Color(1, 1, 1, 0.55)
		_tray_host.add_child(cell)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 4
		box.offset_top = 4
		box.offset_right = -4
		box.offset_bottom = -4
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 1)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(box)
		var icon_wrap := Control.new()
		icon_wrap.custom_minimum_size = Vector2(cell_width - 14, maxf(36.0, float(cell_height) - 42.0))
		icon_wrap.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		icon_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(icon_wrap)
		var icon := TextureRect.new()
		icon.texture = CHECK_ICON if found else SPEAKER_ICON
		FillTheme.apply_icon_filter(icon, icon.texture)
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.modulate = Color(1, 1, 1, 1) if (found or is_current) else Color(1, 1, 1, 0.55)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_wrap.add_child(icon)
		var label := Label.new()
		label.text = "Gefunden" if found else ("Jetzt hören" if is_current else "Später")
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(label, 11, FillTheme.MUTED, true)
		box.add_child(label)


func _save_current_progress() -> void:
	if not _persist:
		return
	var found_list: Array = _found_ids.keys()
	WimmelProgress.save_found(_scene_id, str(_mission.get("id", "mission_1")), found_list, _hints)


func _show_error(message: String) -> void:
	_locked = true
	_canvas.set_blocked(true)
	_error_overlay = Control.new()
	_error_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_error_overlay.z_index = 120
	add_child(_error_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.10, 0.12, 0.62)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_error_overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_error_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(540, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var title := Label.new()
	title.text = "Das Bild fehlt"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 26, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var label := Label.new()
	label.text = message
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, 18, FillTheme.INK, false)
	box.add_child(label)
	var back := _make_button("Zurück", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 48)
	back.pressed.connect(_on_back_pressed)
	box.add_child(back)


func _make_button(text: String, color: Color, text_color: Color, min_height: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(0, min_height)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, int(min_height / 2))
	FillTheme.style_button_text(button, 16, text_color)
	return button


func _exit_tree() -> void:
	_stop_sound()
	if TTSManager.speak_finished.is_connected(_on_tts_finished):
		TTSManager.speak_finished.disconnect(_on_tts_finished)
	if TTSManager.speak_unavailable.is_connected(_on_tts_unavailable):
		TTSManager.speak_unavailable.disconnect(_on_tts_unavailable)
