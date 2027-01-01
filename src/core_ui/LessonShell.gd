class_name LessonShell
extends Control

signal answer_submitted(answer: String)
signal feedback_finished
signal feedback_choice(action: String)
signal wimmel_completed
signal back_requested
signal restart_requested
signal menu_requested
signal exit_confirmed

const NUM_PAD_SCENE := preload("res://src/core_ui/NumpadUI.tscn")
const KEYBOARD_SCENE := preload("res://src/core_ui/FullKeyboardUI.tscn")
const REWARD_COIN_SCENE := preload("res://src/core_ui/RewardCoin.tscn")
const FILL_WAVE := preload("res://assets/mascot/fill_wave.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")
const FILL_WAVE_HD := preload("res://assets/mascot/hd/fill_wave.png")
const FILL_CHEER_HD := preload("res://assets/mascot/hd/fill_cheer.png")
const FILL_SAD_HD := preload("res://assets/mascot/hd/fill_sad.png")
const CHECK_ICON := preload("res://assets/ui/icon_check.png")
const CROSS_ICON := preload("res://assets/ui/icon_cross.png")
const SPEAKER_ICON := preload("res://assets/ui/icon_speaker.png")
const KNOWLEDGE_ICON := preload("res://assets/ui/icon_wissen_gezeichnet.png")
const STICKER_UNLOCK_SCENE := preload("res://src/core_ui/StickerUnlockView.tscn")
const WIMMEL_GAME_SCENE := preload("res://src/minigames/wimmel/WimmelGame.tscn")
const HOME_SCENE := "res://main.tscn"

var _subject: Dictionary = {}
var _task: Dictionary = {}
var _current_index := -1
var _total := 10
var _task_serial := 0
var _handler_cache: Dictionary = {}
var _input_locked := false
var _selected_value := ""
var _text_input: Node
var _confirm_button: Button
var _choice_buttons: Array[Button] = []
var _action_buttons: Array[Button] = []
var _audio_player: AudioStreamPlayer
var _drop_zone: DropZone
var _visual_answer_label: Label
var _puzzle_blank_label: Label
var _order_tiles: Array[DragTile] = []
var _order_slots: Array[DropZone] = []
var _order_slot_values: Array[String] = []
var _order_slot_tiles: Array[int] = []
var _placement_board: PlacementBoard
var _placement_pieces: Array[PlacementPiece] = []
var _placement_selected := ""
var _wimmel_game: WimmelGame
var _coin_tween: Tween
var _match_cards: Array[Dictionary] = []
var _match_selected: Array[Dictionary] = []
var _match_answer := ""
var _match_memory := false
var _match_busy := false
var _match_generation := 0
var _sort_bins: Array[Dictionary] = []
var _sort_tiles: Array[Dictionary] = []
var _sort_selected := -1
var _story_cards: Array[Dictionary] = []
var _story_order: Array[int] = []
var _story_answers: Array[String] = []
var _story_questions: Array = []
var _story_box: VBoxContainer
var _story_phase := 0
var _clock_hour_slider: HSlider
var _clock_minute_slider: HSlider
var _clock_face: ClockFace
var _clock_hour_label: Label
var _clock_minute_label: Label
var _trace_canvas: TraceCanvas
var _trace_status: Label
var _rhythm_count := 0
var _rhythm_timer: Timer
var _rhythm_target := 0
var _experiment_predict := ""
var _experiment_explain := ""
var _experiment_box: VBoxContainer
var _experiment_explain_host: VBoxContainer
var _experiment_observation_label: Label
var _experiment_confirm: Button
var _scenario_steps: Array = []
var _scenario_index := 0
var _scenario_answers: Array[String] = []
var _scenario_selected := ""
var _scenario_selected_label := ""
var _scenario_choice_buttons: Array[Button] = []
var _scenario_continue: Button
var _scenario_box: VBoxContainer
var _source_selected: Array[String] = []
var _extra_sliders: Array[HSlider] = []
var _numpad: NumpadUI
var _numpad_visual: Control
var _spot_selected := -1
var _spot_fix := ""
var _story_choice_rows: Array = []
var _balance_sum := 0
var _balance_sum_label: Label
var _balance_flow: HFlowContainer
var _balance_placed: Array[Dictionary] = []
var _number_line_value_label: Label
var _bar_selected := ""
var _money_paid := 0
var _show_money_total := true
var _money_label: Label
var _money_flow: HFlowContainer
var _money_placed: Array[Dictionary] = []
var _knowledge_button: Button
var _knowledge_popup: Control
var _feedback_choice_overlay: Control
var _hint_button: Button
var _scratchpad_button: Button
var _scratchpad_overlay: ScratchpadOverlay
var _header_toggle: Button
var _header_restore: Button
var _header_hidden := false

const HEADER_HEIGHT := 76.0
var _exit_overlay: Control
var _session_stickers: Array[Dictionary] = []
var _sticker_unlock_view: Control

## Innenabstand des Aufgaben-Zettels (links, oben, rechts, unten); links
## bleibt Platz für den roten Heftrand. Auf kleinen Bildschirmen schmaler,
## damit Ziffernfeld und Tastatur so viel Platz haben wie vorher.
const TASK_CARD_PADDING := Vector4(40, 18, 26, 18)
const TASK_CARD_PADDING_COMPACT := Vector4(32, 12, 16, 10)

@onready var back_button: Button = $TopBar/HBox/BackButton
@onready var subject_icon: TextureRect = $TopBar/HBox/SubjectPill/Row/SubjectIcon
@onready var subject_label: Label = $TopBar/HBox/SubjectPill/Row/SubjectBox/SubjectLabel
@onready var subject_tagline: Label = $TopBar/HBox/SubjectPill/Row/SubjectBox/SubjectTagline
@onready var progress_tracker: ProgressTracker = $TopBar/HBox/ProgressPill/Row/ProgressTracker
@onready var progress_label: Label = $TopBar/HBox/ProgressPill/Row/ProgressLabel
@onready var coin_pill: PanelContainer = $TopBar/HBox/CoinPill
@onready var coin_label: Label = $TopBar/HBox/CoinPill/CoinRow/CoinLabel
@onready var fill_button: TextureButton = $Main/HBox/MascotColumn/FillButton
@onready var speaker_button: SpeakerButton = $Main/HBox/MascotColumn/SpeakerButton
@onready var fill_name: Label = $Main/HBox/MascotColumn/FillName
@onready var speech_label: Label = $Main/HBox/MascotColumn/SpeechBubble/SpeechScroll/SpeechLabel
@onready var speech_scroll: ScrollContainer = $Main/HBox/MascotColumn/SpeechBubble/SpeechScroll
@onready var _speech_bubble_panel: PanelContainer = $Main/HBox/MascotColumn/SpeechBubble
@onready var _speech_bubble_tail: Polygon2D = $Main/HBox/MascotColumn/SpeechBubble/Tail
@onready var mascot_column: VBoxContainer = $Main/HBox/MascotColumn
@onready var actions_column: VBoxContainer = $Main/HBox/MascotColumn/Actions
@onready var task_counter: Label = $Main/HBox/TaskColumn/TaskCard/VBox/TaskCounter
@onready var passage_card: PanelContainer = $Main/HBox/TaskColumn/TaskCard/VBox/PassageCard
@onready var passage_label: Label = $Main/HBox/TaskColumn/TaskCard/VBox/PassageCard/Scroll/PassageLabel
@onready var prompt_image: TextureRect = $Main/HBox/TaskColumn/TaskCard/VBox/PromptRow/PromptImage
@onready var prompt_label: Label = $Main/HBox/TaskColumn/TaskCard/VBox/PromptRow/Prompt
@onready var tts_hint: Label = $Main/HBox/TaskColumn/TaskCard/VBox/TtsHint
@onready var answer_display: PanelContainer = $Main/HBox/TaskColumn/TaskCard/VBox/AnswerDisplay
@onready var answer_label: Label = $Main/HBox/TaskColumn/TaskCard/VBox/AnswerDisplay/AnswerLabel
@onready var input_host: VBoxContainer = $Main/HBox/TaskColumn/TaskCard/VBox/InputScroll/InputHost
@onready var input_scroll: ScrollContainer = $Main/HBox/TaskColumn/TaskCard/VBox/InputScroll
@onready var feedback_layer: Control = $FeedbackLayer
@onready var feedback_badge: TextureRect = $FeedbackLayer/FeedbackBadge
@onready var reward_layer: Control = $RewardLayer
@onready var result_overlay: Control = $ResultOverlay
@onready var result_fill: TextureRect = $ResultOverlay/Center/ResultCard/VBox/ResultFill
@onready var result_title: Label = $ResultOverlay/Center/ResultCard/VBox/ResultTitle
@onready var result_stats: Label = $ResultOverlay/Center/ResultCard/VBox/ResultStats
@onready var result_message: Label = $ResultOverlay/Center/ResultCard/VBox/ResultMessage
@onready var restart_button: Button = $ResultOverlay/Center/ResultCard/VBox/Buttons/RestartButton
@onready var menu_button: Button = $ResultOverlay/Center/ResultCard/VBox/Buttons/MenuButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	# Aufgabenfeld als Karopapier-Zettel (wie Mini-Games und Stickerbuch);
	# links Platz für den roten Heftrand. Ohne Klebeband, damit nichts in
	# die Kopfzeile ragt.
	GameCard.dress_card(get_node_or_null("Main/HBox/TaskColumn/TaskCard") as PanelContainer, GameCard.BUTTON_YELLOW, 9, false, TASK_CARD_PADDING)
	FillTheme.style_title(subject_label, 21, FillTheme.TEAL_DEEP)
	FillTheme.style_label(subject_tagline, 12, FillTheme.MUTED, false)
	FillTheme.style_title(progress_label, 20, FillTheme.TEAL_DEEP)
	FillTheme.style_title(task_counter, 15, FillTheme.MUTED)
	FillTheme.style_title(prompt_label, 34, FillTheme.INK)
	FillTheme.style_label(tts_hint, 15, Color("#8A3B00"), false)
	FillTheme.style_label(passage_label, 21, FillTheme.INK, false)
	FillTheme.style_title(fill_name, 20, FillTheme.TEAL_DEEP)
	FillTheme.style_label(speech_label, 17, FillTheme.TEAL_DEEP, true)
	speech_label.max_lines_visible = -1
	speech_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	FillTheme.style_title(result_title, 32, FillTheme.TEAL_DEEP)
	FillTheme.style_title(result_stats, 24, FillTheme.INK)
	FillTheme.style_label(result_message, 17, FillTheme.MUTED, false)
	FillTheme.style_title(answer_label, 32, FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 24)
	FillTheme.style_button_text(back_button, 20, FillTheme.TEAL_DEEP)
	back_button.add_theme_color_override("font_disabled_color", FillTheme.TEAL_DEEP)
	back_button.pressed.connect(_on_back_pressed)
	_style_action_button(speaker_button)
	fill_button.texture_normal = FILL_WAVE_HD
	fill_button.pressed.connect(_on_speak_requested)
	speaker_button.speak_requested.connect(_on_speak_requested)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	TTSManager.speak_loading.connect(_on_speak_loading)
	TTSManager.speak_started.connect(_on_speak_started)
	TTSManager.speak_finished.connect(_on_speak_finished)
	_build_hint_button()
	_build_scratchpad_button()
	_build_header_toggle()
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	feedback_badge.visible = false
	result_overlay.visible = false
	answer_display.visible = false
	_audio_player = AudioStreamPlayer.new()
	add_child(_audio_player)
	CoinManager.coins_changed.connect(_on_coins_changed)
	RewardManager.sticker_unlocked.connect(_on_sticker_unlocked)
	_on_coins_changed(CoinManager.get_coins())
	_speech_bubble_panel.resized.connect(_position_speech_tail)
	input_scroll.resized.connect(_sync_input_host_height)
	input_host.minimum_size_changed.connect(_sync_input_host_height)
	resized.connect(_on_shell_resized)
	_on_shell_resized()
	call_deferred("_sync_input_host_height")


func setup(subject: Dictionary) -> void:
	_subject = subject.duplicate(true)
	var subject_id := str(_subject.get("id", ""))
	if bool(_subject.get("review", false)):
		subject_label.text = str(_subject.get("display_name", "Wiederholen"))
	else:
		subject_label.text = FillTheme.subject_display_name(subject_id, str(_subject.get("display_name", "Lernen")))
	subject_tagline.text = _grade_label(SaveManager.get_selected_grade())
	subject_icon.texture = FillTheme.subject_icon(subject_id)
	FillTheme.apply_icon_filter(subject_icon, subject_icon.texture)
	progress_tracker.setup(10)
	fill_button.texture_normal = FILL_WAVE_HD
	_on_coins_changed(CoinManager.get_coins())


func _on_sticker_unlocked(sticker: Dictionary) -> void:
	_session_stickers.append(sticker.duplicate(true))


func set_task(task: Dictionary, index: int, total: int) -> void:
	if index == 0:
		_session_stickers.clear()
	_task = task.duplicate(true)
	if is_instance_valid(_wimmel_game):
		_wimmel_game.queue_free()
		_wimmel_game = null
	_current_index = index
	_total = total
	_selected_value = ""
	_input_locked = false
	_text_input = null
	_confirm_button = null
	_choice_buttons.clear()
	_action_buttons.clear()
	if is_instance_valid(_knowledge_button):
		_knowledge_button.queue_free()
	_knowledge_button = null
	if is_instance_valid(_knowledge_popup):
		_knowledge_popup.queue_free()
	_knowledge_popup = null
	if is_instance_valid(_feedback_choice_overlay):
		_feedback_choice_overlay.queue_free()
	_feedback_choice_overlay = null
	_reset_scratchpad()
	if _scratchpad_button != null:
		_scratchpad_button.visible = _task_has_scratchpad()
	_drop_zone = null
	_visual_answer_label = null
	_puzzle_blank_label = null
	_number_line_value_label = null
	_order_tiles.clear()
	_order_slots.clear()
	_order_slot_values.clear()
	_order_slot_tiles.clear()
	_placement_board = null
	_placement_pieces.clear()
	_placement_selected = ""
	_extra_sliders.clear()
	result_overlay.visible = false
	feedback_badge.visible = false
	fill_button.texture_normal = FILL_WAVE_HD
	back_button.disabled = false
	TTSManager.stop()
	task_counter.text = "Aufgabe %d von %d" % [index + 1, total]
	progress_label.text = "%d/%d" % [index + 1, total]
	var task_type := str(_task.get("type", "choice")).to_lower()
	var prompt_text := str(_task.get("prompt", ""))
	prompt_label.text = prompt_text
	var prompt_size := 34
	if prompt_text.length() > 140:
		prompt_size = 23
	elif prompt_text.length() > 90:
		prompt_size = 27
	elif prompt_text.length() > 60:
		prompt_size = 30
	if get_viewport_rect().size.y < 620.0:
		prompt_size = mini(prompt_size, 28)
	if task_type == "keyboard" or task_type == "dictation":
		if size.y < 560.0:
			prompt_size = mini(prompt_size, 18)
		elif size.y < 640.0:
			prompt_size = mini(prompt_size, 20)
		elif size.y < 700.0:
			prompt_size = mini(prompt_size, 23)
		else:
			prompt_size = mini(prompt_size, 28)
	FillTheme.style_title(prompt_label, prompt_size, FillTheme.INK)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if prompt_text.length() <= 70 else HORIZONTAL_ALIGNMENT_LEFT
	prompt_label.scale = Vector2.ONE
	prompt_label.modulate = Color.WHITE
	speech_label.text = _encouragement(task_type)
	_update_speech_bubble_height()
	speech_label.tooltip_text = ""
	if _speech_bubble_panel != null:
		_speech_bubble_panel.tooltip_text = ""
	tts_hint.visible = false
	prompt_image.texture = null
	prompt_image.visible = false
	var prompt_image_path := str(_task.get("prompt_image", "")).strip_edges()
	if not prompt_image_path.is_empty() and ResourceLoader.exists(prompt_image_path):
		var image_resource := load(prompt_image_path)
		if image_resource is Texture2D:
			prompt_image.texture = image_resource as Texture2D
			FillTheme.apply_icon_filter(prompt_image, image_resource as Texture2D)
			prompt_image.visible = true
	var passage_text := str(_task.get("passage", "")).strip_edges()
	passage_label.text = passage_text
	passage_card.visible = not passage_text.is_empty()
	var is_sort_bins := task_type == "sort_bins"
	passage_card.custom_minimum_size = Vector2(0, 72 if is_sort_bins else (80 if get_viewport_rect().size.y < 620.0 else 104))
	passage_label.add_theme_font_size_override("font_size", 18 if is_sort_bins else 21)
	answer_label.text = "?"
	answer_label.add_theme_color_override("font_color", FillTheme.MUTED)
	answer_display.visible = task_type == "numpad" or task_type == "dictation" or task_type == "keyboard"
	if answer_display.visible:
		if task_type == "dictation" or task_type == "keyboard":
			answer_display.custom_minimum_size = Vector2(0, 44 if size.y < 640.0 else 52)
		else:
			answer_display.custom_minimum_size = Vector2(0, 62)
	if _hint_button != null:
		_hint_button.visible = true
	_clear_input_host()
	# Der Aufgabenbereich bleibt immer kompakt. Würde er sich vertikal
	# ausdehnen, wüchse die Mindesthöhe der Karte über den Bildschirm hinaus
	# und der Inhalt würde Kopfzeile, Seitenleiste und Ziel-Leiste verdecken.
	input_host.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var task_handler := LessonTaskRegistry.handler_for_type(task_type, self)
	if task_handler != null:
		task_handler.call("build", _task)
	else:
		_build_choice(_get_choices(), false)
	progress_tracker.set_current(index)
	call_deferred("_sync_input_host_height")
	get_tree().create_timer(0.12).timeout.connect(_sync_input_host_height)
	_schedule_autoplay()


func show_feedback(correct: bool) -> void:
	_hide_scratchpad()
	_input_locked = true
	back_button.disabled = true
	_set_input_enabled(false)
	feedback_badge.texture = CHECK_ICON if correct else CROSS_ICON
	FillTheme.apply_icon_filter(feedback_badge, feedback_badge.texture)
	feedback_badge.visible = true
	fill_button.texture_normal = FILL_CHEER_HD if correct else FILL_SAD_HD
	progress_tracker.mark(_current_index, correct)
	speech_label.text = "Super gemacht!" if correct else "Fast! Du schaffst das!"
	_update_speech_bubble_height()
	speech_label.tooltip_text = ""
	if _speech_bubble_panel != null:
		_speech_bubble_panel.tooltip_text = ""
	var fill_rect := fill_button.get_global_rect()
	feedback_badge.global_position = Vector2(fill_rect.position.x + fill_rect.size.x - 58.0, fill_rect.position.y + 18.0)
	feedback_badge.pivot_offset = feedback_badge.size * 0.5
	feedback_badge.scale = Vector2(0.4, 0.4)
	if correct:
		SFXManager.play_success()
	else:
		SFXManager.play_error()
	var tween := create_tween()
	tween.tween_property(feedback_badge, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.0).timeout
	feedback_badge.visible = false
	feedback_badge.scale = Vector2.ONE
	if correct:
		feedback_finished.emit()
		return
	_show_feedback_choice()


func _show_feedback_choice() -> void:
	if is_instance_valid(_feedback_choice_overlay):
		return
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(600, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_LIGHT, 24, 22, 16))
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Fast geschafft!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 26, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var hint := Label.new()
	hint.text = "Schau noch einmal genau hin – du schaffst das!"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint, 15, FillTheme.MUTED, false)
	box.add_child(hint)
	var retry := _make_wide_button("Nochmal versuchen", FillTheme.TEAL_STRONG, FillTheme.WHITE)
	retry.pressed.connect(_on_feedback_choice_pressed.bind("retry"))
	box.add_child(retry)
	var solution := _make_wide_button("Lösung zeigen", FillTheme.YELLOW, FillTheme.TEAL_DEEP)
	solution.pressed.connect(_on_feedback_choice_pressed.bind("solution"))
	box.add_child(solution)
	var skip_wrap := CenterContainer.new()
	box.add_child(skip_wrap)
	var skip := Button.new()
	skip.text = "Weiter"
	skip.custom_minimum_size = Vector2(180, 40)
	skip.focus_mode = Control.FOCUS_ALL
	skip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(skip, Color(1, 1, 1, 0), FillTheme.MUTED, 16)
	FillTheme.style_button_text(skip, 15, FillTheme.MUTED)
	skip.pressed.connect(_on_feedback_choice_pressed.bind("continue"))
	skip_wrap.add_child(skip)
	overlay.z_index = 90
	add_child(overlay)
	_feedback_choice_overlay = overlay


func _on_feedback_choice_pressed(action: String) -> void:
	SFXManager.play_click()
	if action == "solution":
		_show_solution()
		return
	_close_feedback_choice()
	feedback_choice.emit(action)


func _show_solution() -> void:
	_close_feedback_choice()
	if str(_task.get("type", "")).to_lower() == "place_parts":
		_show_placement_solution()
		return
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(680, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_LIGHT, 24, 22, 16))
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Richtige Lösung"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var answer := _solution_answer_text()
	var answer_label := Label.new()
	answer_label.text = answer
	answer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(answer_label, 30, FillTheme.INK)
	box.add_child(answer_label)
	var next_label := Label.new()
	next_label.text = "Tippe auf Weiter, wenn du die Lösung gesehen hast."
	next_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(next_label, 16, FillTheme.MUTED, false)
	box.add_child(next_label)
	var continue_button := _make_wide_button("Weiter", FillTheme.TEAL_DEEP, FillTheme.WHITE)
	continue_button.pressed.connect(_on_solution_continue)
	box.add_child(continue_button)
	overlay.z_index = 90
	add_child(overlay)
	_feedback_choice_overlay = overlay


func _solution_answer_text() -> String:
	return TaskCopy.solution_answer_text(_task)


func _show_placement_solution() -> void:
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(700, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_LIGHT, 24, 20, 14))
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	panel.add_child(box)
	var title := Label.new()
	title.text = "So ist es richtig"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	box.add_child(title)

	var board_aspect := clampf(float(_task.get("board_aspect", 1.6)), 1.2, 2.2)
	var holder := AspectRatioContainer.new()
	holder.ratio = board_aspect
	holder.stretch_mode = AspectRatioContainer.STRETCH_WIDTH_CONTROLS_HEIGHT
	holder.custom_minimum_size = Vector2(600, 600.0 / board_aspect)
	holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var board := PlacementBoard.new()
	holder.add_child(board)
	board.setup(_task, false)
	board.show_solution()
	box.add_child(holder)

	var explanation := str(_task.get("explanation", "")).strip_edges()
	if not explanation.is_empty():
		var explanation_label := Label.new()
		explanation_label.text = explanation
		explanation_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		explanation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(explanation_label, 15, FillTheme.INK, false)
		box.add_child(explanation_label)

	var continue_button := _make_wide_button("Weiter", FillTheme.TEAL_DEEP, FillTheme.WHITE)
	continue_button.custom_minimum_size = Vector2(0, 50)
	continue_button.pressed.connect(_on_solution_continue)
	box.add_child(continue_button)
	overlay.z_index = 90
	add_child(overlay)
	_feedback_choice_overlay = overlay


func _on_solution_continue() -> void:
	SFXManager.play_click()
	_close_feedback_choice()
	feedback_finished.emit()


func _close_feedback_choice() -> void:
	if is_instance_valid(_feedback_choice_overlay):
		_feedback_choice_overlay.queue_free()
	_feedback_choice_overlay = null


func show_exit_confirm() -> void:
	if is_instance_valid(_exit_overlay):
		return
	TTSManager.stop()
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(560, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_LIGHT, 24, 22, 16))
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Runde beenden?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 26, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var message := Label.new()
	message.text = "Dein Fortschritt in dieser Runde geht verloren. Du kannst weitermachen oder zum Start zurück."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(message, 16, FillTheme.MUTED, false)
	box.add_child(message)
	var keep := _make_wide_button("Weiterlernen", FillTheme.TEAL_STRONG, FillTheme.WHITE)
	keep.pressed.connect(_close_exit_overlay)
	box.add_child(keep)
	var leave := _make_wide_button("Beenden", FillTheme.ERROR, FillTheme.WHITE)
	leave.pressed.connect(_on_exit_confirmed)
	box.add_child(leave)
	overlay.z_index = 90
	add_child(overlay)
	_exit_overlay = overlay


func _close_exit_overlay() -> void:
	SFXManager.play_click()
	if is_instance_valid(_exit_overlay):
		_exit_overlay.queue_free()
	_exit_overlay = null


func _on_exit_confirmed() -> void:
	SFXManager.play_click()
	_close_exit_overlay()
	exit_confirmed.emit()


func show_result(correct_count: int, total: int, success: bool) -> void:
	_input_locked = true
	back_button.disabled = true
	feedback_badge.visible = false
	result_fill.texture = FILL_CHEER if success else FILL_SAD
	result_title.text = "Super gemacht!" if success else "Das war knapp!"
	result_stats.text = "%d von %d richtig" % [correct_count, total]
	if success and not _session_stickers.is_empty():
		var reward_coins := 1
		var first_title := ""
		for sticker in _session_stickers:
			reward_coins += int(sticker.get("coins", 0))
			if first_title.is_empty():
				first_title = str(sticker.get("title", "Sticker"))
		var reward_text := "Neuer Sticker: %s" % first_title
		if _session_stickers.size() > 1:
			reward_text = "Neue Sticker: %s +%d weitere" % [first_title, _session_stickers.size() - 1]
		if reward_coins > 0 and SaveManager.is_minigames_enabled():
			reward_text += " · +%d Münzen" % reward_coins
		result_message.text = reward_text
	elif success and SaveManager.is_minigames_enabled():
		result_message.text = "Du hast eine Münze verdient!"
	else:
		result_message.text = "Weiter so!" if success else "Nicht aufgeben – beim nächsten Mal klappt es!"
	restart_button.visible = true
	restart_button.text = "Neue Aufgaben" if success else "Nochmal versuchen"
	var accent := FillTheme.SUCCESS if success else FillTheme.YELLOW
	var text_color := FillTheme.WHITE if success else FillTheme.TEAL_DEEP
	FillTheme.apply_button_skin(restart_button, accent, text_color, 24)
	FillTheme.style_button_text(restart_button, 22, text_color)
	FillTheme.apply_button_skin(menu_button, FillTheme.NEUTRAL_BG, FillTheme.INK, 24)
	FillTheme.style_button_text(menu_button, 20, FillTheme.INK)
	TTSManager.stop()
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0
	_present_sticker_unlock.call_deferred()


func _present_sticker_unlock() -> void:
	if _session_stickers.is_empty() or is_instance_valid(_sticker_unlock_view):
		return
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree() or _session_stickers.is_empty() or is_instance_valid(_sticker_unlock_view):
		return
	var view: Control = STICKER_UNLOCK_SCENE.instantiate() as Control
	if view == null:
		return
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	view.z_index = 160
	_sticker_unlock_view = view
	var coins_total := 0
	for sticker in _session_stickers:
		coins_total += int(sticker.get("coins", 0))
	view.call("setup", _session_stickers, coins_total if SaveManager.is_minigames_enabled() else 0)
	view.connect("continue_requested", Callable(self, "_on_sticker_unlock_continue"))
	view.connect("menu_requested", Callable(self, "_on_sticker_unlock_menu"))


func _clear_sticker_unlock() -> void:
	if is_instance_valid(_sticker_unlock_view):
		_sticker_unlock_view.queue_free()
	_sticker_unlock_view = null


func _on_sticker_unlock_continue() -> void:
	_clear_sticker_unlock()
	_on_restart_pressed()


func _on_sticker_unlock_menu() -> void:
	_clear_sticker_unlock()
	TTSManager.stop()
	SceneTransition.change_scene(HOME_SCENE)


func set_result_copy(title: String, message: String) -> void:
	result_title.text = title
	result_message.text = message


func set_result_menu_label(text: String) -> void:
	menu_button.text = text


func set_result_restart_label(text: String) -> void:
	restart_button.text = text


func show_unavailable(message: String) -> void:
	_input_locked = true
	back_button.disabled = true
	feedback_badge.visible = false
	result_fill.texture = FILL_SAD
	result_title.text = "Keine Aufgaben gefunden"
	result_stats.text = ""
	result_message.text = message
	restart_button.visible = false
	FillTheme.apply_button_skin(menu_button, FillTheme.NEUTRAL_BG, FillTheme.INK, 24)
	FillTheme.style_button_text(menu_button, 20, FillTheme.INK)
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0


func play_reward_animation() -> void:
	if not SaveManager.is_minigames_enabled():
		return
	var coin := REWARD_COIN_SCENE.instantiate() as RewardCoin
	reward_layer.add_child(coin)
	coin.play(fill_button.get_global_rect().get_center(), coin_pill.get_global_rect().get_center())


func _build_numpad() -> void:
	var handler: Variant = _handler_for("_build_numpad")
	if handler != null:
		handler.call("_build_numpad")
func _build_keyboard() -> void:
	var handler: Variant = _handler_for("_build_keyboard")
	if handler != null:
		handler.call("_build_keyboard")
func _build_choice(options: Array, with_audio: bool) -> void:
	var handler: Variant = _handler_for("_build_choice")
	if handler != null:
		handler.call("_build_choice", options, with_audio)
func _build_learn_quiz() -> void:
	var handler: Variant = _handler_for("_build_learn_quiz")
	if handler != null:
		handler.call("_build_learn_quiz")
func _add_knowledge_button(label_text: String = "Wissen", tooltip: String = "Merksätze anzeigen und vorlesen") -> void:
	if actions_column == null:
		return
	var button := Button.new()
	button.name = "KnowledgeButton"
	button.text = label_text
	button.icon = KNOWLEDGE_ICON
	FillTheme.apply_icon_filter(button, KNOWLEDGE_ICON)
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(button, 17, FillTheme.TEAL_DEEP)
	button.pressed.connect(_open_knowledge_popup)
	actions_column.add_child(button)
	_knowledge_button = button


## Merksätze für den Wissen-Kasten: info_items hat Vorrang, ersatzweise
## werden info bzw. explanation (auch mehrzeilig) gelesen. Leere Einträge
## werden verworfen, damit der Kasten nie ohne sichtbaren Merksatz bleibt.
func _knowledge_facts() -> Array[String]:
	var facts: Array[String] = []
	var raw_items: Variant = _task.get("info_items", [])
	if raw_items is Array:
		for raw in (raw_items as Array):
			for line in str(raw).split("\n", false):
				var text := line.strip_edges()
				if not text.is_empty() and not facts.has(text):
					facts.append(text)
	if facts.is_empty():
		var fallback := str(_task.get("info", "")).strip_edges()
		if fallback.is_empty():
			fallback = str(_task.get("explanation", "")).strip_edges()
		for line in fallback.split("\n", false):
			var text := line.strip_edges()
			if not text.is_empty() and not facts.has(text):
				facts.append(text)
	return facts


func _open_knowledge_popup() -> void:
	if _input_locked or is_instance_valid(_knowledge_popup):
		return
	SFXManager.play_click()
	TTSManager.stop()
	var popup := Control.new()
	popup.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup.add_child(center)
	var panel := PanelContainer.new()
	var popup_width := clampf(get_viewport_rect().size.x - 80.0, 520.0, 760.0)
	panel.custom_minimum_size = Vector2(popup_width, 0)
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.PANEL_LIGHT, 24, 20, 14))
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(content)
	var title := Label.new()
	title.text = str(_task.get("info_title", "Warum ist das so?" if not str(_task.get("explanation", "")).strip_edges().is_empty() else "Wissen"))
	if title.text.strip_edges().is_empty():
		title.text = "Warum ist das so?" if not str(_task.get("explanation", "")).strip_edges().is_empty() else "Wissen"
	FillTheme.style_title(title, 24, FillTheme.TEAL_DEEP)
	content.add_child(title)
	var facts := _knowledge_facts()
	if facts.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Keine Merksätze hinterlegt."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(empty_label, 16, FillTheme.MUTED, false)
		content.add_child(empty_label)
	else:
		if facts.size() > 1:
			var all_button := _make_wide_button("🔊 Alle Merksätze anhören", FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP)
			all_button.custom_minimum_size = Vector2(0, 44)
			all_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			all_button.add_theme_font_size_override("font_size", 16)
			all_button.tooltip_text = "Alle Merksätze nacheinander vorlesen"
			all_button.pressed.connect(_on_learn_all_facts.bind(facts))
			content.add_child(all_button)
		for fact in facts:
			var fact_text := str(fact)
			if fact_text.strip_edges().is_empty():
				continue
			var fact_button := _make_wide_button(fact_text, FillTheme.WHITE, FillTheme.INK)
			fact_button.custom_minimum_size = Vector2(0, 44)
			fact_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			fact_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fact_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
			fact_button.add_theme_font_size_override("font_size", 16)
			fact_button.tooltip_text = "Antippen zum Vorlesen"
			fact_button.pressed.connect(_on_learn_fact.bind(fact_text))
			content.add_child(fact_button)
	var close_button := _make_wide_button("Zurück zur Frage", FillTheme.TEAL_DEEP, FillTheme.WHITE)
	close_button.pressed.connect(_close_knowledge_popup)
	content.add_child(close_button)
	popup.z_index = 90
	add_child(popup)
	_knowledge_popup = popup
	if not facts.is_empty():
		_on_learn_all_facts(facts)


func _on_learn_all_facts(facts: Array[String]) -> void:
	if _input_locked or facts.is_empty():
		return
	TTSManager.stop()
	TTSManager.speak(" ".join(facts), _choice_language())


func _close_knowledge_popup() -> void:
	SFXManager.play_click()
	TTSManager.stop()
	if is_instance_valid(_knowledge_popup):
		_knowledge_popup.queue_free()
	_knowledge_popup = null
	if is_instance_valid(_feedback_choice_overlay):
		_feedback_choice_overlay.queue_free()
	_feedback_choice_overlay = null


func _on_learn_fact(fact: String) -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	TTSManager.stop()
	TTSManager.speak(fact, _choice_language())


func _make_choice_box(options: Array, with_audio: bool) -> VBoxContainer:
	var handler: Variant = _handler_for("_make_choice_box")
	if handler != null:
		var __result: VBoxContainer = handler.call("_make_choice_box", options, with_audio)
		return __result
	return null
func _make_image_button(texture: Texture2D, label_text: String) -> Button:
	var handler: Variant = _handler_for("_make_image_button")
	if handler != null:
		var __result: Button = handler.call("_make_image_button", texture, label_text)
		return __result
	return null
func _has_image_choices(options: Array) -> bool:
	var handler: Variant = _handler_for("_has_image_choices")
	if handler != null:
		var __result: bool = handler.call("_has_image_choices", options)
		return __result
	return false
func _has_color_choices(options: Array) -> bool:
	var handler: Variant = _handler_for("_has_color_choices")
	if handler != null:
		var __result: bool = handler.call("_has_color_choices", options)
		return __result
	return false
func _choice_color(choice: Variant) -> String:
	var handler: Variant = _handler_for("_choice_color")
	if handler != null:
		var __result: String = handler.call("_choice_color", choice)
		return __result
	return ""
func _make_swatch_button(choice: Variant) -> Button:
	var handler: Variant = _handler_for("_make_swatch_button")
	if handler != null:
		var __result: Button = handler.call("_make_swatch_button", choice)
		return __result
	return null
func _contrast_text_color(color: Color) -> Color:
	var handler: Variant = _handler_for("_contrast_text_color")
	if handler != null:
		var __result: Color = handler.call("_contrast_text_color", color)
		return __result
	return Color.WHITE
func _choice_value(choice: Variant) -> String:
	var handler: Variant = _handler_for("_choice_value")
	if handler != null:
		var __result: String = handler.call("_choice_value", choice)
		return __result
	return ""
func _choice_label(choice: Variant) -> String:
	var handler: Variant = _handler_for("_choice_label")
	if handler != null:
		var __result: String = handler.call("_choice_label", choice)
		return __result
	return ""
func _choice_image(choice: Variant) -> Texture2D:
	var handler: Variant = _handler_for("_choice_image")
	if handler != null:
		var __result: Texture2D = handler.call("_choice_image", choice)
		return __result
	return null
func _build_drag(options: Array) -> void:
	var handler: Variant = _handler_for("_build_drag")
	if handler != null:
		handler.call("_build_drag", options)
func _make_drag_box(options: Array) -> VBoxContainer:
	var handler: Variant = _handler_for("_make_drag_box")
	if handler != null:
		var __result: VBoxContainer = handler.call("_make_drag_box", options)
		return __result
	return null
func _build_puzzle() -> void:
	var handler: Variant = _handler_for("_build_puzzle")
	if handler != null:
		handler.call("_build_puzzle")
func _build_number_house() -> void:
	var handler: Variant = _handler_for("_build_number_house")
	if handler != null:
		handler.call("_build_number_house")
func _build_missing_number() -> void:
	var handler: Variant = _handler_for("_build_missing_number")
	if handler != null:
		handler.call("_build_missing_number")
func _make_puzzle_blank_card() -> PanelContainer:
	var handler: Variant = _handler_for("_make_puzzle_blank_card")
	if handler != null:
		var __result: PanelContainer = handler.call("_make_puzzle_blank_card")
		return __result
	return null
func _make_puzzle_numpad() -> HBoxContainer:
	var handler: Variant = _handler_for("_make_puzzle_numpad")
	if handler != null:
		var __result: HBoxContainer = handler.call("_make_puzzle_numpad")
		return __result
	return null
func _build_clock_read() -> void:
	var handler: Variant = _handler_for("_build_clock_read")
	if handler != null:
		handler.call("_build_clock_read")
func _build_sound_picture() -> void:
	var handler: Variant = _handler_for("_build_sound_picture")
	if handler != null:
		handler.call("_build_sound_picture")
func _build_visual_numpad() -> void:
	var handler: Variant = _handler_for("_build_visual_numpad")
	if handler != null:
		handler.call("_build_visual_numpad")
func _build_visual_choice() -> void:
	var handler: Variant = _handler_for("_build_visual_choice")
	if handler != null:
		handler.call("_build_visual_choice")
func _make_visual_equation(show_question: bool) -> Dictionary:
	var handler: Variant = _handler_for("_make_visual_equation")
	if handler != null:
		var __result: Dictionary = handler.call("_make_visual_equation", show_question)
		return __result
	return {}
func _make_icon_group(texture: Texture2D, count: int, dimmed: bool) -> HBoxContainer:
	var handler: Variant = _handler_for("_make_icon_group")
	if handler != null:
		var __result: HBoxContainer = handler.call("_make_icon_group", texture, count, dimmed)
		return __result
	return null
func _build_order() -> void:
	var handler: Variant = _handler_for("_build_order")
	if handler != null:
		handler.call("_build_order")
func _on_order_tile_pressed(tile_index: int) -> void:
	var handler: Variant = _handler_for("_on_order_tile_pressed")
	if handler != null:
		handler.call("_on_order_tile_pressed", tile_index)
func _on_order_slot_activated(slot_index: int) -> void:
	var handler: Variant = _handler_for("_on_order_slot_activated")
	if handler != null:
		handler.call("_on_order_slot_activated", slot_index)
func _on_order_slot_dropped(value: String, slot_index: int) -> void:
	var handler: Variant = _handler_for("_on_order_slot_dropped")
	if handler != null:
		handler.call("_on_order_slot_dropped", value, slot_index)
func _on_order_preview(value: String) -> void:
	var handler: Variant = _handler_for("_on_order_preview")
	if handler != null:
		handler.call("_on_order_preview", value)
func _place_order_tile(tile_index: int, slot_index: int) -> void:
	var handler: Variant = _handler_for("_place_order_tile")
	if handler != null:
		handler.call("_place_order_tile", tile_index, slot_index)
func _find_unused_order_tile(value: String) -> int:
	var handler: Variant = _handler_for("_find_unused_order_tile")
	if handler != null:
		var __result: int = handler.call("_find_unused_order_tile", value)
		return __result
	return 0
func _first_empty_order_slot() -> int:
	var handler: Variant = _handler_for("_first_empty_order_slot")
	if handler != null:
		var __result: int = handler.call("_first_empty_order_slot")
		return __result
	return 0
func _update_order_answer() -> void:
	var handler: Variant = _handler_for("_update_order_answer")
	if handler != null:
		handler.call("_update_order_answer")
func _build_drag_count() -> void:
	var handler: Variant = _handler_for("_build_drag_count")
	if handler != null:
		handler.call("_build_drag_count")
func _build_place_parts() -> void:
	var handler: Variant = _handler_for("_build_place_parts")
	if handler != null:
		handler.call("_build_place_parts")
func _on_placement_piece_pressed(piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_pressed")
	if handler != null:
		handler.call("_on_placement_piece_pressed", piece_id)
func _on_placement_piece_preview(label_text: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_preview")
	if handler != null:
		handler.call("_on_placement_piece_preview", label_text)
func _on_placement_piece_drag_started(piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_drag_started")
	if handler != null:
		handler.call("_on_placement_piece_drag_started", piece_id)
func _on_placement_piece_drag_finished(_piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_drag_finished")
	if handler != null:
		handler.call("_on_placement_piece_drag_finished", _piece_id)
func _on_placement_selection_changed(piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_selection_changed")
	if handler != null:
		handler.call("_on_placement_selection_changed", piece_id)
func _on_placement_piece_used(piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_used")
	if handler != null:
		handler.call("_on_placement_piece_used", piece_id)
func _on_placement_piece_freed(piece_id: String) -> void:
	var handler: Variant = _handler_for("_on_placement_piece_freed")
	if handler != null:
		handler.call("_on_placement_piece_freed", piece_id)
func _on_placement_answer_changed(answer: String, complete: bool) -> void:
	var handler: Variant = _handler_for("_on_placement_answer_changed")
	if handler != null:
		handler.call("_on_placement_answer_changed", answer, complete)
func _new_box(width: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(width, 0)
	box.add_theme_constant_override("separation", 10)
	return box


func _make_tile_button(value_text: String, label_text: String, texture: Texture2D, minimum: Vector2 = Vector2(132, 58)) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = minimum
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.set_meta("tile_value", value_text)
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 18)
	FillTheme.style_button_text(button, 19, FillTheme.INK)
	if texture != null:
		button.text = ""
		var image := TextureRect.new()
		image.texture = texture
		FillTheme.apply_icon_filter(image, texture)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		image.offset_left = 8.0
		image.offset_top = 8.0
		image.offset_right = -8.0
		image.offset_bottom = -8.0
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(image)
		button.tooltip_text = label_text
	return button


func _highlight_tile(button: Button, selected: bool) -> void:
	if not is_instance_valid(button):
		return
	FillTheme.apply_button_skin(button, FillTheme.YELLOW if selected else FillTheme.WHITE, FillTheme.TEAL_DEEP if selected else FillTheme.INK, 18)
	FillTheme.style_button_text(button, 19, FillTheme.TEAL_DEEP if selected else FillTheme.INK)


func _build_match_pairs() -> void:
	var handler: Variant = _handler_for("_build_match_pairs")
	if handler != null:
		handler.call("_build_match_pairs")
func _add_match_card(grid: GridContainer, pair_index: int, side: String, data: Dictionary, card_size: Vector2 = Vector2(148, 122)) -> void:
	var handler: Variant = _handler_for("_add_match_card")
	if handler != null:
		handler.call("_add_match_card", grid, pair_index, side, data, card_size)
func _on_match_card_pressed(index: int) -> void:
	var handler: Variant = _handler_for("_on_match_card_pressed")
	if handler != null:
		handler.call("_on_match_card_pressed", index)
func _set_match_card_selected(card: Dictionary, selected: bool) -> void:
	var handler: Variant = _handler_for("_set_match_card_selected")
	if handler != null:
		handler.call("_set_match_card_selected", card, selected)
func _reveal_match_card(card: Dictionary) -> void:
	var handler: Variant = _handler_for("_reveal_match_card")
	if handler != null:
		handler.call("_reveal_match_card", card)
func _hide_match_card(card: Dictionary) -> void:
	var handler: Variant = _handler_for("_hide_match_card")
	if handler != null:
		handler.call("_hide_match_card", card)
func _build_sort_bins() -> void:
	var handler: Variant = _handler_for("_build_sort_bins")
	if handler != null:
		handler.call("_build_sort_bins")
func _on_sort_tile_pressed(index: int) -> void:
	var handler: Variant = _handler_for("_on_sort_tile_pressed")
	if handler != null:
		handler.call("_on_sort_tile_pressed", index)
func _on_sort_bin_pressed(bin_id: String) -> void:
	var handler: Variant = _handler_for("_on_sort_bin_pressed")
	if handler != null:
		handler.call("_on_sort_bin_pressed", bin_id)
func _on_sort_placed_pressed(index: int) -> void:
	var handler: Variant = _handler_for("_on_sort_placed_pressed")
	if handler != null:
		handler.call("_on_sort_placed_pressed", index)
func _update_sort_answer() -> void:
	var handler: Variant = _handler_for("_update_sort_answer")
	if handler != null:
		handler.call("_update_sort_answer")
func _build_size_tap() -> void:
	var handler: Variant = _handler_for("_build_size_tap")
	if handler != null:
		handler.call("_build_size_tap")
func _size_tap_hit_rect(item: Dictionary, shape: String) -> Rect2:
	var handler: Variant = _handler_for("_size_tap_hit_rect")
	if handler != null:
		var __result: Rect2 = handler.call("_size_tap_hit_rect", item, shape)
		return __result
	return Rect2()
func _on_size_tap_item(item_id: String) -> void:
	var handler: Variant = _handler_for("_on_size_tap_item")
	if handler != null:
		handler.call("_on_size_tap_item", item_id)
func _build_scene_tap() -> void:
	var handler: Variant = _handler_for("_build_scene_tap")
	if handler != null:
		handler.call("_build_scene_tap")
func _build_wimmel() -> void:
	var handler: Variant = _handler_for("_build_wimmel")
	if handler != null:
		handler.call("_build_wimmel")
func _on_wimmel_completed() -> void:
	var handler: Variant = _handler_for("_on_wimmel_completed")
	if handler != null:
		handler.call("_on_wimmel_completed")
func _on_wimmel_back_requested() -> void:
	var handler: Variant = _handler_for("_on_wimmel_back_requested")
	if handler != null:
		handler.call("_on_wimmel_back_requested")
func _on_scene_item_pressed(value: String) -> void:
	var handler: Variant = _handler_for("_on_scene_item_pressed")
	if handler != null:
		handler.call("_on_scene_item_pressed", value)
func _build_number_line() -> void:
	var handler: Variant = _handler_for("_build_number_line")
	if handler != null:
		handler.call("_build_number_line")
func _on_number_line_changed(_value: float, line: HSlider) -> void:
	var handler: Variant = _handler_for("_on_number_line_changed")
	if handler != null:
		handler.call("_on_number_line_changed", _value, line)
func _build_color_choice() -> void:
	var handler: Variant = _handler_for("_build_color_choice")
	if handler != null:
		handler.call("_build_color_choice")
func _color_choice_color(raw: Variant, label_text: String) -> Color:
	var handler: Variant = _handler_for("_color_choice_color")
	if handler != null:
		var __result: Color = handler.call("_color_choice_color", raw, label_text)
		return __result
	return Color.WHITE
func _on_color_choice_pressed(value: String) -> void:
	var handler: Variant = _handler_for("_on_color_choice_pressed")
	if handler != null:
		handler.call("_on_color_choice_pressed", value)
func _clear_box(box: Container) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _build_story() -> void:
	var handler: Variant = _handler_for("_build_story")
	if handler != null:
		handler.call("_build_story")
func _on_story_card_pressed(card_index: int) -> void:
	var handler: Variant = _handler_for("_on_story_card_pressed")
	if handler != null:
		handler.call("_on_story_card_pressed", card_index)
func _update_story_cards() -> void:
	var handler: Variant = _handler_for("_update_story_cards")
	if handler != null:
		handler.call("_update_story_cards")
func _story_show_questions() -> void:
	var handler: Variant = _handler_for("_story_show_questions")
	if handler != null:
		handler.call("_story_show_questions")
func _on_story_choice(question_index: int, value: String, label: String) -> void:
	var handler: Variant = _handler_for("_on_story_choice")
	if handler != null:
		handler.call("_on_story_choice", question_index, value, label)
func _refresh_story_choices() -> void:
	var handler: Variant = _handler_for("_refresh_story_choices")
	if handler != null:
		handler.call("_refresh_story_choices")
func _on_story_submit() -> void:
	var handler: Variant = _handler_for("_on_story_submit")
	if handler != null:
		handler.call("_on_story_submit")
func _build_spot_error() -> void:
	var handler: Variant = _handler_for("_build_spot_error")
	if handler != null:
		handler.call("_build_spot_error")
func _on_spot_token_pressed(index: int) -> void:
	var handler: Variant = _handler_for("_on_spot_token_pressed")
	if handler != null:
		handler.call("_on_spot_token_pressed", index)
func _on_spot_fix_pressed(value: String) -> void:
	var handler: Variant = _handler_for("_on_spot_fix_pressed")
	if handler != null:
		handler.call("_on_spot_fix_pressed", value)
func _update_spot_ready() -> void:
	var handler: Variant = _handler_for("_update_spot_ready")
	if handler != null:
		handler.call("_update_spot_ready")
func _build_balance() -> void:
	var handler: Variant = _handler_for("_build_balance")
	if handler != null:
		handler.call("_build_balance")
func _on_balance_weight_pressed(value: int) -> void:
	var handler: Variant = _handler_for("_on_balance_weight_pressed")
	if handler != null:
		handler.call("_on_balance_weight_pressed", value)
func _on_balance_chip_pressed(chip: Button) -> void:
	var handler: Variant = _handler_for("_on_balance_chip_pressed")
	if handler != null:
		handler.call("_on_balance_chip_pressed", chip)
func _update_balance_confirm() -> void:
	var handler: Variant = _handler_for("_update_balance_confirm")
	if handler != null:
		handler.call("_update_balance_confirm")
func _on_balance_submit() -> void:
	var handler: Variant = _handler_for("_on_balance_submit")
	if handler != null:
		handler.call("_on_balance_submit")
func _build_bar_model() -> void:
	var handler: Variant = _handler_for("_build_bar_model")
	if handler != null:
		handler.call("_build_bar_model")
func _on_bar_choice_pressed(value: String) -> void:
	var handler: Variant = _handler_for("_on_bar_choice_pressed")
	if handler != null:
		handler.call("_on_bar_choice_pressed", value)
func _build_clock_set() -> void:
	var handler: Variant = _handler_for("_build_clock_set")
	if handler != null:
		handler.call("_build_clock_set")
func _update_clock_face(_value: float) -> void:
	var handler: Variant = _handler_for("_update_clock_face")
	if handler != null:
		handler.call("_update_clock_face", _value)
func _build_money_pay() -> void:
	var handler: Variant = _handler_for("_build_money_pay")
	if handler != null:
		handler.call("_build_money_pay")
func _on_money_coin_pressed(value: int) -> void:
	var handler: Variant = _handler_for("_on_money_coin_pressed")
	if handler != null:
		handler.call("_on_money_coin_pressed", value)
func _on_money_chip_pressed(chip: Button) -> void:
	var handler: Variant = _handler_for("_on_money_chip_pressed")
	if handler != null:
		handler.call("_on_money_chip_pressed", chip)
func _reset_money_paid() -> void:
	var handler: Variant = _handler_for("_reset_money_paid")
	if handler != null:
		handler.call("_reset_money_paid")
func _update_money_confirm() -> void:
	var handler: Variant = _handler_for("_update_money_confirm")
	if handler != null:
		handler.call("_update_money_confirm")
func _update_money_label() -> void:
	var handler: Variant = _handler_for("_update_money_label")
	if handler != null:
		handler.call("_update_money_label")
func _format_cents(cents: int) -> String:
	var handler: Variant = _handler_for("_format_cents")
	if handler != null:
		var __result: String = handler.call("_format_cents", cents)
		return __result
	return ""
func _build_trace() -> void:
	var handler: Variant = _handler_for("_build_trace")
	if handler != null:
		handler.call("_build_trace")
func _on_trace_clear() -> void:
	var handler: Variant = _handler_for("_on_trace_clear")
	if handler != null:
		handler.call("_on_trace_clear")
func _on_trace_done() -> void:
	var handler: Variant = _handler_for("_on_trace_done")
	if handler != null:
		handler.call("_on_trace_done")
func _build_tap_rhythm() -> void:
	var handler: Variant = _handler_for("_build_tap_rhythm")
	if handler != null:
		handler.call("_build_tap_rhythm")
func _on_rhythm_tap(dots: HBoxContainer) -> void:
	var handler: Variant = _handler_for("_on_rhythm_tap")
	if handler != null:
		handler.call("_on_rhythm_tap", dots)
func _finish_rhythm() -> void:
	var handler: Variant = _handler_for("_finish_rhythm")
	if handler != null:
		handler.call("_finish_rhythm")
func _build_experiment() -> void:
	var handler: Variant = _handler_for("_build_experiment")
	if handler != null:
		handler.call("_build_experiment")
func _on_experiment_predict(value: String) -> void:
	var handler: Variant = _handler_for("_on_experiment_predict")
	if handler != null:
		handler.call("_on_experiment_predict", value)
func _on_experiment_explain(value: String) -> void:
	var handler: Variant = _handler_for("_on_experiment_explain")
	if handler != null:
		handler.call("_on_experiment_explain", value)
func _update_experiment_ready() -> void:
	var handler: Variant = _handler_for("_update_experiment_ready")
	if handler != null:
		handler.call("_update_experiment_ready")
func _on_experiment_submit() -> void:
	var handler: Variant = _handler_for("_on_experiment_submit")
	if handler != null:
		handler.call("_on_experiment_submit")
func _build_scenario() -> void:
	var handler: Variant = _handler_for("_build_scenario")
	if handler != null:
		handler.call("_build_scenario")
func _show_scenario_step() -> void:
	var handler: Variant = _handler_for("_show_scenario_step")
	if handler != null:
		handler.call("_show_scenario_step")
func _on_scenario_choice(value: String, label: String, button: Button) -> void:
	var handler: Variant = _handler_for("_on_scenario_choice")
	if handler != null:
		handler.call("_on_scenario_choice", value, label, button)
func _on_scenario_continue() -> void:
	var handler: Variant = _handler_for("_on_scenario_continue")
	if handler != null:
		handler.call("_on_scenario_continue")
func _build_source_check() -> void:
	var handler: Variant = _handler_for("_build_source_check")
	if handler != null:
		handler.call("_build_source_check")
func _on_source_toggle(value: String) -> void:
	var handler: Variant = _handler_for("_on_source_toggle")
	if handler != null:
		handler.call("_on_source_toggle", value)
func _make_wide_button(label_text: String, background: Color, text_color: Color) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(560, 58)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, background, text_color, 20)
	FillTheme.style_button_text(button, 22, text_color)
	return button


func _make_confirm_button() -> Button:
	var button := Button.new()
	button.text = "✓ Prüfen"
	button.custom_minimum_size = Vector2(460, 56)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.CHECK_GREEN, FillTheme.WHITE, 18)
	FillTheme.style_button_text(button, 22, FillTheme.WHITE)
	button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(FillTheme.PALE_TEAL, 18, 18, 12))
	button.add_theme_color_override("font_disabled_color", FillTheme.MUTED)
	button.disabled = true
	button.pressed.connect(_on_confirm_pressed)
	return button


func _on_choice_selected(value: String, label_text: String = "") -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	_selected_value = value
	var spoken := label_text.strip_edges()
	if spoken.is_empty():
		spoken = value
	TTSManager.speak(spoken, _choice_language())
	_refresh_choice_styles()
	if _confirm_button != null:
		_confirm_button.disabled = false


func _refresh_choice_styles() -> void:
	for button in _choice_buttons:
		var value_text := str(button.get_meta("value", button.text))
		var selected := value_text == _selected_value
		var color_value: Variant = null
		if button.has_meta("choice_color"):
			color_value = button.get_meta("choice_color")
		if color_value is Color:
			var base_color: Color = color_value
			var choice_text := _contrast_text_color(base_color)
			FillTheme.apply_button_skin(button, base_color, choice_text, 20)
			FillTheme.style_button_text(button, 20, choice_text)
			for state in ["normal", "hover", "pressed"]:
				var style := button.get_theme_stylebox(state) as StyleBoxFlat
				if style != null:
					style.border_color = FillTheme.TEAL_DEEP if selected else FillTheme.BORDER_MUTED
					var width := 4 if selected else 2
					style.border_width_left = width
					style.border_width_right = width
					style.border_width_top = width
					style.border_width_bottom = width
			continue
		var background := FillTheme.YELLOW if selected else FillTheme.WHITE
		var text_color := FillTheme.TEAL_DEEP if selected else FillTheme.INK
		FillTheme.apply_button_skin(button, background, text_color, 20)
		FillTheme.style_button_text(button, 22, text_color)
		for state in ["normal", "hover", "pressed"]:
			var style := button.get_theme_stylebox(state) as StyleBoxFlat
			if style != null:
				style.border_color = FillTheme.TEAL_DEEP if selected else FillTheme.BORDER_MUTED
				var width := 3 if selected else 2
				style.border_width_left = width
				style.border_width_right = width
				style.border_width_top = width
				style.border_width_bottom = width


func _on_drag_preview(value: String) -> void:
	if not _input_locked:
		TTSManager.speak(value, _choice_language())


func _on_drag_tile_pressed(value: String) -> void:
	if _input_locked:
		return
	_selected_value = value
	if _drop_zone != null:
		_drop_zone.set_value(value)
	if _confirm_button != null:
		_confirm_button.disabled = false


func _on_dropped(value: String) -> void:
	if _input_locked:
		return
	_selected_value = value
	if _confirm_button != null:
		_confirm_button.disabled = value.strip_edges().is_empty()


func _on_count_tile_pressed() -> void:
	if _input_locked or _drop_zone == null:
		return
	_drop_zone.add_item()


func _on_clear_count_pressed() -> void:
	if _input_locked or _drop_zone == null:
		return
	SFXManager.play_click()
	_drop_zone.clear_count()
	_selected_value = ""
	if _confirm_button != null:
		_confirm_button.disabled = true


func _on_confirm_pressed() -> void:
	if _selected_value.strip_edges().is_empty():
		return
	_submit_answer(_selected_value)


func _on_text_changed(text: String) -> void:
	if _visual_answer_label != null:
		_visual_answer_label.text = "?" if text.is_empty() else text
		_visual_answer_label.add_theme_color_override("font_color", FillTheme.MUTED if text.is_empty() else FillTheme.TEAL_DEEP)
	if _puzzle_blank_label != null and is_instance_valid(_puzzle_blank_label):
		_puzzle_blank_label.text = "?" if text.is_empty() else text
		_puzzle_blank_label.add_theme_color_override("font_color", FillTheme.MUTED if text.is_empty() else FillTheme.TEAL_DEEP)
	if text.is_empty():
		answer_label.text = "?"
		answer_label.add_theme_color_override("font_color", FillTheme.MUTED)
	else:
		answer_label.text = text
		answer_label.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)


func _on_input_submitted(text: String) -> void:
	_submit_answer(text)


func _submit_answer(answer: String) -> void:
	if _input_locked:
		return
	_hide_scratchpad()
	var cleaned := answer.strip_edges()
	if cleaned.is_empty():
		SFXManager.play_error()
		return
	_input_locked = true
	_set_input_enabled(false)
	TTSManager.stop()
	SFXManager.play_pop()
	answer_submitted.emit(cleaned)


func _set_input_enabled(enabled: bool) -> void:
	if _text_input != null and _text_input.has_method("set_enabled_state"):
		_text_input.call("set_enabled_state", enabled)
	if _drop_zone != null and _drop_zone.has_method("set_enabled_state"):
		_drop_zone.set_enabled_state(enabled)
	for index in _order_slots.size():
		var slot := _order_slots[index]
		if is_instance_valid(slot):
			slot.set_enabled_state(enabled)
			if enabled:
				slot.set_drop_enabled(_order_slot_values[index].is_empty())
	if _placement_board != null and is_instance_valid(_placement_board):
		_placement_board.set_enabled_state(enabled)
	for button in _action_buttons:
		if is_instance_valid(button):
			if button is PlacementPiece:
				(button as PlacementPiece).set_enabled_state(enabled)
			else:
				button.disabled = not enabled
	for slider in _extra_sliders:
		if is_instance_valid(slider):
			slider.editable = enabled
			slider.mouse_filter = Control.MOUSE_FILTER_STOP if enabled else Control.MOUSE_FILTER_IGNORE


func _build_header_toggle() -> void:
	var top_bar := get_node_or_null("TopBar") as MarginContainer
	var top_box := get_node_or_null("TopBar/HBox") as HBoxContainer
	var main := get_node_or_null("Main") as MarginContainer
	if top_bar == null or top_box == null or main == null:
		return

	_header_toggle = Button.new()
	_header_toggle.name = "HeaderToggle"
	_header_toggle.text = "▲"
	_header_toggle.tooltip_text = "Kopfzeile ausblenden"
	_header_toggle.accessibility_name = "Kopfzeile ausblenden"
	_header_toggle.custom_minimum_size = Vector2(44, 44)
	_header_toggle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_header_toggle.focus_mode = Control.FOCUS_ALL
	_header_toggle.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_header_toggle, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(_header_toggle, 20, FillTheme.TEAL_DEEP)
	_header_toggle.pressed.connect(_on_header_toggle)
	top_box.add_child(_header_toggle)

	_header_restore = Button.new()
	_header_restore.name = "HeaderRestore"
	_header_restore.text = "▼"
	_header_restore.tooltip_text = "Kopfzeile einblenden"
	_header_restore.accessibility_name = "Kopfzeile einblenden"
	_header_restore.focus_mode = Control.FOCUS_ALL
	_header_restore.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_header_restore.anchor_left = 1.0
	_header_restore.anchor_right = 1.0
	_header_restore.offset_left = -56.0
	_header_restore.offset_top = 8.0
	_header_restore.offset_right = -12.0
	_header_restore.offset_bottom = 52.0
	_header_restore.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_header_restore.z_index = 30
	_header_restore.visible = false
	FillTheme.apply_button_skin(_header_restore, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(_header_restore, 20, FillTheme.TEAL_DEEP)
	_header_restore.pressed.connect(_on_header_toggle)
	add_child(_header_restore)


func _on_header_toggle() -> void:
	var top_bar := get_node_or_null("TopBar") as MarginContainer
	var main := get_node_or_null("Main") as MarginContainer
	if top_bar == null or main == null:
		return
	_header_hidden = not _header_hidden
	top_bar.visible = not _header_hidden
	main.offset_top = LayoutManager.safe_insets(size).y if _header_hidden else HEADER_HEIGHT
	_header_restore.visible = _header_hidden
	if _header_hidden:
		_header_restore.grab_focus()
	elif is_instance_valid(_header_toggle):
		_header_toggle.grab_focus()


func _build_hint_button() -> void:
	if actions_column == null:
		return
	_hint_button = Button.new()
	_hint_button.name = "HintButton"
	_hint_button.text = "Tipp"
	_hint_button.icon = load("res://assets/ui/icon_bulb.png") as Texture2D
	FillTheme.apply_icon_filter(_hint_button, _hint_button.icon)
	_hint_button.tooltip_text = "Tipp anhören"
	_hint_button.custom_minimum_size = Vector2(0, 48)
	_hint_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_button.focus_mode = Control.FOCUS_ALL
	_hint_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_hint_button, FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_hint_button, 17, FillTheme.TEAL_DEEP)
	_hint_button.pressed.connect(_on_hint_pressed)
	_hint_button.visible = true
	actions_column.add_child(_hint_button)


func _task_has_scratchpad() -> bool:
	return TaskCopy.task_has_scratchpad(_task)


func _build_scratchpad_button() -> void:
	if actions_column == null:
		return
	_scratchpad_button = Button.new()
	_scratchpad_button.name = "ScratchpadButton"
	_scratchpad_button.text = "Notizblatt"
	_scratchpad_button.tooltip_text = "Notizblatt mit Kästchenpapier öffnen"
	_scratchpad_button.accessibility_name = "Notizblatt"
	_scratchpad_button.custom_minimum_size = Vector2(0, 48)
	_scratchpad_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scratchpad_button.focus_mode = Control.FOCUS_ALL
	_scratchpad_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_scratchpad_button, Color("#FFF1C9"), FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_scratchpad_button, 17, FillTheme.TEAL_DEEP)
	_scratchpad_button.pressed.connect(_on_scratchpad_pressed)
	_scratchpad_button.visible = false
	actions_column.add_child(_scratchpad_button)


func _on_scratchpad_pressed() -> void:
	if _input_locked or not _task_has_scratchpad():
		return
	SFXManager.play_click()
	TTSManager.stop()
	if _scratchpad_overlay == null or not is_instance_valid(_scratchpad_overlay):
		var overlay := ScratchpadOverlay.new()
		overlay.name = "ScratchpadOverlay"
		add_child(overlay)
		overlay.setup(str(_task.get("prompt", "")))
		overlay.closed.connect(_on_scratchpad_closed)
		_scratchpad_overlay = overlay
	else:
		_scratchpad_overlay.visible = true
	_scratchpad_overlay.move_to_front()


func _on_scratchpad_closed() -> void:
	_hide_scratchpad()
	if is_instance_valid(_scratchpad_button) and _scratchpad_button.visible:
		_scratchpad_button.grab_focus()


func _hide_scratchpad() -> void:
	if is_instance_valid(_scratchpad_overlay):
		_scratchpad_overlay.visible = false


func _reset_scratchpad() -> void:
	if is_instance_valid(_scratchpad_overlay):
		if _scratchpad_overlay.get_parent() != null:
			_scratchpad_overlay.get_parent().remove_child(_scratchpad_overlay)
		_scratchpad_overlay.queue_free()
	_scratchpad_overlay = null


func _style_action_button(button: Button) -> void:
	button.custom_minimum_size = Vector2(0, 52)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	FillTheme.apply_button_skin(button, FillTheme.SOFT_TEAL, FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(button, 17, FillTheme.TEAL_DEEP)


func _encouragement(task_type: String) -> String:
	return TaskCopy.encouragement(task_type)


func _sync_input_host_height() -> void:
	if input_host == null or input_scroll == null:
		return
	var card := get_node_or_null("Main/HBox/TaskColumn/TaskCard") as PanelContainer
	var main := get_node_or_null("Main") as MarginContainer
	if card == null or main == null:
		return
	var style := card.get_theme_stylebox("panel")
	var padding := 0.0
	if style != null:
		padding = style.content_margin_top + style.content_margin_bottom
	# Wichtig: Die verfügbare Höhe darf nicht aus column.size.y kommen. Diese
	# Größe hängt selbst von der Mindesthöhe der Karte ab; ein daraus
	# abgeleiteter Wert lässt die Karte bei jedem Layout-Durchlauf weiter
	# wachsen (Endlosschleife, Inhalt schiebt sich über die ganze Oberfläche).
	var available := size.y - main.offset_top + main.offset_bottom
	available -= main.get_theme_constant("margin_top") + main.get_theme_constant("margin_bottom")
	var max_input := maxf(80.0, available - padding - input_scroll.position.y)
	var keyboard_holder := input_host.get_node_or_null("KeyboardHolder") as Control
	if keyboard_holder != null and _text_input != null:
		var keyboard_min := (_text_input as Control).custom_minimum_size.y
		keyboard_holder.custom_minimum_size.y = maxf(keyboard_min, max_input - 8.0)
	var content := input_host.get_combined_minimum_size().y
	var target := minf(content + 8.0, max_input)
	target = maxf(target, 1.0)
	if absf(input_scroll.custom_minimum_size.y - target) > 1.0:
		input_scroll.custom_minimum_size = Vector2(0, target)


func _on_shell_resized() -> void:
	if mascot_column == null or fill_button == null:
		return
	var compact := size.x < 1120.0 or size.y < 620.0
	_apply_task_card_padding(TASK_CARD_PADDING_COMPACT if compact else TASK_CARD_PADDING)
	mascot_column.custom_minimum_size = Vector2(196 if compact else 228, 0)
	fill_button.custom_minimum_size = Vector2(118 if compact else 168, 118 if compact else 168)
	FillTheme.style_label(speech_label, 15 if compact else 17, FillTheme.TEAL_DEEP, true)
	_update_speech_bubble_height()
	speaker_button.custom_minimum_size = Vector2(0, 46 if compact else 52)
	if _hint_button != null:
		_hint_button.custom_minimum_size = Vector2(0, 44 if compact else 48)
	if _scratchpad_button != null:
		_scratchpad_button.custom_minimum_size = Vector2(0, 44 if compact else 48)
	if is_instance_valid(_knowledge_button):
		_knowledge_button.custom_minimum_size = Vector2(0, 44 if compact else 48)
	if answer_display != null:
		var task_type := str(_task.get("type", "")).to_lower()
		var is_write_task := task_type == "dictation" or task_type == "keyboard"
		var write_height := 44 if size.y < 640.0 else 52
		answer_display.custom_minimum_size = Vector2(0, write_height if is_write_task else (54 if compact else 62))
	if passage_card != null:
		var is_sort_bins := str(_task.get("type", "")).to_lower() == "sort_bins"
		passage_card.custom_minimum_size = Vector2(0, 72 if is_sort_bins else (80 if compact else 104))
		if passage_label != null:
			passage_label.add_theme_font_size_override("font_size", 18 if is_sort_bins else 21)
	if is_instance_valid(_header_restore):
		var safe_top := LayoutManager.safe_insets(size).y
		_header_restore.offset_top = safe_top + 8.0
		_header_restore.offset_bottom = safe_top + 52.0
	if is_instance_valid(_numpad):
		_numpad.apply_fit(190.0 if compact else 230.0)
	call_deferred("_sync_input_host_height")


func _apply_task_card_padding(padding: Vector4) -> void:
	var card := get_node_or_null("Main/HBox/TaskColumn/TaskCard") as PanelContainer
	if card == null:
		return
	var style := card.get_theme_stylebox("panel")
	if style == null or Vector4(style.content_margin_left, style.content_margin_top, style.content_margin_right, style.content_margin_bottom) == padding:
		return
	style.content_margin_left = padding.x
	style.content_margin_top = padding.y
	style.content_margin_right = padding.z
	style.content_margin_bottom = padding.w
	card.queue_sort()
	var back := card.get_node_or_null("PaperBack") as CanvasItem
	if back != null:
		back.queue_redraw()


func _make_numpad_block(pad: NumpadUI) -> HBoxContainer:
	# Ziffernfeld links, Prüfen-Knopf rechts daneben: So liegt die Bestätigung
	# nicht direkt unter der untersten Ziffernreihe und wird beim Tippen einer
	# Zahl nicht versehentlich ausgelöst.
	var compact := size.x < 1120.0 or size.y < 620.0
	pad.apply_fit(190.0 if compact else 230.0)
	var holder := HBoxContainer.new()
	holder.name = "NumpadHolder"
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_theme_constant_override("separation", 18)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pad.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.add_child(pad)
	var check := _make_check_button(pad.submit)
	check.name = "NumpadCheckButton"
	check.custom_minimum_size = Vector2(176, 56)
	check.size_flags_horizontal = Control.SIZE_SHRINK_END
	check.size_flags_vertical = Control.SIZE_FILL
	holder.add_child(check)
	return holder


func _make_check_button(action: Callable) -> Button:
	var button := Button.new()
	button.text = "✓ Prüfen"
	button.custom_minimum_size = Vector2(0, 56)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, FillTheme.CHECK_GREEN, FillTheme.WHITE, 18)
	FillTheme.style_button_text(button, 23, FillTheme.WHITE)
	button.pressed.connect(action)
	_action_buttons.append(button)
	return button


func _on_hint_pressed() -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	var hint_text := _hint_text()
	speech_label.text = "Tipp: " + hint_text
	speech_label.tooltip_text = hint_text
	if _speech_bubble_panel != null:
		_speech_bubble_panel.tooltip_text = hint_text
	_update_speech_bubble_height()
	TTSManager.speak(hint_text, "de")
	_pulse_speech_bubble()


func _update_speech_bubble_height() -> void:
	if speech_scroll == null or speech_label == null:
		return
	var compact := size.x < 1120.0 or size.y < 620.0
	var line_height := 20.0 if compact else 22.0
	var chars_per_line := 24.0 if compact else 22.0
	var text := speech_label.text
	var lines := maxi(1, int(ceil(float(text.length()) / chars_per_line)))
	var max_height := 116.0 if compact else 144.0
	var height := minf(float(lines) * line_height + 8.0, max_height)
	speech_scroll.custom_minimum_size = Vector2(0, maxf(1.0, height))
	_position_speech_tail.call_deferred()


func _position_speech_tail() -> void:
	if _speech_bubble_panel == null or _speech_bubble_tail == null:
		return
	var bubble_size := _speech_bubble_panel.size
	_speech_bubble_tail.position = Vector2(bubble_size.x * 0.5, bubble_size.y - 1.0)


func _pulse_speech_bubble() -> void:
	if _speech_bubble_panel == null:
		return
	_speech_bubble_panel.pivot_offset = _speech_bubble_panel.size * 0.5
	var tween := create_tween()
	tween.tween_property(_speech_bubble_panel, "scale", Vector2(1.04, 1.04), 0.1)
	tween.tween_property(_speech_bubble_panel, "scale", Vector2.ONE, 0.16)


func _hint_matches(prompt: String, word: String) -> bool:
	return TaskHintBuilder.hint_matches(prompt, word)


func _specific_grammar_hint() -> String:
	return TaskHintBuilder.specific_grammar_hint(str(_subject.get("id", "")), _task)


func _hint_text() -> String:
	return TaskHintBuilder.hint_text(str(_subject.get("id", "")), _task)


func _hint_reveals_answer(hint: String) -> bool:
	return TaskHintBuilder.hint_reveals_answer(hint, _task)


func _generated_hint() -> String:
	return TaskHintBuilder.generated_hint(str(_subject.get("id", "")), _task)


func _math_hint(prompt: String) -> String:
	return TaskHintBuilder.math_hint(prompt, TaskHintBuilder.task_shows_count_marks(_task))


func _task_shows_count_marks() -> bool:
	return TaskHintBuilder.task_shows_count_marks(_task)


func _grade_label(grade: int) -> String:
	return TaskCopy.grade_label(grade)


func _schedule_autoplay() -> void:
	_task_serial += 1
	if str(_task.get("type", "")).to_lower() == "wimmel":
		return
	if not SaveManager.is_tts_autoplay() or not SaveManager.is_tts_enabled():
		return
	var serial := _task_serial
	await get_tree().create_timer(0.8).timeout
	if serial != _task_serial or _input_locked:
		return
	if not SaveManager.is_tts_autoplay() or not SaveManager.is_tts_enabled():
		return
	if not _speech_text().is_empty():
		TTSManager.speak_sequence(_speech_parts())


func _on_speak_loading() -> void:
	speaker_button.text = "Lädt …"


func _on_speak_started(_text: String) -> void:
	speaker_button.text = "Stopp"


func _on_speak_finished() -> void:
	speaker_button.text = "Vorlesen"


func _on_speak_requested() -> void:
	SFXManager.play_click()
	if TTSManager.is_speaking():
		TTSManager.stop()
		speaker_button.text = "Vorlesen"
		return
	if not _speech_text().is_empty():
		TTSManager.speak_sequence(_speech_parts())


func _choice_language() -> String:
	return TaskSpeech.choice_language(_task)


func _spoken_language() -> String:
	return TaskSpeech.spoken_language(_task)


func _speech_language() -> String:
	return TaskSpeech.speech_language(_task)


func _prompt_is_listening() -> bool:
	return TaskSpeech.prompt_is_listening(_task)


func _spoken_button_label(spoken: String) -> String:
	return TaskSpeech.spoken_button_label(_task, spoken)


func _spoken_target() -> String:
	return TaskSpeech.spoken_target(_task)


func _speech_text() -> String:
	return TaskSpeech.speech_text(_task, _scenario_index, _scenario_steps)


func _speech_parts() -> Array:
	return TaskSpeech.speech_parts(_task, _scenario_index, _scenario_steps)


func _play_task_audio() -> void:
	SFXManager.play_click()
	var animal_id := str(_task.get("animal", "")).strip_edges()
	if not animal_id.is_empty() and AnimalSounds.play(animal_id):
		TTSManager.stop()
		return
	var audio_ref := str(_task.get("audio_path", _task.get("audio", "")))
	if not audio_ref.is_empty() and ResourceLoader.exists(audio_ref):
		var stream := load(audio_ref)
		if stream is AudioStream:
			_audio_player.stream = stream
			_audio_player.volume_db = _media_volume_db()
			_audio_player.play()
			return
	var spoken := str(_task.get("spoken", "")).strip_edges()
	if not spoken.is_empty():
		TTSManager.speak(spoken, _spoken_language())
	else:
		TTSManager.speak_sequence(_speech_parts())


func _media_volume_db() -> float:
	var volume := SaveManager.get_media_volume()
	if volume <= 0.001:
		return -80.0
	return linear_to_db(volume)


func _get_choices() -> Array:
	var choices: Variant = _task.get("choices", [])
	if choices is Array:
		return choices as Array
	return []


func _clear_input_host() -> void:
	_numpad = null
	_numpad_visual = null
	for child in input_host.get_children():
		input_host.remove_child(child)
		child.queue_free()


func _add_centered(control: Control) -> void:
	var center_wrap := CenterContainer.new()
	center_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	center_wrap.add_child(control)
	input_host.add_child(center_wrap)


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	var show_coins := SaveManager.is_minigames_enabled()
	coin_pill.visible = show_coins
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	if not show_coins:
		coin_pill.scale = Vector2.ONE
		return
	coin_pill.pivot_offset = coin_pill.size * 0.5
	_coin_tween = create_tween()
	_coin_tween.tween_property(coin_pill, "scale", Vector2(1.08, 1.08), 0.1)
	_coin_tween.tween_property(coin_pill, "scale", Vector2.ONE, 0.18)


func _handler_for(method_name: String) -> Variant:
	return LessonTaskRegistry.handler_for_method(method_name, _handler_cache, self)


func _on_back_pressed() -> void:
	if _input_locked and not result_overlay.visible:
		return
	SFXManager.play_click()
	back_requested.emit()


func has_active_wimmel() -> bool:
	return is_instance_valid(_wimmel_game)


## Android-System-Zurück (Geste/Taste): schließt zuerst offene Dialoge bzw.
## den Sticker-Freischalt-Screen und verhält sich sonst wie der Zurück-Button.
func handle_back_request() -> void:
	if is_instance_valid(_exit_overlay):
		_close_exit_overlay()
		return
	if is_instance_valid(_sticker_unlock_view):
		_clear_sticker_unlock()
		return
	_on_back_pressed()


func _on_restart_pressed() -> void:
	SFXManager.play_click()
	restart_requested.emit()


func _on_menu_pressed() -> void:
	SFXManager.play_click()
	menu_requested.emit()


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	SFXManager.play_pop()
	_show_tts_hint()
	_pulse_prompt()


func _show_tts_hint() -> void:
	tts_hint.visible = true
	tts_hint.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(tts_hint, "modulate:a", 1.0, 0.12)
	tween.tween_interval(2.2)
	tween.tween_property(tts_hint, "modulate:a", 0.0, 0.25)
	tween.tween_callback(func() -> void:
		tts_hint.visible = false
		tts_hint.modulate.a = 1.0
	)


func _pulse_prompt() -> void:
	prompt_label.pivot_offset = prompt_label.size * 0.5
	var tween := create_tween()
	tween.tween_property(prompt_label, "scale", Vector2(1.03, 1.03), 0.12)
	tween.parallel().tween_property(prompt_label, "modulate", Color("#F2A900"), 0.12)
	tween.tween_property(prompt_label, "scale", Vector2.ONE, 0.18)
	tween.parallel().tween_property(prompt_label, "modulate", Color.WHITE, 0.18)
