class_name ParentDashboard
extends Control

signal back_requested

const PROFILE_SCENE := preload("res://src/core_ui/ProfileSetup.tscn")
const TASK_GENERATOR_SCENE := preload("res://src/parent_zone/TaskGenerator.tscn")
const CREDITS_SCENE := preload("res://src/core_ui/CreditsView.tscn")
const CONTENT_PACKS_SCENE := preload("res://src/parent_zone/ContentPacksView.tscn")
const MY_LESSONS_SCENE := preload("res://src/core_ui/MyLessonsView.tscn")
const WIMMEL_EDITOR_SCENE := preload("res://src/parent_zone/WimmelEditorView.tscn")

var _recommendation_label: Label
var _profile_button: Button
var _profile_overlay: Control
var _generator_overlay: Control
var _credits_overlay: Control
var _content_packs_overlay: Control
var _lessons_overlay: Control
var _wimmel_overlay: Control
var _reduced_button: Button
var _autoplay_button: Button
var _break_select: OptionButton
var _fs_card: PanelContainer
var _fs_hint: Label
var _fs_status_labels: Dictionary = {}
var _children_card: PanelContainer
var _children_option: OptionButton
var _children_hint: Label
var _children_add_button: Button
var _children_delete_button: Button
var _children_signature := ""
var _remove_child_overlay: Control
var _pending_remove_child_id := ""

@onready var back_button: Button = $RootMargin/VBox/Header/BackButton
@onready var title_label: Label = $RootMargin/VBox/Header/TitleBox/TitleLabel
@onready var subtitle_label: Label = $RootMargin/VBox/Header/TitleBox/SubtitleLabel
@onready var pin_chip: PanelContainer = $RootMargin/VBox/Header/PinChip
@onready var pin_label: Label = $RootMargin/VBox/Header/PinChip/PinLabel
@onready var coins_value: Label = $RootMargin/VBox/Main/Left/StatsRow/CoinCard/VBox/Value
@onready var sections_value: Label = $RootMargin/VBox/Main/Left/StatsRow/SectionsCard/VBox/Value
@onready var time_value: Label = $RootMargin/VBox/Main/Left/StatsRow/TimeCard/VBox/Value
@onready var accuracy_value: Label = $RootMargin/VBox/Main/Left/StatsRow/AccuracyCard/VBox/Value
@onready var review_value: Label = $RootMargin/VBox/Main/Left/StatsRow/ReviewCard/VBox/Value
@onready var week_summary: Label = $RootMargin/VBox/Main/Left/WeekSummary
@onready var settings_title: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/SettingsTitle
@onready var generator_title: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/GeneratorRow/Text/GeneratorTitle
@onready var generator_hint: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/GeneratorRow/Text/GeneratorHint
@onready var generator_toggle: Button = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/GeneratorRow/GeneratorToggle
@onready var generator_open_button: Button = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/GeneratorOpenButton
@onready var minigames_label: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/MiniGamesRow/Text/MiniGamesTitle
@onready var minigames_hint: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/MiniGamesRow/Text/MiniGamesHint
@onready var toggle_button: Button = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/MiniGamesRow/ToggleButton
@onready var neural_row: HBoxContainer = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/NeuralVoiceRow
@onready var neural_title: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/NeuralVoiceRow/Text/NeuralVoiceTitle
@onready var neural_hint: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/NeuralVoiceRow/Text/NeuralVoiceHint
@onready var neural_button: Button = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/NeuralVoiceRow/NeuralVoiceButton
@onready var data_title: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/DataTitle
@onready var reset_hint: Label = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/ResetHint
@onready var reset_button: Button = $RootMargin/VBox/Main/SideScroll/Side/SettingsCard/VBox/ResetButton
@onready var reset_overlay: Control = $ResetOverlay
@onready var reset_cancel: Button = $ResetOverlay/Center/Card/VBox/Buttons/CancelButton
@onready var reset_confirm: Button = $ResetOverlay/Center/Card/VBox/Buttons/ConfirmButton
@onready var music_slider: HSlider = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MusicRow/MusicSlider
@onready var music_value: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MusicRow/MusicValue
@onready var sfx_slider: HSlider = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SfxRow/SfxSlider
@onready var sfx_value: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SfxRow/SfxValue
@onready var media_slider: HSlider = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MediaRow/MediaSlider
@onready var media_value: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MediaRow/MediaValue
@onready var speech_slider: HSlider = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SpeechRow/SpeechSlider
@onready var speech_value: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SpeechRow/SpeechValue


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_title(title_label, 26, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subtitle_label, 16, FillTheme.MUTED, false)
	FillTheme.style_label(pin_label, 14, FillTheme.TEAL_DEEP, true)
	pin_chip.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.YELLOW, 16, 14, 4))
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	back_button.add_theme_font_override("font", FillTheme.bold_font())
	back_button.add_theme_font_size_override("font_size", 24)
	FillTheme.style_title(settings_title, 21, FillTheme.TEAL_DEEP)
	FillTheme.style_title(generator_title, 17, FillTheme.INK)
	FillTheme.style_label(generator_hint, 14, FillTheme.MUTED, false)
	FillTheme.apply_button_skin(generator_open_button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(generator_open_button, 15, FillTheme.WHITE)
	FillTheme.style_title(minigames_label, 18, FillTheme.INK)
	FillTheme.style_label(minigames_hint, 15, FillTheme.MUTED, false)
	FillTheme.style_title(neural_title, 16, FillTheme.INK)
	FillTheme.style_label(neural_hint, 14, FillTheme.MUTED, false)
	neural_row.visible = OS.get_name() == "Linux" or OS.has_feature("web")
	FillTheme.style_title(data_title, 20, FillTheme.TEAL_DEEP)
	FillTheme.style_label(reset_hint, 14, FillTheme.MUTED, false)
	FillTheme.style_label(week_summary, 15, FillTheme.MUTED, true)
	FillTheme.apply_button_skin(reset_button, FillTheme.ERROR, FillTheme.WHITE, 22)
	FillTheme.style_button_text(reset_button, 18, FillTheme.WHITE)
	FillTheme.style_title($ResetOverlay/Center/Card/VBox/Title, 26, FillTheme.TEAL_DEEP)
	FillTheme.style_label($ResetOverlay/Center/Card/VBox/Message, 17, FillTheme.INK, false)
	var sound_title: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/TitleRow/Title
	var sound_hint: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/TitleRow/Hint
	var music_label: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MusicRow/MusicLabel
	var sfx_label: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SfxRow/SfxLabel
	var media_label: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/MediaRow/MediaLabel
	var speech_label: Label = $RootMargin/VBox/Main/SideScroll/Side/SoundCard/VBox/SpeechRow/SpeechLabel
	FillTheme.style_title(sound_title, 18, FillTheme.TEAL_DEEP)
	FillTheme.style_label(sound_hint, 13, FillTheme.MUTED, false)
	FillTheme.style_label(music_label, 14, FillTheme.MUTED, false)
	FillTheme.style_label(sfx_label, 14, FillTheme.MUTED, false)
	FillTheme.style_label(media_label, 14, FillTheme.MUTED, false)
	FillTheme.style_label(speech_label, 14, FillTheme.MUTED, false)
	FillTheme.style_label(music_value, 14, FillTheme.TEAL_DEEP, true)
	FillTheme.style_label(sfx_value, 14, FillTheme.TEAL_DEEP, true)
	FillTheme.style_label(media_value, 14, FillTheme.TEAL_DEEP, true)
	FillTheme.style_label(speech_value, 14, FillTheme.TEAL_DEEP, true)
	FillTheme.style_slider(music_slider)
	FillTheme.style_slider(sfx_slider)
	FillTheme.style_slider(media_slider)
	FillTheme.style_slider(speech_slider)
	music_slider.value_changed.connect(_on_music_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_volume_changed)
	sfx_slider.drag_ended.connect(_on_sfx_drag_ended)
	media_slider.value_changed.connect(_on_media_volume_changed)
	media_slider.drag_ended.connect(_on_media_drag_ended)
	speech_slider.value_changed.connect(_on_speech_volume_changed)
	speech_slider.drag_ended.connect(_on_speech_drag_ended)
	FillTheme.apply_button_skin(reset_cancel, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.apply_button_skin(reset_confirm, FillTheme.ERROR, FillTheme.WHITE, 20)
	FillTheme.style_button_text(reset_confirm, 18, FillTheme.WHITE)
	back_button.pressed.connect(_on_back_pressed)
	toggle_button.pressed.connect(_on_toggle_pressed)
	generator_toggle.pressed.connect(_on_generator_toggle_pressed)
	generator_open_button.pressed.connect(_on_generator_open_pressed)
	neural_button.pressed.connect(_on_neural_pressed)
	reset_button.pressed.connect(_on_reset_pressed)
	reset_cancel.pressed.connect(_hide_reset_overlay)
	reset_confirm.pressed.connect(_on_reset_confirmed)
	SaveManager.data_saved.connect(_refresh)
	SaveManager.data_reset.connect(_refresh)
	SaveManager.children_changed.connect(_refresh_children_card)
	CoinManager.coins_changed.connect(_on_coins_changed)
	ReviewManager.review_changed.connect(_refresh)
	RewardManager.rewards_changed.connect(_refresh)
	AnalyticsManager.analytics_updated.connect(_on_analytics_updated)
	TaskLibrary.changed.connect(_refresh)
	FuehrerscheinManager.changed.connect(_refresh)
	reset_overlay.visible = false
	_build_profile_button()
	_build_content_header_button()
	_build_lessons_header_button()
	_build_children_card()
	_build_accessibility_card()
	_build_fuehrerschein_card()
	_build_content_packs_button()
	_build_wimmel_button()
	_build_about_button()
	_build_recommendation()
	_refresh()


func _build_profile_button() -> void:
	var header := get_node_or_null("RootMargin/VBox/Header") as HBoxContainer
	var pin_chip := get_node_or_null("RootMargin/VBox/Header/PinChip") as Control
	if header == null:
		return
	_profile_button = Button.new()
	_profile_button.text = "Profil"
	_profile_button.tooltip_text = "Name, Avatar und Klasse ändern"
	_profile_button.custom_minimum_size = Vector2(150, 48)
	_profile_button.focus_mode = Control.FOCUS_ALL
	_profile_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_profile_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(_profile_button, 15, FillTheme.TEAL_DEEP)
	_profile_button.pressed.connect(_show_profile_editor)
	header.add_child(_profile_button)
	if pin_chip != null:
		header.move_child(_profile_button, pin_chip.get_index())


func _build_content_header_button() -> void:
	var header := get_node_or_null("RootMargin/VBox/Header") as HBoxContainer
	if header == null:
		return
	var button := Button.new()
	button.name = "InhalteButton"
	button.text = "Inhalte"
	button.tooltip_text = "Zusatzinhalte importieren oder entfernen"
	button.custom_minimum_size = Vector2(120, 48)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 15, FillTheme.TEAL_DEEP)
	button.pressed.connect(_show_content_packs)
	header.add_child(button)
	if _profile_button != null:
		header.move_child(button, _profile_button.get_index())


func _build_lessons_header_button() -> void:
	var header := get_node_or_null("RootMargin/VBox/Header") as HBoxContainer
	if header == null:
		return
	var button := Button.new()
	button.text = "Lektionen"
	button.tooltip_text = "Selbst erstellte Lektionen ansehen und starten"
	button.custom_minimum_size = Vector2(132, 48)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 15, FillTheme.TEAL_DEEP)
	button.pressed.connect(_show_my_lessons)
	header.add_child(button)
	var content_button := header.get_node_or_null("InhalteButton")
	if content_button != null:
		header.move_child(button, content_button.get_index())
	elif _profile_button != null:
		header.move_child(button, _profile_button.get_index())


func _show_my_lessons() -> void:
	SFXManager.play_click()
	if is_instance_valid(_lessons_overlay):
		return
	SceneTransition.run_wipe(_open_my_lessons_overlay)


func _open_my_lessons_overlay() -> void:
	if is_instance_valid(_lessons_overlay):
		return
	var view := MY_LESSONS_SCENE.instantiate() as MyLessonsView
	if view == null:
		return
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.z_index = 150
	view.setup({"include_disabled_parent": true, "parent_mode": true})
	view.back_requested.connect(_close_my_lessons)
	view.lesson_selected.connect(_on_my_lesson_selected)
	_lessons_overlay = view


func _close_my_lessons() -> void:
	if is_instance_valid(_lessons_overlay):
		_lessons_overlay.queue_free()
	_lessons_overlay = null


func _on_my_lesson_selected(entry: Dictionary) -> void:
	if not LessonLaunchManager.start_lesson(entry):
		_show_toast("Diese Lektion konnte nicht gestartet werden.")


func _build_children_card() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	_children_card = PanelContainer.new()
	_children_card.name = "ChildrenCard"
	_children_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 20, 16, 12))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	_children_card.add_child(box)
	var title := Label.new()
	title.text = "Kinder"
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	box.add_child(title)
	_children_hint = Label.new()
	_children_hint.text = "Jedes Kind hat einen eigenen Spielstand."
	_children_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_children_hint, 12, FillTheme.MUTED, false)
	box.add_child(_children_hint)
	_children_option = OptionButton.new()
	_children_option.custom_minimum_size = Vector2(0, 42)
	_children_option.focus_mode = Control.FOCUS_ALL
	_children_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_children_option.add_theme_font_override("font", FillTheme.bold_font())
	_children_option.add_theme_font_size_override("font_size", 14)
	_children_option.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)
	_children_option.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color("#F1F7F8"), 18, 10, 4))
	_children_option.add_theme_stylebox_override("hover", FillTheme.rounded_style(Color("#E4F2F4"), 18, 10, 4))
	_children_option.add_theme_stylebox_override("pressed", FillTheme.rounded_style(Color("#D5EAED"), 18, 10, 4))
	_children_option.item_selected.connect(_on_child_selected)
	box.add_child(_children_option)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 6)
	box.add_child(action_row)
	_children_add_button = Button.new()
	_children_add_button.text = "Kind hinzufügen"
	_children_add_button.custom_minimum_size = Vector2(0, 40)
	_children_add_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_children_add_button.focus_mode = Control.FOCUS_ALL
	_children_add_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_children_add_button, Color("#E8F8FA"), FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(_children_add_button, 14, FillTheme.TEAL_DEEP)
	_children_add_button.pressed.connect(_on_add_child_pressed)
	action_row.add_child(_children_add_button)
	_children_delete_button = Button.new()
	_children_delete_button.text = "Löschen"
	_children_delete_button.custom_minimum_size = Vector2(92, 40)
	_children_delete_button.focus_mode = Control.FOCUS_ALL
	_children_delete_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_children_delete_button, Color("#FDEBE7"), Color("#9B3A2A"), 18)
	FillTheme.style_button_text(_children_delete_button, 14, Color("#9B3A2A"))
	_children_delete_button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color("#EEF2F3"), 18, 12, 8))
	_children_delete_button.add_theme_color_override("font_disabled_color", Color("#A6B4B8"))
	_children_delete_button.pressed.connect(_on_delete_child_pressed)
	action_row.add_child(_children_delete_button)
	side.add_child(_children_card)
	side.move_child(_children_card, 0)
	_refresh_children_card()


func _refresh_children_card() -> void:
	if _children_option == null:
		return
	var children := SaveManager.get_child_profiles()
	var active_id := SaveManager.get_active_child_id()
	var signature_parts: Array[String] = [active_id]
	for child in children:
		signature_parts.append("%s:%s:%s" % [
			str(child.get("id", "")), str(child.get("name", "")), str(child.get("grade", 0))
		])
	var signature := "|".join(signature_parts)
	if signature == _children_signature:
		return
	_children_signature = signature
	var selected := 0
	_children_option.clear()
	var index := 0
	for child in children:
		var child_id := str(child.get("id", ""))
		_children_option.add_item("%s · %s" % [
			str(child.get("name", "Kind")),
			FuehrerscheinManager.get_grade_label(int(child.get("grade", 0)))
		])
		_children_option.set_item_metadata(index, child_id)
		if child_id == active_id:
			selected = index
		index += 1
	_children_option.set_block_signals(true)
	_children_option.select(selected)
	_children_option.set_block_signals(false)
	var limit_reached := children.size() >= SaveManager.get_child_limit()
	_children_add_button.disabled = limit_reached
	_children_add_button.text = "Max. %d Kinder" % SaveManager.get_child_limit() if limit_reached else "Kind hinzufügen"
	if _children_delete_button != null:
		_children_delete_button.disabled = children.size() <= 1
		_children_delete_button.tooltip_text = "Mindestens ein Kind muss bleiben." if children.size() <= 1 else "Aktives Kind mit Rückfrage löschen"
	_children_hint.text = "Jedes Kind hat einen eigenen Spielstand · %d/%d" % [children.size(), SaveManager.get_child_limit()]


func _on_child_selected(index: int) -> void:
	var child_id := str(_children_option.get_item_metadata(index))
	if child_id.is_empty() or child_id == SaveManager.get_active_child_id():
		return
	SFXManager.play_click()
	if not SaveManager.switch_child(child_id):
		_show_toast("Kind konnte nicht gewechselt werden.")
		return
	_refresh()
	_show_toast("Aktiv: %s" % SaveManager.get_profile_name())


func _on_add_child_pressed() -> void:
	var children := SaveManager.get_child_profiles()
	if children.size() >= SaveManager.get_child_limit():
		_show_toast("Maximal %d Kinder." % SaveManager.get_child_limit())
		return
	SFXManager.play_click()
	var new_id := SaveManager.add_child_profile(
		"Kind %d" % (children.size() + 1),
		"avatar_001",
		SaveManager.get_selected_grade()
	)
	if new_id.is_empty():
		_show_toast("Kind konnte nicht angelegt werden.")
		return
	_refresh()
	_show_profile_editor()


func _on_delete_child_pressed() -> void:
	var children := SaveManager.get_child_profiles()
	if children.size() <= 1:
		_show_toast("Mindestens ein Kind muss bleiben.")
		return
	SFXManager.play_click()
	_show_remove_child_confirm(SaveManager.get_active_child_id(), SaveManager.get_profile_name())


func _show_remove_child_confirm(child_id: String, child_name: String) -> void:
	if is_instance_valid(_remove_child_overlay):
		return
	_pending_remove_child_id = child_id
	_remove_child_overlay = Control.new()
	_remove_child_overlay.name = "RemoveChildOverlay"
	_remove_child_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_child_overlay.z_index = 200
	add_child(_remove_child_overlay)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.03, 0.12, 0.15, 0.62)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	_remove_child_overlay.add_child(dimmer)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_remove_child_overlay.add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(560, 0)
	card.add_theme_stylebox_override("panel", FillTheme.card_style())
	center.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	card.add_child(box)
	var title := Label.new()
	title.text = "Kind löschen?"
	FillTheme.style_title(title, 25, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var message := Label.new()
	message.text = "Der komplette Spielstand von %s wird gelöscht – Fortschritt, Münzen, Sticker, Zertifikate, Analysen und Wiederholungen. Das kann nicht rückgängig gemacht werden." % child_name
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(message, 16, FillTheme.INK, false)
	box.add_child(message)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	buttons.add_theme_constant_override("separation", 10)
	box.add_child(buttons)
	var cancel := Button.new()
	cancel.text = "Abbrechen"
	cancel.custom_minimum_size = Vector2(150, 46)
	cancel.focus_mode = Control.FOCUS_ALL
	cancel.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(cancel, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(cancel, 16, FillTheme.INK)
	cancel.pressed.connect(_close_remove_child_confirm)
	buttons.add_child(cancel)
	var confirm := Button.new()
	confirm.text = "Endgültig löschen"
	confirm.custom_minimum_size = Vector2(200, 46)
	confirm.focus_mode = Control.FOCUS_ALL
	confirm.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(confirm, FillTheme.ERROR, FillTheme.WHITE, 20)
	FillTheme.style_button_text(confirm, 16, FillTheme.WHITE)
	confirm.pressed.connect(_confirm_remove_child)
	buttons.add_child(confirm)


func _close_remove_child_confirm() -> void:
	if is_instance_valid(_remove_child_overlay):
		_remove_child_overlay.queue_free()
	_remove_child_overlay = null
	_pending_remove_child_id = ""


func _confirm_remove_child() -> void:
	var child_id := _pending_remove_child_id
	_close_remove_child_confirm()
	if child_id.is_empty():
		return
	var removed_name := ""
	for child in SaveManager.get_child_profiles():
		if str(child.get("id", "")) == child_id:
			removed_name = str(child.get("name", "Kind"))
			break
	if SaveManager.remove_child_profile(child_id):
		_refresh()
		_show_toast("%s wurde gelöscht." % (removed_name if not removed_name.is_empty() else "Kind"))
	else:
		_show_toast("Mindestens ein Kind muss bleiben.")


func _build_accessibility_card() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 20, 16, 12))
	side.add_child(card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	card.add_child(box)
	var title := Label.new()
	title.text = "Barrierefreiheit"
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var hint := Label.new()
	hint.text = "Gilt sofort für alle Bildschirme."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 13, FillTheme.MUTED, false)
	box.add_child(hint)
	_reduced_button = _add_toggle_row(box, "Bewegung reduzieren",
		"Weniger Partikel, Wackeln und Blitze.", SaveManager.is_reduced_motion())
	_reduced_button.pressed.connect(_on_reduced_motion_pressed)
	_autoplay_button = _add_toggle_row(box, "Aufgaben vorlesen",
		"Startet das Vorlesen automatisch.", SaveManager.is_tts_autoplay())
	_autoplay_button.pressed.connect(_on_autoplay_pressed)
	_add_break_row(box)


func _add_break_row(parent: VBoxContainer) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	var title := Label.new()
	title.text = "Pausen-Erinnerung"
	FillTheme.style_title(title, 16, FillTheme.INK)
	text_box.add_child(title)
	var hint := Label.new()
	hint.text = "Fill erinnert nach dieser Zeit an eine Pause."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 13, FillTheme.MUTED, false)
	text_box.add_child(hint)
	_break_select = OptionButton.new()
	_break_select.custom_minimum_size = Vector2(150, 50)
	_break_select.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_break_select.focus_mode = Control.FOCUS_ALL
	_break_select.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_break_select, FillTheme.WHITE, FillTheme.TEAL_DEEP, 20)
	for label_text in ["Aus", "10 Minuten", "15 Minuten", "20 Minuten", "30 Minuten"]:
		_break_select.add_item(label_text)
	var minutes := SaveManager.get_break_reminder_minutes()
	var selected := 0
	match minutes:
		10: selected = 1
		15: selected = 2
		20: selected = 3
		30: selected = 4
	_break_select.select(selected)
	_break_select.item_selected.connect(_on_break_selected)
	row.add_child(_break_select)


func _build_fuehrerschein_card() -> void:
	var schemes := FuehrerscheinManager.get_scheme_ids()
	if schemes.is_empty():
		return
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	_fs_card = PanelContainer.new()
	_fs_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.WHITE, 20, 16, 12))
	side.add_child(_fs_card)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	_fs_card.add_child(box)
	var title := Label.new()
	title.text = "Führerscheine"
	FillTheme.style_title(title, 18, FillTheme.TEAL_DEEP)
	box.add_child(title)
	_fs_hint = Label.new()
	_fs_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_fs_hint, 13, FillTheme.MUTED, false)
	box.add_child(_fs_hint)
	for scheme_id in schemes:
		var scheme := FuehrerscheinManager.get_scheme(scheme_id)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		box.add_child(row)
		var text_box := VBoxContainer.new()
		text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_box.add_theme_constant_override("separation", 0)
		row.add_child(text_box)
		var name_label := Label.new()
		name_label.text = str(scheme.get("short_title", scheme_id))
		FillTheme.style_title(name_label, 15, Color.from_string(str(scheme.get("color", "#6C5CE7")), FillTheme.MEDIA_PURPLE))
		text_box.add_child(name_label)
		var status := Label.new()
		status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(status, 12, FillTheme.MUTED, false)
		text_box.add_child(status)
		_fs_status_labels[scheme_id] = status
		var open := Button.new()
		open.text = "Pfad"
		open.custom_minimum_size = Vector2(66, 40)
		open.focus_mode = Control.FOCUS_ALL
		open.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(open, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
		FillTheme.style_button_text(open, 13, FillTheme.TEAL_DEEP)
		open.pressed.connect(_open_fuehrerschein.bind(scheme_id))
		row.add_child(open)


func _refresh_fuehrerschein_card() -> void:
	if _fs_card == null or _fs_hint == null:
		return
	var grade := SaveManager.get_selected_grade()
	_fs_hint.text = "%s · Fortschritt aus den vorhandenen Aufgaben." % FuehrerscheinManager.get_grade_label(grade)
	for scheme_id in _fs_status_labels.keys():
		var scheme := FuehrerscheinManager.get_scheme(str(scheme_id))
		if scheme.is_empty():
			continue
		var level_grade := FuehrerscheinManager.get_level_grade(str(scheme_id), grade)
		var progress := FuehrerscheinManager.get_level_progress(str(scheme_id), level_grade)
		var parts: Array[String] = ["%d/%d Module" % [int(progress.get("completed", 0)), int(progress.get("total", 0))]]
		if bool(progress.get("exam_passed", false)):
			parts.append("Prüfung bestanden")
		if bool(progress.get("certificate_issued", false)):
			parts.append("Zertifikat bereit")
		elif bool(progress.get("exam_passed", false)):
			parts.append("Zertifikat offen")
		var label := _fs_status_labels[scheme_id] as Label
		if label != null:
			label.text = " · ".join(parts)


func _open_fuehrerschein(scheme_id: String) -> void:
	SFXManager.play_click()
	FuehrerscheinManager.active_scheme_id = scheme_id
	SceneTransition.change_scene(FuehrerscheinManager.get_view_scene_path())


func _on_break_selected(index: int) -> void:
	var values := [0, 10, 15, 20, 30]
	var minutes: int = values[clampi(index, 0, values.size() - 1)]
	SaveManager.set_break_reminder_minutes(minutes)
	BreakReminder.reset_timer()
	SFXManager.play_click()
	if minutes <= 0:
		_show_toast("Pausen-Erinnerung aus.")
	else:
		_show_toast("Pausen-Erinnerung nach %d Minuten." % minutes)


func _add_toggle_row(parent: VBoxContainer, title_text: String, hint_text: String, enabled: bool) -> Button:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	parent.add_child(row)
	var text_box := VBoxContainer.new()
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	var title := Label.new()
	title.text = title_text
	FillTheme.style_title(title, 16, FillTheme.INK)
	text_box.add_child(title)
	var hint := Label.new()
	hint.text = hint_text
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 13, FillTheme.MUTED, false)
	text_box.add_child(hint)
	var button := Button.new()
	button.custom_minimum_size = Vector2(88, 50)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	row.add_child(button)
	_style_toggle(button, enabled)
	return button


func _style_toggle(button: Button, enabled: bool) -> void:
	button.text = "An" if enabled else "Aus"
	if enabled:
		FillTheme.apply_button_skin(button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	else:
		FillTheme.apply_button_skin(button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(button, 18, FillTheme.WHITE if enabled else FillTheme.INK)


func _on_reduced_motion_pressed() -> void:
	var enabled := not SaveManager.is_reduced_motion()
	SaveManager.set_reduced_motion(enabled)
	_style_toggle(_reduced_button, enabled)
	SFXManager.play_click()
	_show_toast("Bewegung reduziert." if enabled else "Bewegung wieder eingeschaltet.")


func _on_autoplay_pressed() -> void:
	var enabled := not SaveManager.is_tts_autoplay()
	SaveManager.set_tts_autoplay(enabled)
	_style_toggle(_autoplay_button, enabled)
	SFXManager.play_click()
	_show_toast("Aufgaben werden automatisch vorgelesen." if enabled else "Automatisches Vorlesen aus.")


func _build_content_packs_button() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	var button := Button.new()
	button.text = "Zusatzinhalte"
	button.tooltip_text = "Neue Aufgabenpakete importieren oder entfernen"
	button.custom_minimum_size = Vector2(0, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 15, FillTheme.TEAL_DEEP)
	button.pressed.connect(_show_content_packs)
	side.add_child(button)


func _show_content_packs() -> void:
	SFXManager.play_click()
	if is_instance_valid(_content_packs_overlay):
		return
	var overlay: Variant = CONTENT_PACKS_SCENE.instantiate()
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_content_packs)
	_content_packs_overlay = overlay


func _close_content_packs() -> void:
	if is_instance_valid(_content_packs_overlay):
		_content_packs_overlay.queue_free()
	_content_packs_overlay = null


func _build_wimmel_button() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	var button := Button.new()
	button.text = "Wimmel-Werkstatt"
	button.tooltip_text = "Eigene Bilder hochladen und daraus Wimmelbild-Lektionen bauen"
	button.custom_minimum_size = Vector2(0, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, Color("#E4F6F7"), FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 15, FillTheme.TEAL_DEEP)
	button.pressed.connect(_show_wimmel_editor)
	side.add_child(button)


func _show_wimmel_editor() -> void:
	SFXManager.play_click()
	if not TaskLibrary.is_enabled():
		_show_toast("Bitte den Aufgaben-Generator zuerst einschalten.")
		return
	if is_instance_valid(_wimmel_overlay):
		return
	var overlay := WIMMEL_EDITOR_SCENE.instantiate() as WimmelEditorView
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_wimmel_editor)
	_wimmel_overlay = overlay


func _close_wimmel_editor() -> void:
	if is_instance_valid(_wimmel_overlay):
		_wimmel_overlay.queue_free()
	_wimmel_overlay = null


func _build_about_button() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	var button := Button.new()
	button.text = "Über Fill & Lizenzen"
	button.tooltip_text = "Version, Herkunft und vollständige Lizenztexte"
	button.custom_minimum_size = Vector2(0, 44)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(button, 15, FillTheme.TEAL_DEEP)
	button.pressed.connect(_show_credits)
	side.add_child(button)


func _show_credits() -> void:
	SFXManager.play_click()
	if is_instance_valid(_credits_overlay):
		return
	var overlay := CREDITS_SCENE.instantiate() as CreditsView
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.closed.connect(_close_credits)
	_credits_overlay = overlay


func _close_credits() -> void:
	if is_instance_valid(_credits_overlay):
		_credits_overlay.queue_free()
	_credits_overlay = null


func _build_recommendation() -> void:
	var left := get_node_or_null("RootMargin/VBox/Main/Left") as VBoxContainer
	if left == null:
		return
	_recommendation_label = Label.new()
	_recommendation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(_recommendation_label, 15, FillTheme.INK, false)
	left.add_child(_recommendation_label)
	var week_summary := get_node_or_null("RootMargin/VBox/Main/Left/WeekSummary") as Control
	if week_summary != null:
		left.move_child(_recommendation_label, week_summary.get_index() + 1)


func _build_privacy_note() -> void:
	var side := get_node_or_null("RootMargin/VBox/Main/SideScroll/Side") as VBoxContainer
	if side == null:
		return
	var note := Label.new()
	note.text = "Alle Daten bleiben auf diesem Gerät."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(note, 13, FillTheme.MUTED, false)
	side.add_child(note)


func _update_recommendation() -> void:
	if _recommendation_label == null:
		return
	var subject_id := AnalyticsManager.get_last_subject_id()
	if subject_id.is_empty() or not SubjectRegistry.has_subject(subject_id):
		var subjects := SubjectRegistry.get_active_subjects()
		subject_id = str(subjects[0].get("id", "fill_math")) if not subjects.is_empty() else "fill_math"
	var grade := SaveManager.get_selected_grade()
	if not SubjectRegistry.is_grade_supported(subject_id, grade):
		grade = 0
	var section_title := SubjectRegistry.get_section_title(subject_id, grade, SaveManager.get_section_index(subject_id, grade))
	var display_name := FillTheme.subject_display_name(subject_id, str(SubjectRegistry.get_subject(subject_id).get("display_name", subject_id)))
	if section_title.is_empty():
		_recommendation_label.text = "Tipp: 5 Minuten %s mit Fill." % display_name
	else:
		_recommendation_label.text = "Tipp: 5 Minuten %s – %s." % [display_name, section_title]


func _show_profile_editor() -> void:
	SFXManager.play_click()
	if is_instance_valid(_profile_overlay):
		return
	var overlay := PROFILE_SCENE.instantiate() as ProfileSetup
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	overlay.configure(true)
	overlay.completed.connect(_on_profile_saved)
	overlay.cancelled.connect(_close_profile_editor)
	_profile_overlay = overlay


func _on_profile_saved() -> void:
	_close_profile_editor()
	_refresh()
	var analytics := get_node_or_null("RootMargin/VBox/Main/Left/Analytics")
	if analytics != null:
		analytics.call("_rebuild")
	_show_toast("Profil gespeichert.")


func _close_profile_editor() -> void:
	if is_instance_valid(_profile_overlay):
		_profile_overlay.queue_free()
	_profile_overlay = null


func _refresh() -> void:
	_refresh_audio()
	coins_value.text = str(CoinManager.get_coins())
	sections_value.text = str(SaveManager.get_completed_sections())
	time_value.text = _format_time(AnalyticsManager.get_total_learning_time())
	accuracy_value.text = "%d %%" % int(round(AnalyticsManager.get_overall_accuracy() * 100.0))
	review_value.text = str(ReviewManager.get_due_count())
	subtitle_label.text = "%s · %s · Fortschritt & Einstellungen" % [
		SaveManager.get_profile_name(),
		FuehrerscheinManager.get_grade_label(SaveManager.get_selected_grade())
	]
	_refresh_children_card()
	var recent := SaveManager.get_recent_totals(7)
	var questions := int(recent.get("questions", 0))
	var correct := int(recent.get("correct", 0))
	var recent_accuracy := 0.0 if questions <= 0 else float(correct) / float(questions)
	week_summary.text = "Letzte 7 Tage: %d Aufgaben · %d %% richtig · %d Abschnitte · %s" % [
		questions,
		int(round(recent_accuracy * 100.0)),
		int(recent.get("sections", 0)),
		_format_time(int(recent.get("time_seconds", 0)))
	]
	pin_label.text = "PIN an" if SaveManager.is_pin_set() else "PIN aus"
	if _profile_button != null:
		_profile_button.tooltip_text = "Profil von %s bearbeiten" % SaveManager.get_profile_name()
	_update_recommendation()
	var enabled := SaveManager.is_minigames_enabled()
	toggle_button.text = "An" if enabled else "Aus"
	if enabled:
		FillTheme.apply_button_skin(toggle_button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	else:
		FillTheme.apply_button_skin(toggle_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(toggle_button, 18, FillTheme.WHITE if enabled else FillTheme.INK)
	var generator_enabled := TaskLibrary.is_enabled()
	generator_toggle.text = "An" if generator_enabled else "Aus"
	if generator_enabled:
		FillTheme.apply_button_skin(generator_toggle, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	else:
		FillTheme.apply_button_skin(generator_toggle, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(generator_toggle, 18, FillTheme.WHITE if generator_enabled else FillTheme.INK)
	generator_toggle.tooltip_text = "Aufgaben-Generator an/aus"
	generator_open_button.visible = generator_enabled
	if not generator_enabled:
		_close_generator()
	_refresh_neural_row()
	_refresh_fuehrerschein_card()


func _refresh_audio() -> void:
	music_slider.set_value_no_signal(SaveManager.get_music_volume())
	sfx_slider.set_value_no_signal(SaveManager.get_sfx_volume())
	media_slider.set_value_no_signal(SaveManager.get_media_volume())
	speech_slider.set_value_no_signal(SaveManager.get_tts_volume())
	music_value.text = _volume_text(music_slider.value)
	sfx_value.text = _volume_text(sfx_slider.value)
	media_value.text = _volume_text(media_slider.value)
	speech_value.text = _volume_text(speech_slider.value)


func _volume_text(value: float) -> String:
	return "%d %%" % int(round(value * 100.0))


func _on_music_volume_changed(value: float) -> void:
	MusicManager.set_volume(value)
	music_value.text = _volume_text(value)


func _on_sfx_volume_changed(value: float) -> void:
	SFXManager.set_volume(value)
	sfx_value.text = _volume_text(value)


func _on_sfx_drag_ended(value_changed: bool) -> void:
	if value_changed:
		SFXManager.play_click()


func _on_media_volume_changed(value: float) -> void:
	SFXManager.set_media_volume(value)
	media_value.text = _volume_text(value)


func _on_media_drag_ended(value_changed: bool) -> void:
	if value_changed:
		AnimalSounds.play("hund")


func _on_speech_volume_changed(value: float) -> void:
	TTSManager.set_volume(value)
	speech_value.text = _volume_text(value)


func _on_speech_drag_ended(value_changed: bool) -> void:
	if value_changed:
		TTSManager.speak("Hallo! Ich bin Fill.", "de")


func _refresh_neural_row() -> void:
	var neural_enabled := SaveManager.is_neural_voice_enabled()
	neural_button.text = "An" if neural_enabled else "Aus"
	if neural_enabled:
		FillTheme.apply_button_skin(neural_button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	else:
		FillTheme.apply_button_skin(neural_button, Color("#E4E9EC"), FillTheme.INK, 20)
	FillTheme.style_button_text(neural_button, 18, FillTheme.WHITE if neural_enabled else FillTheme.INK)
	if OS.has_feature("web"):
		neural_hint.text = "Browser-Stimme wird genutzt"
	elif TTSManager.is_piper_available():
		neural_hint.text = "Zusätzliche klare Stimme ist bereit"
	else:
		neural_hint.text = "Systemstimme wird genutzt"


func _on_neural_pressed() -> void:
	SFXManager.play_click()
	var enabling := not SaveManager.is_neural_voice_enabled()
	if enabling and OS.get_name() == "Linux" and not TTSManager.is_piper_available():
		_show_toast("Die Zusatzstimme ist auf diesem Gerät nicht installiert. Die Systemstimme bleibt aktiv.")
		return
	SaveManager.set_neural_voice_enabled(enabling)
	TTSManager.refresh_neural_voice()
	_refresh()


func _format_time(total_seconds: int) -> String:
	if total_seconds >= 3600:
		return "%d Std" % int(float(total_seconds) / 3600.0)
	if total_seconds >= 60:
		return "%d Min" % int(float(total_seconds) / 60.0)
	return "%d Sek" % total_seconds


func _on_toggle_pressed() -> void:
	SFXManager.play_click()
	SaveManager.set_minigames_enabled(not SaveManager.is_minigames_enabled())
	_refresh()


func _on_generator_toggle_pressed() -> void:
	SFXManager.play_click()
	var enabling := not TaskLibrary.is_enabled()
	TaskLibrary.set_enabled(enabling)
	if enabling:
		_show_toast("Aufgaben-Generator aktiviert.")
	else:
		_show_toast("Aufgaben-Generator ausgeschaltet. Eigene Aufgaben bleiben gespeichert.")
	_refresh()


func _on_generator_open_pressed() -> void:
	SFXManager.play_click()
	if not TaskLibrary.is_enabled():
		_show_toast("Bitte den Aufgaben-Generator zuerst einschalten.")
		return
	if is_instance_valid(_generator_overlay):
		return
	var overlay := TASK_GENERATOR_SCENE.instantiate() as Control
	if overlay == null:
		return
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 150
	if overlay.has_signal("back_requested"):
		overlay.connect("back_requested", _close_generator)
	_generator_overlay = overlay


func _close_generator() -> void:
	if is_instance_valid(_generator_overlay):
		_generator_overlay.queue_free()
	_generator_overlay = null


func _on_reset_pressed() -> void:
	SFXManager.play_click()
	reset_overlay.visible = true
	reset_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(reset_overlay, "modulate:a", 1.0, 0.15)


func _hide_reset_overlay() -> void:
	SFXManager.play_click()
	reset_overlay.visible = false


func _on_reset_confirmed() -> void:
	SFXManager.play_success()
	SaveManager.reset_progress()
	reset_overlay.visible = false
	_refresh()
	_show_toast("Fortschritt wurde gelöscht.")


func _on_coins_changed(_coins: int) -> void:
	_refresh()


func _on_analytics_updated(_subject_id: String) -> void:
	_refresh()


func _on_back_pressed() -> void:
	SFXManager.play_click()
	back_requested.emit()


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
	toast.position = Vector2((size.x - toast.size.x) * 0.5, size.y - toast.size.y - 28.0)
	toast.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(toast, "modulate:a", 1.0, 0.15)
	tween.tween_interval(2.0)
	tween.tween_property(toast, "modulate:a", 0.0, 0.35)
	tween.tween_callback(toast.queue_free)
