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
const STICKER_UNLOCK_SCENE := preload("res://src/core_ui/StickerUnlockView.tscn")
const WIMMEL_GAME_SCENE := preload("res://src/minigames/wimmel/WimmelGame.tscn")
const HOME_SCENE := "res://main.tscn"

const GRAMMAR_HINTS := [
	{
		"words": ["adjektiv", "adjektive", "wiewort", "wiewörter"],
		"hint": "Adjektive sind Wiewörter. Sie beschreiben, wie jemand oder etwas ist. Frage: Wie ist das Haus? – Das Haus ist groß."
	},
	{
		"words": ["nomen", "nomens", "namenwort", "substantiv"],
		"hint": "Nomen sind Namenwörter für Menschen, Tiere, Dinge und Gedanken. Man schreibt sie groß. Prüfe, ob „der“, „die“ oder „das“ davor passt."
	},
	{
		"words": ["verb", "verben", "tunwort", "zeitwort"],
		"hint": "Verben sind Tunwörter. Sie sagen, was jemand tut. Prüfe, ob du „ich ...“, „du ...“ oder „er ...“ davor setzen kannst."
	},
	{
		"words": ["artikel", "artikels", "begleiter"],
		"hint": "Artikel begleiten Nomen: der, die, das, ein, eine. Sie zeigen das Geschlecht des Nomens."
	},
	{
		"words": ["pronomen", "fürwort"],
		"hint": "Pronomen ersetzen ein Nomen: ich, du, er, sie, es, wir, ihr, sie. Statt „Mia liest“ kann man „Sie liest“ sagen."
	},
	{
		"words": ["präposition", "präpositionen", "verhältniswort"],
		"hint": "Präpositionen sind Verhältniswörter: in, auf, unter, neben, vor, hinter, über. Sie sagen, wo oder wann etwas ist."
	},
	{
		"words": ["konjunktion", "konjunktionen", "bindewort"],
		"hint": "Konjunktionen verbinden Wörter oder Sätze: und, oder, aber, weil, dass. Sie kleben Sätze zusammen."
	},
	{
		"words": ["adverb", "adverbien", "umstandswort"],
		"hint": "Adverbien beschreiben Umstände: heute, hier, gern. Sie sagen, wie, wann oder wo etwas passiert."
	},
	{
		"words": ["subjekt", "subjekts", "satzgegenstand"],
		"hint": "Das Subjekt ist der Handelnde im Satz. Frage: Wer oder was tut etwas?"
	},
	{
		"words": ["prädikat", "prädikats", "satzaussage"],
		"hint": "Das Prädikat ist das Verb im Satz. Frage: Was tut das Subjekt?"
	},
	{
		"words": ["objekt", "objekts", "satzergänzung"],
		"hint": "Das Objekt ergänzt den Satz. Frage: Wen oder was?"
	},
	{
		"words": ["fall", "fälle", "fällen", "nominativ", "genitiv", "dativ", "akkusativ"],
		"hint": "Die vier Fälle: Nominativ (wer?), Genitiv (wessen?), Dativ (wem?), Akkusativ (wen?)."
	},
	{
		"words": ["zeitform", "zeitformen", "gegenwart", "vergangenheit", "präteritum", "perfekt", "futur", "präsens"],
		"hint": "Zeitformen: Präsens (jetzt), Präteritum (gestern), Perfekt (habe gemacht), Futur (werde machen)."
	},
	{
		"words": ["einzahl", "mehrzahl", "singular", "plural"],
		"hint": "Einzahl = ein Ding, Mehrzahl = mehrere. Prüfe, wie viele gemeint sind."
	},
	{
		"words": ["silbe", "silben", "silbentrennung"],
		"hint": "Silben sind Sprechstücke. Klatsche das Wort langsam und zähle die Klatscher."
	},
	{
		"words": ["vokal", "vokale", "konsonant", "konsonanten"],
		"hint": "Vokale sind a, e, i, o, u (und ä, ö, ü). Konsonanten sind alle anderen Buchstaben."
	},
	{
		"words": ["anlaut", "anlaute"],
		"hint": "Der Anlaut ist der erste Laut eines Wortes. Höre genau auf den ersten Laut."
	},
	{
		"words": ["reim", "reime", "reimen", "reimt"],
		"hint": "Wörter reimen sich, wenn sie am Ende gleich klingen. Höre auf die letzten Laute."
	},
	{
		"words": ["wörtliche rede", "wörtlichen rede"],
		"hint": "Wörtliche Rede steht in Anführungszeichen. Der Begleitsatz zeigt, wer spricht."
	},
	{
		"words": ["satzzeichen", "satzzeichens"],
		"hint": "Satzzeichen zeigen, wie ein Satz endet: Punkt (.), Fragezeichen (?), Ausrufezeichen (!)."
	},
	{
		"words": ["großschreibung", "kleinschreibung", "groß- und kleinschreibung", "groß-/kleinschreibung"],
		"hint": "Nomen schreibt man groß. Am Satzanfang wird das erste Wort großgeschrieben."
	},
	{
		"words": ["das oder dass", "das/dass"],
		"hint": "„das“ ist Artikel oder Pronomen (das Haus, das ich sehe). „dass“ ist eine Konjunktion (Ich hoffe, dass ...)."
	},
	{
		"words": ["s, ss oder ß", "ss oder ß"],
		"hint": "Nach kurzem Vokal schreibt man oft ss (Fluss), nach langem Vokal ß (Fuß)."
	},
	{
		"words": ["komma", "kommas"],
		"hint": "Ein Komma trennt Aufzählungen und steht vor Bindewörtern wie „aber“ oder „weil“."
	},
	{
		"words": ["steigern", "steigere", "steigerung", "gesteigert"],
		"hint": "Adjektive kann man steigern: Grundform, Vergleichsform, Superlativ."
	},
	{
		"words": ["zusammengesetzte nomen", "zusammengesetzten nomen", "zusammengesetztes nomen"],
		"hint": "Zusammengesetzte Nomen bestehen aus zwei Wörtern. Das zweite Wort bestimmt das Geschlecht."
	},
	{
		"words": ["wortfamilie", "wortfamilien", "wortstamm", "wortstämme"],
		"hint": "Wörter einer Wortfamilie haben denselben Wortstamm. Sie gehören inhaltlich zusammen."
	},
	{
		"words": ["wortart", "wortarten"],
		"hint": "Die wichtigsten Wortarten: Nomen (Namenwörter), Verben (Tunwörter), Adjektive (Wiewörter) und Artikel (Begleiter)."
	},
	{
		"words": ["satzglied", "satzglieder"],
		"hint": "Satzglieder sind Teile eines Satzes: Subjekt, Prädikat und Objekt. Frage: Wer? Was tut? Wen oder was?"
	},
	{
		"words": ["satzbau", "satzbausteine"],
		"hint": "Ein Satz besteht aus Subjekt, Prädikat und oft einem Objekt. Frage: Wer tut was?"
	},
]

var _subject: Dictionary = {}
var _task: Dictionary = {}
var _current_index := -1
var _total := 10
var _task_serial := 0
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
@onready var mascot_column: VBoxContainer = $Main/HBox/MascotColumn
@onready var actions_column: VBoxContainer = $Main/HBox/MascotColumn/Actions
@onready var goal_label: Label = $GoalBar/HBox/GoalLabel
@onready var goal_dots: HBoxContainer = $GoalBar/HBox/GoalDots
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
	FillTheme.style_title(goal_label, 17, FillTheme.TEAL_DEEP)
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
	_build_goal_dots()
	_refresh_goal()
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
	progress_tracker.setup(10)
	fill_button.texture_normal = FILL_WAVE_HD
	_refresh_goal()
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
	match task_type:
		"numpad":
			_build_numpad()
		"visual_numpad":
			_build_visual_numpad()
		"visual_choice":
			_build_visual_choice()
		"order":
			_build_order()
		"dictation", "keyboard":
			_build_keyboard()
		"drag":
			_build_drag(_get_choices())
		"drag_count":
			_build_drag_count()
		"place_parts":
			_build_place_parts()
		"puzzle":
			_build_puzzle()
		"audio":
			_build_choice(_get_choices(), true)
		"match_pairs", "memory":
			_build_match_pairs()
		"sort_bins":
			_build_sort_bins()
		"size_tap":
			_build_size_tap()
		"scene_tap":
			_build_scene_tap()
		"wimmel":
			_build_wimmel()
		"story":
			_build_story()
		"spot_error":
			_build_spot_error()
		"teach_fill":
			_build_choice(_get_choices(), false)
		"number_line":
			_build_number_line()
		"color_choice":
			_build_color_choice()
		"balance":
			_build_balance()
		"bar_model":
			_build_bar_model()
		"clock_set":
			_build_clock_set()
		"money_pay":
			_build_money_pay()
		"trace":
			_build_trace()
		"tap_rhythm":
			_build_tap_rhythm()
		"experiment":
			_build_experiment()
		"scenario":
			_build_scenario()
		"source_check":
			_build_source_check()
		"learn_quiz":
			_build_learn_quiz()
		_:
			_build_choice(_get_choices(), false)
	progress_tracker.set_current(index)
	_refresh_goal()
	call_deferred("_sync_input_host_height")
	get_tree().create_timer(0.12).timeout.connect(_sync_input_host_height)
	_schedule_autoplay()


func show_feedback(correct: bool) -> void:
	_hide_scratchpad()
	_input_locked = true
	back_button.disabled = true
	_set_input_enabled(false)
	feedback_badge.texture = CHECK_ICON if correct else CROSS_ICON
	feedback_badge.visible = true
	fill_button.texture_normal = FILL_CHEER_HD if correct else FILL_SAD_HD
	progress_tracker.mark(_current_index, correct)
	speech_label.text = "Super gemacht!" if correct else "Fast! Du schaffst das!"
	_update_speech_bubble_height()
	speech_label.tooltip_text = ""
	if _speech_bubble_panel != null:
		_speech_bubble_panel.tooltip_text = ""
	_refresh_goal()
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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 22, 16))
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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 22, 16))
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
	if str(_task.get("type", "")).to_lower() == "sort_bins":
		var labels: Dictionary = {}
		for raw_bin in _task.get("bins", []):
			if raw_bin is Dictionary:
				var bin_data := raw_bin as Dictionary
				labels[str(bin_data.get("id", ""))] = str(bin_data.get("label", bin_data.get("id", "")))
		var parts: Array[String] = []
		for raw_part in str(_task.get("answer", "")).split("|", false):
			var split := str(raw_part).split(":", true, 1)
			if split.size() != 2:
				continue
			var bin_label := str(labels.get(split[0], split[0]))
			parts.append("%s: %s" % [bin_label, split[1].replace(",", ", ")])
		if not parts.is_empty():
			return " · ".join(parts)
	return str(_task.get("answer", "")).replace("|", " · ")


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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 20, 14))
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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 22, 16))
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
		if reward_coins > 0:
			reward_text += " · +%d Münzen" % reward_coins
		result_message.text = reward_text
	else:
		result_message.text = "Du hast eine Münze verdient!" if success else "Nicht aufgeben – beim nächsten Mal klappt es!"
	restart_button.visible = true
	restart_button.text = "Neue Aufgaben" if success else "Nochmal versuchen"
	var accent := FillTheme.SUCCESS if success else FillTheme.YELLOW
	var text_color := FillTheme.WHITE if success else FillTheme.TEAL_DEEP
	FillTheme.apply_button_skin(restart_button, accent, text_color, 24)
	FillTheme.style_button_text(restart_button, 22, text_color)
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 24)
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
	view.call("setup", _session_stickers, coins_total)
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
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 24)
	FillTheme.style_button_text(menu_button, 20, FillTheme.INK)
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0


func play_reward_animation() -> void:
	var coin := REWARD_COIN_SCENE.instantiate() as RewardCoin
	reward_layer.add_child(coin)
	coin.play(fill_button.get_global_rect().get_center(), coin_pill.get_global_rect().get_center())


func _build_numpad() -> void:
	var pad := NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(_on_text_changed)
	pad.submitted.connect(_on_input_submitted)
	_text_input = pad
	_numpad = pad
	_numpad_visual = null
	input_host.add_child(_make_numpad_block(pad))


func _build_keyboard() -> void:
	var key_size := 60
	if size.y < 520.0:
		key_size = 32
	elif size.y < 600.0:
		key_size = 34
	elif size.y < 660.0:
		key_size = 36
	elif size.y < 700.0:
		key_size = 40
	if size.x < 900.0:
		key_size = mini(key_size, 34)
	elif size.x < 1100.0:
		key_size = mini(key_size, 36)
	var compact := key_size <= 44
	var row_sep := 3 if key_size <= 44 else 4
	var keyboard_height := 4 * key_size + 3 * row_sep + 8
	var keyboard := KEYBOARD_SCENE.instantiate() as FullKeyboardUI
	keyboard.configure(str(_task.get("keyboard_layout", "de")), int(_task.get("max_length", 24)), key_size)
	keyboard.custom_minimum_size = Vector2(keyboard.preferred_width(), keyboard_height)
	keyboard.text_changed.connect(_on_text_changed)
	keyboard.submitted.connect(_on_input_submitted)
	_text_input = keyboard
	var holder := HBoxContainer.new()
	holder.name = "KeyboardHolder"
	holder.custom_minimum_size = Vector2(0, keyboard_height)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.alignment = BoxContainer.ALIGNMENT_CENTER
	holder.add_theme_constant_override("separation", 12 if compact else 16)
	keyboard.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	keyboard.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	holder.add_child(keyboard)
	var check := _make_check_button(keyboard.submit)
	check.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	check.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if key_size >= 56:
		check.custom_minimum_size = Vector2(180, 200)
	elif key_size >= 52:
		check.custom_minimum_size = Vector2(160, 160)
	elif key_size <= 32:
		check.custom_minimum_size = Vector2(130, 100)
	elif key_size <= 38:
		check.custom_minimum_size = Vector2(140, 110)
	else:
		check.custom_minimum_size = Vector2(150, 120)
	holder.add_child(check)
	input_host.add_child(holder)


func _build_choice(options: Array, with_audio: bool) -> void:
	_add_centered(_make_choice_box(options, with_audio))


func _build_learn_quiz() -> void:
	_add_knowledge_button()
	_add_centered(_make_choice_box(_get_choices(), false))


func _add_knowledge_button(label_text: String = "Wissen", tooltip: String = "Merksätze anzeigen und vorlesen") -> void:
	if actions_column == null:
		return
	var button := Button.new()
	button.name = "KnowledgeButton"
	button.text = label_text
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 16)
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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 20, 14))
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
			var all_button := _make_wide_button("🔊 Alle Merksätze anhören", Color("#DDF4F7"), FillTheme.TEAL_DEEP)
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
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 10)
	var audio_label := ""
	if with_audio:
		var animal_id := str(_task.get("animal", "")).strip_edges()
		var audio_path := str(_task.get("audio_path", _task.get("audio", ""))).strip_edges()
		var spoken_text := str(_task.get("spoken", "")).strip_edges()
		audio_label = str(_task.get("audio_label", "")).strip_edges()
		if audio_label.is_empty():
			if not animal_id.is_empty():
				audio_label = AnimalSounds.audio_label(animal_id)
			elif not audio_path.is_empty():
				audio_label = "Geräusch anhören"
			elif not spoken_text.is_empty():
				audio_label = _spoken_button_label(spoken_text)
			else:
				audio_label = "Anhören"
	else:
		var spoken_target := _spoken_target()
		if not spoken_target.is_empty():
			audio_label = _spoken_button_label(spoken_target)
	if not audio_label.is_empty():
		var audio_button := _make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = SPEAKER_ICON
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(_play_task_audio)
		_action_buttons.append(audio_button)
		box.add_child(audio_button)
	if _has_image_choices(options):
		var image_grid := GridContainer.new()
		image_grid.columns = clampi(options.size(), 1, 4)
		image_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		image_grid.add_theme_constant_override("h_separation", 12)
		image_grid.add_theme_constant_override("v_separation", 12)
		for option in options:
			var texture := _choice_image(option)
			var value_text := _choice_value(option)
			var label_text := _choice_label(option)
			var button := _make_image_button(texture, label_text)
			button.set_meta("value", value_text)
			button.pressed.connect(_on_choice_selected.bind(value_text, label_text))
			_choice_buttons.append(button)
			_action_buttons.append(button)
			image_grid.add_child(button)
		box.add_child(image_grid)
	elif _has_color_choices(options):
		var color_grid := GridContainer.new()
		color_grid.columns = clampi(options.size(), 1, 4)
		color_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		color_grid.add_theme_constant_override("h_separation", 12)
		color_grid.add_theme_constant_override("v_separation", 12)
		for option in options:
			var value_text := _choice_value(option)
			var label_text := _choice_label(option)
			var button := _make_swatch_button(option)
			button.set_meta("value", value_text)
			button.pressed.connect(_on_choice_selected.bind(value_text, label_text))
			_choice_buttons.append(button)
			_action_buttons.append(button)
			color_grid.add_child(button)
		box.add_child(color_grid)
	else:
		for option in options:
			var value_text := _choice_value(option)
			var label_text := _choice_label(option)
			var button := _make_wide_button(label_text, FillTheme.WHITE, FillTheme.INK)
			button.set_meta("value", value_text)
			button.pressed.connect(_on_choice_selected.bind(value_text, label_text))
			_choice_buttons.append(button)
			_action_buttons.append(button)
			box.add_child(button)
	_confirm_button = _make_confirm_button()
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	box.add_child(confirm_wrap)
	_refresh_choice_styles()
	return box


func _make_image_button(texture: Texture2D, label_text: String) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(128, 130)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label_text
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 20)
	if texture != null:
		var image := TextureRect.new()
		image.texture = texture
		image.anchor_left = 0.5
		image.anchor_top = 0.5
		image.anchor_right = 0.5
		image.anchor_bottom = 0.5
		image.offset_left = -48.0
		image.offset_top = -48.0
		image.offset_right = 48.0
		image.offset_bottom = 48.0
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.add_child(image)
	return button


func _has_image_choices(options: Array) -> bool:
	for option in options:
		if _choice_image(option) != null:
			return true
	return false


func _has_color_choices(options: Array) -> bool:
	for option in options:
		if not _choice_color(option).is_empty():
			return true
	return false


func _choice_color(choice: Variant) -> String:
	if choice is Dictionary:
		return str((choice as Dictionary).get("color", ""))
	return ""


func _make_swatch_button(choice: Variant) -> Button:
	var color_text := _choice_color(choice)
	var color := FillTheme.WHITE
	if not color_text.is_empty():
		color = Color.from_string(color_text, FillTheme.WHITE)
	var label_text := _choice_label(choice)
	var hide_label := false
	if choice is Dictionary:
		hide_label = bool((choice as Dictionary).get("hide_label", false))
	var button := Button.new()
	button.text = "" if hide_label else label_text
	button.custom_minimum_size = Vector2(140, 100)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = label_text
	button.set_meta("choice_color", color)
	var text_color := _contrast_text_color(color)
	FillTheme.apply_button_skin(button, color, text_color, 20)
	FillTheme.style_button_text(button, 20, text_color)
	return button


func _contrast_text_color(color: Color) -> Color:
	var luminance := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	return FillTheme.INK if luminance > 0.6 else FillTheme.WHITE


func _choice_value(choice: Variant) -> String:
	if choice is Dictionary:
		var data := choice as Dictionary
		return str(data.get("value", data.get("label", data.get("answer", ""))))
	return str(choice)


func _choice_label(choice: Variant) -> String:
	if choice is Dictionary:
		var data := choice as Dictionary
		return str(data.get("label", data.get("value", data.get("answer", ""))))
	return str(choice)


func _choice_image(choice: Variant) -> Texture2D:
	if choice is Dictionary:
		var data := choice as Dictionary
		var path := str(data.get("image", ""))
		if not path.is_empty() and ResourceLoader.exists(path):
			return load(path) as Texture2D
	return null


func _build_drag(options: Array) -> void:
	_add_centered(_make_drag_box(options))


func _make_drag_box(options: Array) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(560, 0)
	box.add_theme_constant_override("separation", 12)
	var spoken_target := _spoken_target()
	if not spoken_target.is_empty():
		var audio_label := _spoken_button_label(spoken_target)
		var audio_button := _make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = SPEAKER_ICON
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(_play_task_audio)
		_action_buttons.append(audio_button)
		box.add_child(audio_button)
	var zone := DropZone.new()
	box.add_child(zone)
	zone.custom_minimum_size = Vector2(560, 84)
	zone.dropped.connect(_on_dropped)
	_drop_zone = zone
	var tray_wrap := CenterContainer.new()
	var tray := HBoxContainer.new()
	tray.add_theme_constant_override("separation", 12)
	tray_wrap.add_child(tray)
	box.add_child(tray_wrap)
	for option in options:
		var tile := DragTile.new()
		tray.add_child(tile)
		var value_text := _choice_value(option)
		tile.setup(value_text, _choice_label(option), _choice_image(option))
		tile.preview_requested.connect(_on_drag_preview)
		tile.pressed.connect(_on_drag_tile_pressed.bind(value_text))
		_action_buttons.append(tile)
	_confirm_button = _make_confirm_button()
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	box.add_child(confirm_wrap)
	return box


func _build_puzzle() -> void:
	var kind := str(_task.get("puzzle_kind", "")).to_lower()
	match kind:
		"number_house":
			_build_number_house()
		"missing_number":
			_build_missing_number()
		"clock_read":
			_build_clock_read()
		"number_trace":
			_build_trace()
		"sound_picture":
			_build_sound_picture()
		_:
			_build_choice(_get_choices(), false)


func _build_number_house() -> void:
	var roof := int(_task.get("roof", 10))
	var left := int(_task.get("left", 0))
	var right := int(_task.get("right", 0))
	var missing := str(_task.get("missing", "right")).to_lower()
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(500, 0)
	box.add_theme_constant_override("separation", 8)
	var house := NumberHouse.new()
	house.setup(roof, left, right, missing)
	house.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(house)
	_puzzle_blank_label = house.blank_label
	box.add_child(_make_puzzle_numpad())
	_add_centered(box)


func _build_missing_number() -> void:
	var equation: Array = _task.get("equation", [])
	if equation.is_empty():
		_build_numpad()
		return
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(520, 0)
	box.add_theme_constant_override("separation", 10)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 22, 16, 14))
	box.add_child(card)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	card.add_child(row)
	for raw_token in equation:
		var token := str(raw_token)
		if token == "?":
			row.add_child(_make_puzzle_blank_card())
			continue
		var label := Label.new()
		label.text = token
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(label, 40, FillTheme.TEAL_DEEP)
		row.add_child(label)
	box.add_child(_make_puzzle_numpad())
	_add_centered(box)


func _make_puzzle_blank_card() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(76, 76)
	var style := FillTheme.rounded_style(Color("#FFF8D6"), 16, 8, 6)
	style.border_color = FillTheme.LEMON_DARK
	style.border_width_left = 3
	style.border_width_right = 3
	style.border_width_top = 3
	style.border_width_bottom = 3
	panel.add_theme_stylebox_override("panel", style)
	var answer := Label.new()
	answer.text = "?"
	answer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	answer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	answer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(answer, 38, FillTheme.MUTED)
	panel.add_child(answer)
	_puzzle_blank_label = answer
	return panel


func _make_puzzle_numpad() -> HBoxContainer:
	var pad := NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(_on_text_changed)
	pad.submitted.connect(_on_input_submitted)
	_text_input = pad
	_numpad = pad
	_numpad_visual = null
	return _make_numpad_block(pad)


func _build_clock_read() -> void:
	var options := _get_choices()
	if options.is_empty():
		_build_choice(options, false)
		return
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 26)
	var clock_card := PanelContainer.new()
	clock_card.custom_minimum_size = Vector2(306, 306)
	var clock_style := FillTheme.rounded_style(Color.WHITE, 26, 0, 0)
	clock_style.border_color = Color("#D3DDE2")
	clock_style.border_width_left = 2
	clock_style.border_width_right = 2
	clock_style.border_width_top = 2
	clock_style.border_width_bottom = 2
	clock_card.add_theme_stylebox_override("panel", clock_style)
	var clock_wrap := CenterContainer.new()
	clock_card.add_child(clock_wrap)
	var face := ClockFace.new()
	face.custom_minimum_size = Vector2(280, 280)
	face.set_time(int(_task.get("clock_hour", 12)), int(_task.get("clock_minute", 0)))
	clock_wrap.add_child(face)
	row.add_child(clock_card)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(400, 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 12)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for option in options:
		var value_text := _choice_value(option)
		var label_text := _choice_label(option)
		var button := _make_wide_button(label_text, FillTheme.WHITE, FillTheme.INK)
		button.custom_minimum_size = Vector2(190, 64)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.set_meta("value", value_text)
		button.pressed.connect(_on_choice_selected.bind(value_text, label_text))
		_choice_buttons.append(button)
		_action_buttons.append(button)
		grid.add_child(button)
	side.add_child(grid)
	_confirm_button = _make_confirm_button()
	_confirm_button.custom_minimum_size = Vector2(0, 56)
	_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_action_buttons.append(_confirm_button)
	side.add_child(_confirm_button)
	row.add_child(side)
	_refresh_choice_styles()
	_add_centered(row)


func _build_sound_picture() -> void:
	var box := _make_drag_box(_get_choices())
	var sound_id := str(_task.get("animal", "")).strip_edges()
	var audio_button := _make_wide_button(AnimalSounds.audio_label(sound_id), FillTheme.TEAL_DEEP, FillTheme.WHITE)
	audio_button.icon = SPEAKER_ICON
	audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
	audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
	audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
	audio_button.pressed.connect(_play_task_audio)
	_action_buttons.append(audio_button)
	box.add_child(audio_button)
	box.move_child(audio_button, 0)
	_add_centered(box)


func _build_visual_numpad() -> void:
	var visual := _make_visual_equation(true)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	var visual_card := visual.get("card", null) as Control
	if visual_card != null:
		box.add_child(visual_card)
	_visual_answer_label = visual.get("question", null) as Label
	var pad := NUM_PAD_SCENE.instantiate() as NumpadUI
	pad.text_changed.connect(_on_text_changed)
	pad.submitted.connect(_on_input_submitted)
	_text_input = pad
	_numpad = pad
	box.add_child(_make_numpad_block(pad))
	input_host.add_child(box)
	_numpad_visual = visual_card


func _build_visual_choice() -> void:
	var raw_options := _get_choices()
	if raw_options.is_empty():
		_build_choice(raw_options, false)
		return
	# Bei „Bilder + Auswahl“ sind die Icon-Gruppen das Bild; die Antworten
	# selbst sind Zahlen (bei Vergleichsaufgaben Wörter wie links/rechts).
	# Bilder oder Farbfelder als Antwortoptionen ergeben hier keinen Sinn und
	# werden deshalb auch bei alten/eigenen Aufgaben nur als Text angeboten.
	var options: Array = []
	for raw in raw_options:
		var value_text := _choice_value(raw).strip_edges()
		var label_text := _choice_label(raw).strip_edges()
		if label_text.is_empty():
			label_text = value_text
		if label_text.is_empty():
			continue
		options.append({"value": value_text, "label": label_text})
	if options.is_empty():
		_build_choice(options, false)
		return
	var box := _make_choice_box(options, false)
	box.custom_minimum_size = Vector2(maxf(box.custom_minimum_size.x, 700.0), 0)
	var visual := _make_visual_equation(false)
	var visual_card := visual.get("card", null) as Control
	if visual_card != null:
		box.add_child(visual_card)
		box.move_child(visual_card, 0)
	_add_centered(box)


func _make_visual_equation(show_question: bool) -> Dictionary:
	var icon_path := str(_task.get("icon", "res://assets/ui/icon_lemon.png"))
	var texture: Texture2D = null
	if ResourceLoader.exists(icon_path):
		texture = load(icon_path) as Texture2D
	if texture == null:
		texture = load("res://assets/ui/icon_lemon.png") as Texture2D
	var left_count := maxi(1, int(_task.get("left", 1)))
	var right_count := maxi(0, int(_task.get("right", 0)))
	var operation := str(_task.get("operator", "+")).strip_edges()
	var single_group := right_count <= 0 or operation.is_empty()
	var visual_card := PanelContainer.new()
	visual_card.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 20, 18, 12))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	visual_card.add_child(row)
	row.add_child(_make_icon_group(texture, left_count, false))
	if not single_group:
		var operator_label := Label.new()
		operator_label.text = operation if operation == "+" or operation == "-" or operation == "?" else "?"
		operator_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(operator_label, 36, FillTheme.TEAL_DEEP)
		row.add_child(operator_label)
		row.add_child(_make_icon_group(texture, right_count, operation == "-"))
	var question_label: Label = null
	if show_question:
		var equals_label := Label.new()
		equals_label.text = "="
		equals_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(equals_label, 36, FillTheme.TEAL_DEEP)
		row.add_child(equals_label)
		question_label = Label.new()
		question_label.text = "?"
		question_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(question_label, 40, FillTheme.TEAL_DEEP)
		row.add_child(question_label)
	return {"card": visual_card, "question": question_label}


func _make_icon_group(texture: Texture2D, count: int, dimmed: bool) -> HBoxContainer:
	var group := HBoxContainer.new()
	group.alignment = BoxContainer.ALIGNMENT_CENTER
	group.add_theme_constant_override("separation", 6)
	var base_alpha := 0.4 if dimmed else 1.0
	for _index in count:
		var mark := Button.new()
		mark.flat = true
		mark.focus_mode = Control.FOCUS_NONE
		mark.toggle_mode = true
		mark.custom_minimum_size = Vector2(56, 56)
		mark.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		mark.tooltip_text = "Antippen, um das Bild abzustreichen"
		mark.accessibility_name = "Bild abstreichen"
		var icon := TextureRect.new()
		icon.texture = texture
		icon.anchor_right = 1.0
		icon.anchor_bottom = 1.0
		icon.offset_left = 4.0
		icon.offset_top = 4.0
		icon.offset_right = -4.0
		icon.offset_bottom = -4.0
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon.modulate = Color(1, 1, 1, base_alpha)
		mark.add_child(icon)
		var strike := Line2D.new()
		strike.points = PackedVector2Array([Vector2(7, 49), Vector2(49, 7)])
		strike.width = 5.0
		strike.default_color = FillTheme.CORAL
		strike.antialiased = true
		strike.begin_cap_mode = Line2D.LINE_CAP_ROUND
		strike.end_cap_mode = Line2D.LINE_CAP_ROUND
		strike.visible = false
		mark.add_child(strike)
		mark.toggled.connect(func(pressed: bool) -> void:
			strike.visible = pressed
			icon.modulate = Color(1, 1, 1, 0.3 if pressed else base_alpha)
			SFXManager.play_click()
		)
		group.add_child(mark)
		_action_buttons.append(mark)
	return group


func _build_order() -> void:
	var raw_tiles: Variant = _task.get("tiles", [])
	if not (raw_tiles is Array):
		return
	var values: Array[String] = []
	for raw_tile in raw_tiles:
		values.append(str(raw_tile))
	if values.size() > 6:
		values.resize(6)
	if values.is_empty():
		return
	values.shuffle()
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 10)
	var slot_row := HFlowContainer.new()
	slot_row.alignment = FlowContainer.ALIGNMENT_CENTER
	slot_row.add_theme_constant_override("h_separation", 8)
	slot_row.add_theme_constant_override("v_separation", 8)
	box.add_child(slot_row)
	for index in values.size():
		var slot := DropZone.new()
		slot.setup_order_slot()
		slot.slot_activated.connect(_on_order_slot_activated.bind(index))
		slot.dropped.connect(_on_order_slot_dropped.bind(index))
		slot_row.add_child(slot)
		_order_slots.append(slot)
		_order_slot_values.append("")
		_order_slot_tiles.append(-1)
	var tray := HFlowContainer.new()
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.add_theme_constant_override("h_separation", 8)
	tray.add_theme_constant_override("v_separation", 8)
	box.add_child(tray)
	for index in values.size():
		var tile := DragTile.new()
		tray.add_child(tile)
		tile.setup(values[index], values[index], null)
		tile.custom_minimum_size = Vector2(120, 56)
		tile.add_theme_font_size_override("font_size", 18)
		tile.preview_requested.connect(_on_order_preview)
		tile.pressed.connect(_on_order_tile_pressed.bind(index))
		_order_tiles.append(tile)
		_action_buttons.append(tile)
	_confirm_button = _make_confirm_button()
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	box.add_child(confirm_wrap)
	_add_centered(box)


func _on_order_tile_pressed(tile_index: int) -> void:
	if _input_locked or tile_index < 0 or tile_index >= _order_tiles.size():
		return
	if not _order_tiles[tile_index].visible:
		return
	var slot_index := _first_empty_order_slot()
	if slot_index < 0:
		SFXManager.play_error()
		return
	_place_order_tile(tile_index, slot_index)


func _on_order_slot_activated(slot_index: int) -> void:
	if _input_locked or slot_index < 0 or slot_index >= _order_slots.size():
		return
	var tile_index := _order_slot_tiles[slot_index]
	if tile_index < 0:
		return
	_order_slot_values[slot_index] = ""
	_order_slot_tiles[slot_index] = -1
	var slot := _order_slots[slot_index]
	slot.clear_value()
	slot.set_drop_enabled(true)
	if tile_index < _order_tiles.size():
		_order_tiles[tile_index].visible = true
	SFXManager.play_click()
	_update_order_answer()


func _on_order_slot_dropped(value: String, slot_index: int) -> void:
	if _input_locked or slot_index < 0 or slot_index >= _order_slots.size():
		return
	if not _order_slot_values[slot_index].is_empty():
		return
	var tile_index := _find_unused_order_tile(value)
	if tile_index < 0:
		var slot := _order_slots[slot_index]
		slot.clear_value()
		slot.set_drop_enabled(true)
		return
	_place_order_tile(tile_index, slot_index)


func _on_order_preview(value: String) -> void:
	if not _input_locked:
		TTSManager.speak(value, _choice_language())


func _place_order_tile(tile_index: int, slot_index: int) -> void:
	if tile_index < 0 or tile_index >= _order_tiles.size():
		return
	if slot_index < 0 or slot_index >= _order_slots.size():
		return
	if not _order_slot_values[slot_index].is_empty():
		return
	var tile := _order_tiles[tile_index]
	if not tile.visible:
		return
	var value := str(tile.value)
	_order_slot_values[slot_index] = value
	_order_slot_tiles[slot_index] = tile_index
	tile.visible = false
	var slot := _order_slots[slot_index]
	slot.set_value(value)
	slot.set_drop_enabled(false)
	SFXManager.play_click()
	_update_order_answer()


func _find_unused_order_tile(value: String) -> int:
	for index in _order_tiles.size():
		var tile := _order_tiles[index]
		if tile.visible and str(tile.value) == value:
			return index
	return -1


func _first_empty_order_slot() -> int:
	for index in _order_slot_values.size():
		if _order_slot_values[index].is_empty():
			return index
	return -1


func _update_order_answer() -> void:
	var all_filled := not _order_slot_values.is_empty()
	var parts := PackedStringArray()
	for value in _order_slot_values:
		if value.is_empty():
			all_filled = false
		parts.append(value)
	if not all_filled:
		_selected_value = ""
		if _confirm_button != null:
			_confirm_button.disabled = true
		return
	_selected_value = str(_task.get("joiner", "")).join(parts)
	if _confirm_button != null:
		_confirm_button.disabled = false


func _build_drag_count() -> void:
	var icon_path := str(_task.get("item_image", "res://assets/ui/icon_lemon.png"))
	var texture: Texture2D = null
	if ResourceLoader.exists(icon_path):
		texture = load(icon_path) as Texture2D
	if texture == null:
		texture = load("res://assets/ui/icon_lemon.png") as Texture2D
	var item_label := str(_task.get("item_label", "Zitrone"))
	var item_plural := str(_task.get("item_plural", item_label))
	var container_label := str(_task.get("container_label", "Korb"))
	var available := clampi(int(_task.get("available", 5)), 1, 8)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(620, 0)
	box.add_theme_constant_override("separation", 10)
	var zone := DropZone.new()
	zone.setup_count_mode(texture, available, item_plural, container_label)
	zone.dropped.connect(_on_dropped)
	zone.custom_minimum_size = Vector2(560, 132)
	box.add_child(zone)
	_drop_zone = zone
	var tray_wrap := CenterContainer.new()
	var tray := HBoxContainer.new()
	tray.add_theme_constant_override("separation", 8)
	tray_wrap.add_child(tray)
	box.add_child(tray_wrap)
	for _index in available:
		var tile := DragTile.new()
		tray.add_child(tile)
		tile.setup(item_label, item_label, texture)
		tile.custom_minimum_size = Vector2(82, 82)
		tile.preview_requested.connect(_on_drag_preview)
		tile.pressed.connect(_on_count_tile_pressed)
		_action_buttons.append(tile)
	_confirm_button = _make_confirm_button()
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var clear_button := Button.new()
	clear_button.text = "Leeren"
	clear_button.custom_minimum_size = Vector2(150, 52)
	clear_button.focus_mode = Control.FOCUS_ALL
	clear_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(clear_button, Color("#E4E9EC"), FillTheme.INK, 18)
	FillTheme.style_button_text(clear_button, 18, FillTheme.INK)
	clear_button.pressed.connect(_on_clear_count_pressed)
	actions.add_child(clear_button)
	actions.add_child(_confirm_button)
	_action_buttons.append(clear_button)
	_action_buttons.append(_confirm_button)
	box.add_child(actions)
	_add_centered(box)


func _build_place_parts() -> void:
	var raw_slots: Variant = _task.get("slots", [])
	var raw_pieces: Variant = _task.get("pieces", [])
	if not (raw_slots is Array) or not (raw_pieces is Array) or (raw_slots as Array).is_empty() or (raw_pieces as Array).is_empty():
		_build_choice(_get_choices(), false)
		return
	var box := HBoxContainer.new()
	box.custom_minimum_size = Vector2(660, 0)
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var board_aspect := clampf(float(_task.get("board_aspect", 1.6)), 1.2, 2.2)
	var board_holder := AspectRatioContainer.new()
	board_holder.ratio = board_aspect
	board_holder.stretch_mode = AspectRatioContainer.STRETCH_WIDTH_CONTROLS_HEIGHT
	board_holder.custom_minimum_size = Vector2(320, 320.0 / board_aspect)
	board_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var board := PlacementBoard.new()
	board.name = "PlacementBoard"
	board_holder.add_child(board)
	board.setup(_task)
	board.answer_changed.connect(_on_placement_answer_changed)
	board.selection_changed.connect(_on_placement_selection_changed)
	board.piece_used.connect(_on_placement_piece_used)
	board.piece_freed.connect(_on_placement_piece_freed)
	_placement_board = board
	box.add_child(board_holder)

	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(200, 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 6)
	var tray_title := Label.new()
	tray_title.text = "Teile"
	tray_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(tray_title, 16, FillTheme.TEAL_DEEP)
	side.add_child(tray_title)
	var tray_wrap := CenterContainer.new()
	var tray := GridContainer.new()
	tray.columns = 2
	tray.add_theme_constant_override("h_separation", 6)
	tray.add_theme_constant_override("v_separation", 6)
	tray_wrap.add_child(tray)
	side.add_child(tray_wrap)
	for piece_data in board.get_piece_data_list():
		var piece_button := PlacementPiece.new()
		tray.add_child(piece_button)
		piece_button.setup(piece_data)
		piece_button.piece_pressed.connect(_on_placement_piece_pressed)
		piece_button.preview_requested.connect(_on_placement_piece_preview)
		piece_button.drag_started.connect(_on_placement_piece_drag_started)
		piece_button.drag_finished.connect(_on_placement_piece_drag_finished)
		var piece_id := str(piece_data.get("id", ""))
		piece_button.set_used(board.is_piece_used(piece_id))
		_placement_pieces.append(piece_button)
		_action_buttons.append(piece_button)

	var explanation := str(_task.get("explanation", "")).strip_edges()
	if not explanation.is_empty():
		_add_knowledge_button("Warum?", "Erklärung anzeigen")

	_confirm_button = _make_confirm_button()
	_confirm_button.custom_minimum_size = Vector2(160, 48)
	_confirm_button.text = "✓ Prüfen"
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	side.add_child(confirm_wrap)
	box.add_child(side)
	_add_centered(box)
	_on_placement_answer_changed(board.get_answer(), board.is_complete())


func _on_placement_piece_pressed(piece_id: String) -> void:
	if _input_locked or _placement_board == null:
		return
	SFXManager.play_click()
	_placement_board.select_piece(piece_id)


func _on_placement_piece_preview(label_text: String) -> void:
	if _input_locked:
		return
	var spoken := label_text.strip_edges()
	if not spoken.is_empty():
		TTSManager.speak(spoken, _choice_language())


func _on_placement_piece_drag_started(piece_id: String) -> void:
	if _placement_board != null:
		_placement_board.begin_drag(piece_id)


func _on_placement_piece_drag_finished(_piece_id: String) -> void:
	if _placement_board != null:
		_placement_board.clear_selection()


func _on_placement_selection_changed(piece_id: String) -> void:
	_placement_selected = piece_id
	for piece_button in _placement_pieces:
		if is_instance_valid(piece_button):
			piece_button.set_selected(piece_button.piece_id == piece_id)


func _on_placement_piece_used(piece_id: String) -> void:
	SFXManager.play_click()
	for piece_button in _placement_pieces:
		if is_instance_valid(piece_button) and piece_button.piece_id == piece_id:
			piece_button.set_used(true)
			piece_button.set_selected(false)


func _on_placement_piece_freed(piece_id: String) -> void:
	SFXManager.play_click()
	for piece_button in _placement_pieces:
		if is_instance_valid(piece_button) and piece_button.piece_id == piece_id:
			piece_button.set_used(false)


func _on_placement_answer_changed(answer: String, complete: bool) -> void:
	if _input_locked:
		return
	_selected_value = answer if complete else ""
	if _confirm_button != null and is_instance_valid(_confirm_button):
		_confirm_button.disabled = not complete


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
	_match_generation += 1
	_match_cards.clear()
	_match_selected.clear()
	_match_busy = false
	_match_memory = str(_task.get("type", "")).to_lower() == "memory"
	var pairs: Array = _task.get("pairs", [])
	if pairs.is_empty():
		return
	var box := _new_box(0.0)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cards_total := pairs.size() * 2
	var compact := get_viewport_rect().size.y < 620.0 or get_viewport_rect().size.x < 1120.0
	var card_size := Vector2(132, 110) if compact else Vector2(148, 122)
	if _match_memory:
		# Memory-Karten zeigen nur ein Bild oder nur ein Wort – da darf die
		# Kachel etwas groesser sein, damit die Bilder gut sichtbar sind.
		card_size = Vector2(140, 116) if compact else Vector2(156, 132)
	var grid := GridContainer.new()
	grid.columns = 3 if cards_total <= 6 else 4
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 8 if compact else 10)
	grid.add_theme_constant_override("v_separation", 8 if compact else 10)
	box.add_child(grid)
	var answer_parts: Array[String] = []
	var cards: Array[Dictionary] = []
	for index in pairs.size():
		var pair: Dictionary = pairs[index]
		var left: Dictionary = pair.get("left", {})
		var right: Dictionary = pair.get("right", {})
		answer_parts.append("%s:%s" % [str(left.get("value", "")), str(right.get("value", ""))])
		cards.append({"index": index, "side": "left", "data": left})
		cards.append({"index": index, "side": "right", "data": right})
	cards.shuffle()
	for card in cards:
		_add_match_card(grid, int(card.get("index", 0)), str(card.get("side", "left")), card.get("data", {}), card_size)
	answer_parts.sort()
	_match_answer = "|".join(answer_parts)
	_add_centered(box)


func _add_match_card(grid: GridContainer, pair_index: int, side: String, data: Dictionary, card_size: Vector2 = Vector2(148, 122)) -> void:
	var value := str(data.get("value", data.get("label", "")))
	var label := str(data.get("label", value))
	var texture := _choice_image(data)
	var image_only := texture != null and label.strip_edges().is_empty()
	var accessible_label := label.strip_edges()
	if accessible_label.is_empty() and texture != null:
		# Bei reinen Bildkarten gibt es keinen sichtbaren Text. Für Tooltip und
		# Screenreader leiten wir deshalb einen lesbaren Namen aus dem Bildpfad ab.
		var image_path := str(data.get("image", data.get("path", "")))
		accessible_label = image_path.get_file().get_basename().replace("_", " ").capitalize()
	var face_pad := 5.0 if image_only else 8.0
	var button := Button.new()
	button.custom_minimum_size = card_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	# Im Memory-Spiel liegt die Karte verdeckt. Ein konkreter Tooltip würde die
	# Lösung verraten; beim Aufdecken wird der Name in _reveal_match_card gesetzt.
	var exposed_label := "Memory-Karte" if _match_memory else accessible_label
	button.tooltip_text = exposed_label
	button.accessibility_name = exposed_label
	FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 18)
	var face := VBoxContainer.new()
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	face.offset_left = face_pad
	face.offset_top = face_pad
	face.offset_right = -face_pad
	face.offset_bottom = -face_pad
	face.alignment = BoxContainer.ALIGNMENT_CENTER
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	button.add_child(face)
	if texture != null:
		var image := TextureRect.new()
		image.texture = texture
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if image_only:
			image.custom_minimum_size = Vector2(48, 48)
			image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			image.size_flags_vertical = Control.SIZE_EXPAND_FILL
			# Die Bild-Assets sind 96x96 Pixel. In der groesseren Memory-Kachel
			# werden sie hochskaliert, daher linear filtern statt harter Pixelkanten.
			image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		else:
			image.custom_minimum_size = Vector2(60, 48)
			image.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		face.add_child(image)
	var label_node := Label.new()
	label_node.text = label
	label_node.visible = not label.strip_edges().is_empty()
	label_node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label_node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label_node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label_node.max_lines_visible = 2
	label_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(label_node, 21 if _match_memory else 15, FillTheme.INK, true)
	face.add_child(label_node)
	var back := Label.new()
	back.text = "?"
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(back, 42, FillTheme.TEAL_DEEP)
	button.add_child(back)
	face.visible = not _match_memory
	back.visible = _match_memory
	var card := {
		"button": button,
		"face": face,
		"back": back,
		"pair": pair_index,
		"side": side,
		"value": value,
		"label": label,
		"accessible_label": accessible_label,
		"matched": false
	}
	_match_cards.append(card)
	button.pressed.connect(_on_match_card_pressed.bind(_match_cards.size() - 1))
	_action_buttons.append(button)
	grid.add_child(button)


func _on_match_card_pressed(index: int) -> void:
	if _input_locked or _match_busy or index < 0 or index >= _match_cards.size():
		return
	var card: Dictionary = _match_cards[index]
	if bool(card.get("matched", false)) or _match_selected.has(card):
		return
	_reveal_match_card(card)
	_set_match_card_selected(card, true)
	_match_selected.append(card)
	TTSManager.speak(str(card.get("label", card.get("value", ""))), _choice_language())
	if _match_selected.size() < 2:
		return
	var first: Dictionary = _match_selected[0]
	var second: Dictionary = _match_selected[1]
	var same_pair := int(first.get("pair", -1)) == int(second.get("pair", -2))
	var different_side := str(first.get("side", "")) != str(second.get("side", ""))
	if same_pair and different_side:
		first["matched"] = true
		second["matched"] = true
		for matched_card in [first, second]:
			var matched_button := matched_card.get("button") as Button
			matched_button.disabled = true
			FillTheme.apply_button_skin(matched_button, Color("#DFF3E2"), FillTheme.TEAL_DEEP, 18)
		_match_selected.clear()
		SFXManager.play_success()
		var all_matched := true
		for entry in _match_cards:
			if not bool(entry.get("matched", false)):
				all_matched = false
				break
		if all_matched:
			_submit_answer(_match_answer)
		return
	SFXManager.play_error()
	_match_busy = true
	var generation := _match_generation
	await get_tree().create_timer(0.65).timeout
	if generation != _match_generation or not is_inside_tree():
		return
	for entry in _match_selected:
		_set_match_card_selected(entry, false)
		_hide_match_card(entry)
	_match_selected.clear()
	_match_busy = false


func _set_match_card_selected(card: Dictionary, selected: bool) -> void:
	var button := card.get("button") as Button
	if not is_instance_valid(button) or button.disabled:
		return
	FillTheme.apply_button_skin(button, FillTheme.YELLOW if selected else FillTheme.WHITE, FillTheme.TEAL_DEEP if selected else FillTheme.INK, 18)


func _reveal_match_card(card: Dictionary) -> void:
	if _match_memory:
		(card.get("face") as Control).visible = true
		(card.get("back") as Control).visible = false
		var button := card.get("button") as Button
		if is_instance_valid(button):
			var label := str(card.get("accessible_label", "Memory-Karte"))
			button.tooltip_text = label
			button.accessibility_name = label


func _hide_match_card(card: Dictionary) -> void:
	if _match_memory:
		(card.get("face") as Control).visible = false
		(card.get("back") as Control).visible = true
		var button := card.get("button") as Button
		if is_instance_valid(button):
			button.tooltip_text = "Memory-Karte"
			button.accessibility_name = "Memory-Karte"


func _build_sort_bins() -> void:
	_sort_bins.clear()
	_sort_tiles.clear()
	_sort_selected = -1
	var bins: Array = _task.get("bins", [])
	var tiles: Array = _task.get("tiles", [])
	if bins.is_empty() or tiles.is_empty():
		return
	if bool(_task.get("shuffle", true)) and tiles.size() > 1:
		tiles = tiles.duplicate()
		tiles.shuffle()
	var box := _new_box(760.0)
	box.add_theme_constant_override("separation", 6)
	var has_images := false
	for tile_data in tiles:
		if tile_data is Dictionary and not str(tile_data.get("image", "")).is_empty():
			has_images = true
			break
	var hint := Label.new()
	hint.text = "Tippe ein Bild und dann den passenden Korb." if has_images else "Tippe ein Wort und dann den passenden Korb."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(hint, 13, FillTheme.MUTED, true)
	box.add_child(hint)
	var hint_continue := Label.new()
	hint_continue.text = "Erst alle einsortieren, dann „Prüfen“."
	hint_continue.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_continue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint_continue, 12, FillTheme.MUTED, false)
	box.add_child(hint_continue)
	var bins_row := HBoxContainer.new()
	bins_row.alignment = BoxContainer.ALIGNMENT_CENTER
	bins_row.add_theme_constant_override("separation", 6)
	box.add_child(bins_row)
	for bin_data in bins:
		if not (bin_data is Dictionary):
			continue
		var bin_id := str(bin_data.get("id", ""))
		var bin_label := str(bin_data.get("label", bin_id))
		var bin_panel := PanelContainer.new()
		bin_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var bin_style := FillTheme.rounded_style(Color(1, 1, 1, 0.72), 18, 8, 6)
		bin_style.border_color = Color(0.85, 0.91, 0.93, 1)
		bin_style.border_width_left = 2
		bin_style.border_width_right = 2
		bin_style.border_width_top = 2
		bin_style.border_width_bottom = 2
		bin_panel.add_theme_stylebox_override("panel", bin_style)
		var bin_box := VBoxContainer.new()
		bin_box.add_theme_constant_override("separation", 4)
		bin_panel.add_child(bin_box)
		var title := Button.new()
		title.text = bin_label
		title.custom_minimum_size = Vector2(160, 36)
		title.focus_mode = Control.FOCUS_ALL
		title.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(title, FillTheme.TEAL_DEEP, FillTheme.WHITE, 14)
		FillTheme.style_button_text(title, 16, FillTheme.WHITE)
		title.pressed.connect(_on_sort_bin_pressed.bind(bin_id))
		_action_buttons.append(title)
		bin_box.add_child(title)
		var flow := HFlowContainer.new()
		flow.custom_minimum_size = Vector2(160, 48)
		flow.add_theme_constant_override("h_separation", 5)
		flow.add_theme_constant_override("v_separation", 5)
		bin_box.add_child(flow)
		bins_row.add_child(bin_panel)
		_sort_bins.append({"id": bin_id, "label": bin_label, "flow": flow, "title": title})
	var tray := HFlowContainer.new()
	tray.custom_minimum_size = Vector2(0, 0)
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.add_theme_constant_override("h_separation", 6)
	tray.add_theme_constant_override("v_separation", 5)
	box.add_child(tray)
	for tile_data in tiles:
		if not (tile_data is Dictionary):
			continue
		var value := str(tile_data.get("value", ""))
		var label := str(tile_data.get("label", value))
		var texture := _choice_image(tile_data)
		var tile_size := Vector2(96, 96) if texture != null else Vector2(108, 42)
		var button := _make_tile_button(value, label, texture, tile_size)
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_on_sort_tile_pressed.bind(_sort_tiles.size()))
		_action_buttons.append(button)
		tray.add_child(button)
		_sort_tiles.append({
			"value": value, "label": label, "image": texture,
			"bin": str(tile_data.get("bin", "")),
			"button": button, "placed": "", "placed_button": null
		})
	_confirm_button = _make_confirm_button()
	_confirm_button.custom_minimum_size = Vector2(460, 48)
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	box.add_child(confirm_wrap)
	_add_centered(box)


func _on_sort_tile_pressed(index: int) -> void:
	if _input_locked or index < 0 or index >= _sort_tiles.size():
		return
	var tile: Dictionary = _sort_tiles[index]
	if not (tile.get("button") as Button).visible:
		return
	SFXManager.play_click()
	TTSManager.speak(str(tile.get("label", tile.get("value", ""))), _choice_language())
	_sort_selected = index
	for i in _sort_tiles.size():
		var entry: Dictionary = _sort_tiles[i]
		_highlight_tile(entry.get("button") as Button, i == index)


func _on_sort_bin_pressed(bin_id: String) -> void:
	if _input_locked or _sort_selected < 0 or _sort_selected >= _sort_tiles.size():
		return
	var tile: Dictionary = _sort_tiles[_sort_selected]
	var button := tile.get("button") as Button
	if not button.visible:
		return
	var flow: HFlowContainer = null
	for bin_entry in _sort_bins:
		if str(bin_entry.get("id", "")) == bin_id:
			flow = bin_entry.get("flow") as HFlowContainer
			break
	if flow == null:
		return
	SFXManager.play_click()
	button.visible = false
	tile["placed"] = bin_id
	var placed := Button.new()
	placed.text = str(tile.get("label", tile.get("value", "")))
	placed.custom_minimum_size = Vector2(96, 30)
	placed.focus_mode = Control.FOCUS_ALL
	placed.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(placed, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(placed, 12, FillTheme.INK)
	var tile_index := _sort_selected
	placed.pressed.connect(_on_sort_placed_pressed.bind(tile_index))
	_action_buttons.append(placed)
	flow.add_child(placed)
	tile["placed_button"] = placed
	_sort_selected = -1
	_update_sort_answer()
	call_deferred("_sync_input_host_height")


func _on_sort_placed_pressed(index: int) -> void:
	if _input_locked or index < 0 or index >= _sort_tiles.size():
		return
	var tile: Dictionary = _sort_tiles[index]
	var placed := tile.get("placed_button") as Button
	if is_instance_valid(placed):
		placed.queue_free()
	tile["placed_button"] = null
	tile["placed"] = ""
	(tile.get("button") as Button).visible = true
	_highlight_tile(tile.get("button") as Button, false)
	SFXManager.play_click()
	_update_sort_answer()
	call_deferred("_sync_input_host_height")


func _update_sort_answer() -> void:
	var placed_count := 0
	for tile in _sort_tiles:
		if not str(tile.get("placed", "")).is_empty():
			placed_count += 1
	if placed_count < _sort_tiles.size():
		_selected_value = ""
		if _confirm_button != null:
			_confirm_button.disabled = true
		return
	var parts: Array[String] = []
	for bin_entry in _sort_bins:
		var bin_id := str(bin_entry.get("id", ""))
		var values: Array[String] = []
		for tile in _sort_tiles:
			if str(tile.get("placed", "")) == bin_id:
				values.append(str(tile.get("value", "")))
		parts.append("%s:%s" % [bin_id, ",".join(values)])
	_selected_value = "|".join(parts)
	if _confirm_button != null:
		_confirm_button.disabled = false


func _build_size_tap() -> void:
	var raw_items: Variant = _task.get("items", [])
	if not (raw_items is Array) or (raw_items as Array).is_empty():
		_build_choice(_get_choices(), false)
		return
	var shape := str(_task.get("shape", "dot")).to_lower()
	var board := SizeTapBoard.new()
	board.name = "SizeTapBoard"
	board.shape = shape
	board.color_name = str(_task.get("color", "teal")).to_lower()
	board.image_path = str(_task.get("image", "")).strip_edges()
	board.custom_minimum_size = Vector2(620, 360)
	board.size = Vector2(620, 360)
	for raw_item in (raw_items as Array):
		if not (raw_item is Dictionary):
			continue
		var item := raw_item as Dictionary
		var item_id := str(item.get("id", "")).strip_edges()
		if item_id.is_empty():
			continue
		board.items.append(item)
		var hit := _size_tap_hit_rect(item, shape)
		var button := Button.new()
		button.text = ""
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.accessibility_name = "Form"
		button.set_meta("item_id", item_id)
		button.position = hit.position
		button.size = hit.size
		button.custom_minimum_size = hit.size
		button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		var hover := FillTheme.rounded_style(Color(0.05, 0.55, 0.60, 0.10), 18, 0, 0)
		hover.border_color = Color(0.05, 0.55, 0.60, 0.32)
		hover.border_width_left = 2
		hover.border_width_right = 2
		hover.border_width_top = 2
		hover.border_width_bottom = 2
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", hover)
		button.add_theme_stylebox_override("focus", FillTheme.focus_style(16))
		button.pressed.connect(_on_size_tap_item.bind(item_id))
		board.add_child(button)
		_action_buttons.append(button)
	_add_centered(board)


func _size_tap_hit_rect(item: Dictionary, shape: String) -> Rect2:
	var center := Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))
	match shape:
		"bar":
			var bar_width := maxf(float(item.get("w", 200.0)), 24.0)
			var bar_height := maxf(float(item.get("h", 10.0)), 52.0)
			return Rect2(center - Vector2(bar_width * 0.5, bar_height * 0.5), Vector2(bar_width, bar_height))
		"ring":
			var ring_radius := float(item.get("r", 32.0))
			var ring_thickness := float(item.get("t", 8.0))
			var ring_side := (ring_radius + ring_thickness * 0.5) * 2.0 + 16.0
			return Rect2(center - Vector2(ring_side * 0.5, ring_side * 0.5), Vector2(ring_side, ring_side))
		"image":
			var image_side := maxf(float(item.get("size", 48.0)), 56.0) + 12.0
			return Rect2(center - Vector2(image_side * 0.5, image_side * 0.5), Vector2(image_side, image_side))
		_:
			var dot_radius := maxf(float(item.get("size", 12.0)), 28.0) + 6.0
			return Rect2(center - Vector2(dot_radius, dot_radius), Vector2(dot_radius * 2.0, dot_radius * 2.0))


func _on_size_tap_item(item_id: String) -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	_submit_answer(item_id)


func _build_scene_tap() -> void:
	var items: Array = _task.get("items", [])
	if not items.is_empty():
		var grid := GridContainer.new()
		grid.columns = clampi(items.size(), 2, 3)
		grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		grid.add_theme_constant_override("h_separation", 14)
		grid.add_theme_constant_override("v_separation", 14)
		for item in items:
			if not (item is Dictionary):
				continue
			var value := str(item.get("id", item.get("value", "")))
			var label := str(item.get("label", value))
			var texture := _choice_image(item)
			var button := _make_image_button(texture, label)
			button.custom_minimum_size = Vector2(170, 150)
			button.set_meta("value", value)
			button.pressed.connect(_on_scene_item_pressed.bind(value))
			_action_buttons.append(button)
			grid.add_child(button)
		_add_centered(grid)
		return
	var scene_path := str(_task.get("scene_image", "")).strip_edges()
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		_build_choice(_get_choices(), false)
		return
	var texture := load(scene_path) as Texture2D
	var frame := Control.new()
	# Hotspot-Rechtecke sind auf die Bühne 720×400 normiert. Das Bild muss
	# dieselbe Fläche exakt ausfüllen, damit Trefferflächen und Bild deckungsgleich
	# bleiben (nicht zentriert mit Letterbox).
	frame.custom_minimum_size = Vector2(720, 400)
	frame.clip_contents = true
	var background := TextureRect.new()
	background.texture = texture
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(background)
	var hotspots: Array = _task.get("hotspots", [])
	for spot in hotspots:
		if not (spot is Dictionary):
			continue
		var rect: Array = spot.get("rect", [0, 0, 0.1, 0.1])
		if rect.size() < 4:
			continue
		var hit := Button.new()
		hit.text = ""
		hit.focus_mode = Control.FOCUS_ALL
		hit.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		hit.position = Vector2(float(rect[0]) * 720.0, float(rect[1]) * 400.0)
		hit.size = Vector2(float(rect[2]) * 720.0, float(rect[3]) * 400.0)
		hit.tooltip_text = str(spot.get("label", ""))
		var normal := FillTheme.rounded_style(Color(1, 1, 1, 0.04), 14, 0, 0)
		normal.border_color = Color(1, 1, 1, 0.45)
		normal.border_width_left = 2
		normal.border_width_right = 2
		normal.border_width_top = 2
		normal.border_width_bottom = 2
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = Color(1, 1, 1, 0.18)
		hit.add_theme_stylebox_override("normal", normal)
		hit.add_theme_stylebox_override("hover", hover)
		hit.add_theme_stylebox_override("pressed", hover)
		hit.add_theme_stylebox_override("focus", FillTheme.focus_style(14))
		var value := str(spot.get("id", ""))
		hit.pressed.connect(_on_scene_item_pressed.bind(value))
		_action_buttons.append(hit)
		frame.add_child(hit)
	_add_centered(frame)


func _build_wimmel() -> void:
	_wimmel_game = WIMMEL_GAME_SCENE.instantiate() as WimmelGame
	if _wimmel_game == null:
		_build_choice(_get_choices(), false)
		return
	add_child(_wimmel_game)
	_wimmel_game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wimmel_game.z_index = 60
	_wimmel_game.completed.connect(_on_wimmel_completed)
	_wimmel_game.back_requested.connect(_on_wimmel_back_requested)
	_wimmel_game.setup(_task, false, 0, true, false)


func _on_wimmel_completed() -> void:
	progress_tracker.mark(_current_index, true)
	if is_instance_valid(_wimmel_game):
		_wimmel_game.queue_free()
		_wimmel_game = null
	wimmel_completed.emit()


func _on_wimmel_back_requested() -> void:
	_on_back_pressed()


func _on_scene_item_pressed(value: String) -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	_submit_answer(value)


func _build_number_line() -> void:
	var minimum := int(_task.get("min", 0))
	var maximum := int(_task.get("max", 10))
	if maximum <= minimum:
		maximum = minimum + 1
	var box := _new_box(700.0)
	var value_caption := Label.new()
	value_caption.text = "Aktuelle Zahl"
	value_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(value_caption, 14, FillTheme.MUTED, true)
	box.add_child(value_caption)
	_number_line_value_label = Label.new()
	_number_line_value_label.text = str(minimum)
	_number_line_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_number_line_value_label, 44, FillTheme.TEAL_DEEP)
	box.add_child(_number_line_value_label)
	var line := HSlider.new()
	line.min_value = minimum
	line.max_value = maximum
	line.step = 1
	line.value = minimum
	line.custom_minimum_size = Vector2(620, 48)
	line.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	line.accessibility_name = "Zahlenstrahl von %d bis %d" % [minimum, maximum]
	FillTheme.style_slider(line)
	_extra_sliders.append(line)
	box.add_child(line)
	var scale := HBoxContainer.new()
	scale.custom_minimum_size = Vector2(620, 0)
	var span := maximum - minimum
	var divisions := 4 if span % 4 == 0 else (2 if span % 2 == 0 else 1)
	for index in range(divisions + 1):
		var tick_label := Label.new()
		tick_label.text = str(minimum + int(round(float(span) * float(index) / float(divisions))))
		if index == 0:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		elif index == divisions:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		else:
			tick_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tick_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		FillTheme.style_label(tick_label, 18, FillTheme.MUTED, true)
		scale.add_child(tick_label)
	box.add_child(scale)
	_confirm_button = _make_confirm_button()
	var confirm_wrap := CenterContainer.new()
	confirm_wrap.add_child(_confirm_button)
	_action_buttons.append(_confirm_button)
	box.add_child(confirm_wrap)
	line.value_changed.connect(_on_number_line_changed.bind(line))
	_on_number_line_changed(float(minimum), line)
	_add_centered(box)


func _on_number_line_changed(_value: float, line: HSlider) -> void:
	if _input_locked:
		return
	var current := int(round(line.value))
	_selected_value = str(current)
	if _number_line_value_label != null and is_instance_valid(_number_line_value_label):
		_number_line_value_label.text = str(current)
	if _confirm_button != null:
		_confirm_button.disabled = false


func _build_color_choice() -> void:
	var raw_options := _get_choices()
	if raw_options.is_empty():
		_build_choice(raw_options, false)
		return
	var box := _new_box(700.0)
	var spoken_target := _spoken_target()
	if not spoken_target.is_empty():
		var audio_label := _spoken_button_label(spoken_target)
		var audio_button := _make_wide_button(audio_label, FillTheme.TEAL_DEEP, FillTheme.WHITE)
		audio_button.icon = SPEAKER_ICON
		audio_button.accessibility_name = audio_label
		audio_button.add_theme_color_override("icon_normal_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_hover_color", FillTheme.WHITE)
		audio_button.add_theme_color_override("icon_pressed_color", FillTheme.WHITE)
		audio_button.pressed.connect(_play_task_audio)
		_action_buttons.append(audio_button)
		box.add_child(audio_button)
	var grid := GridContainer.new()
	grid.columns = clampi(raw_options.size(), 2, 4)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	box.add_child(grid)
	var swatch_size := Vector2(170, 120) if raw_options.size() <= 4 else Vector2(140, 100)
	for raw in raw_options:
		var value_text := _choice_value(raw).strip_edges()
		var label_text := _choice_label(raw).strip_edges()
		if label_text.is_empty():
			label_text = value_text
		if value_text.is_empty():
			value_text = label_text.to_lower()
		var color := _color_choice_color(raw, label_text)
		var hide_label := false
		if raw is Dictionary:
			hide_label = bool((raw as Dictionary).get("hide_label", true))
		var button := Button.new()
		button.text = "" if hide_label else label_text
		button.custom_minimum_size = swatch_size
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.tooltip_text = label_text
		button.accessibility_name = label_text
		button.set_meta("value", value_text)
		var text_color := _contrast_text_color(color)
		FillTheme.apply_button_skin(button, color, text_color, 22)
		FillTheme.style_button_text(button, 22, text_color)
		var luminance := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
		if luminance > 0.82:
			for state in ["normal", "hover", "pressed"]:
				var style := button.get_theme_stylebox(state) as StyleBoxFlat
				if style != null:
					style.border_color = Color("#C7D4D8")
					style.border_width_left = 2
					style.border_width_right = 2
					style.border_width_top = 2
					style.border_width_bottom = 2
		button.pressed.connect(_on_color_choice_pressed.bind(value_text))
		_action_buttons.append(button)
		grid.add_child(button)
	_add_centered(box)


func _color_choice_color(raw: Variant, label_text: String) -> Color:
	var color_text := _choice_color(raw).strip_edges()
	if not color_text.is_empty() and Color.html_is_valid(color_text):
		return Color.from_string(color_text, Color("#DDE8EB"))
	var key := label_text.to_lower()
	var fallback := {
		"rot": "#E53935", "gelb": "#FDD835", "blau": "#1E88E5",
		"grün": "#43A047", "gruen": "#43A047", "orange": "#F28C00",
		"lila": "#8E44AD", "rosa": "#EC407A", "braun": "#8D6E63",
		"schwarz": "#263238", "weiß": "#FFFFFF", "weiss": "#FFFFFF",
		"türkis": "#1FB6C9", "tuerkis": "#1FB6C9", "grau": "#9E9E9E",
		"red": "#E53935", "yellow": "#FDD835", "blue": "#1E88E5",
		"green": "#43A047", "purple": "#8E44AD", "pink": "#EC407A",
		"brown": "#8D6E63", "black": "#263238", "white": "#FFFFFF",
		"grey": "#9E9E9E", "gray": "#9E9E9E",
	}
	if fallback.has(key):
		return Color.from_string(str(fallback[key]), Color("#DDE8EB"))
	if Color.html_is_valid(label_text):
		return Color.from_string(label_text, Color("#DDE8EB"))
	return Color("#DDE8EB")


func _on_color_choice_pressed(value: String) -> void:
	if _input_locked:
		return
	SFXManager.play_click()
	_submit_answer(value)


func _clear_box(box: Container) -> void:
	for child in box.get_children():
		box.remove_child(child)
		child.queue_free()


func _build_story() -> void:
	_story_cards.clear()
	_story_order.clear()
	_story_answers.clear()
	_story_choice_rows.clear()
	_story_questions = _task.get("questions", [])
	if not (_story_questions is Array):
		_story_questions = []
	var cards: Array = _task.get("cards", [])
	if cards.size() < 2:
		return
	var box := _new_box(620.0)
	_story_box = box
	var intro := Label.new()
	intro.text = "Tippe die Bilder in der richtigen Reihenfolge an."
	intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(intro, 18, FillTheme.MUTED, true)
	box.add_child(intro)
	var grid := GridContainer.new()
	grid.columns = clampi(cards.size(), 2, 3)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	box.add_child(grid)
	var order := range(cards.size())
	order.shuffle()
	for card_index in order:
		var card: Dictionary = cards[card_index]
		var value := str(card.get("value", card.get("label", "")))
		var label := str(card.get("label", value))
		var texture := _choice_image(card)
		var button := _make_tile_button(value, label, texture, Vector2(180, 130))
		button.add_theme_font_size_override("font_size", 18)
		var badge := Label.new()
		badge.position = Vector2(8, 4)
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_title(badge, 20, FillTheme.TEAL_DEEP)
		button.add_child(badge)
		# _story_cards is filled in shuffled display order. Press handlers and
		# the order list must use that same index, not the original card index.
		var story_index := _story_cards.size()
		button.pressed.connect(_on_story_card_pressed.bind(story_index))
		_action_buttons.append(button)
		grid.add_child(button)
		_story_cards.append({"value": value, "label": label, "button": button, "badge": badge})
	var next_button := Button.new()
	next_button.text = "Weiter"
	next_button.custom_minimum_size = Vector2(210, 52)
	next_button.focus_mode = Control.FOCUS_ALL
	next_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(next_button, FillTheme.SUCCESS, FillTheme.WHITE, 20)
	FillTheme.style_button_text(next_button, 20, FillTheme.WHITE)
	next_button.disabled = true
	next_button.add_theme_color_override("font_disabled_color", FillTheme.MUTED)
	next_button.pressed.connect(_story_show_questions)
	_action_buttons.append(next_button)
	var next_wrap := CenterContainer.new()
	next_wrap.add_child(next_button)
	box.add_child(next_wrap)
	_story_phase = 0
	_add_centered(box)


func _on_story_card_pressed(card_index: int) -> void:
	if _input_locked or _story_phase != 0:
		return
	if _story_order.has(card_index):
		_story_order.erase(card_index)
	else:
		_story_order.append(card_index)
	SFXManager.play_click()
	_update_story_cards()


func _update_story_cards() -> void:
	var next_enabled := _story_order.size() == _story_cards.size()
	for index in _story_cards.size():
		var card: Dictionary = _story_cards[index]
		var position := _story_order.find(index)
		var badge := card.get("badge") as Label
		badge.text = str(position + 1) if position >= 0 else ""
		_highlight_tile(card.get("button") as Button, position >= 0)
	for button in _action_buttons:
		if is_instance_valid(button) and button.text == "Weiter":
			button.disabled = not next_enabled


func _story_show_questions() -> void:
	if _input_locked or _story_phase != 0 or _story_order.size() != _story_cards.size():
		return
	_story_phase = 1
	_clear_box(_story_box)
	var order_values: Array[String] = []
	for index in _story_order:
		order_values.append(str(_story_cards[index].get("value", "")))
	_story_answers.clear()
	for _index in _story_questions.size():
		_story_answers.append("")
	if _story_questions.is_empty():
		_submit_answer(">".join(order_values) + "|")
		return
	var scroller := VBoxContainer.new()
	scroller.add_theme_constant_override("separation", 10)
	for q_index in _story_questions.size():
		var question: Dictionary = _story_questions[q_index]
		var panel := PanelContainer.new()
		panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4F8F9"), 16, 12, 8))
		var content := VBoxContainer.new()
		content.add_theme_constant_override("separation", 6)
		panel.add_child(content)
		var prompt := Label.new()
		prompt.text = str(question.get("prompt", ""))
		prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		FillTheme.style_label(prompt, 17, FillTheme.INK, true)
		content.add_child(prompt)
		var buttons_row := HFlowContainer.new()
		buttons_row.add_theme_constant_override("h_separation", 8)
		buttons_row.add_theme_constant_override("v_separation", 6)
		content.add_child(buttons_row)
		var row_buttons: Array[Button] = []
		for choice in question.get("choices", []):
			var value := _choice_value(choice)
			var label := _choice_label(choice)
			var choice_button := _make_tile_button(value, label, _choice_image(choice), Vector2(150, 44))
			choice_button.add_theme_font_size_override("font_size", 15)
			choice_button.pressed.connect(_on_story_choice.bind(q_index, value, label))
			_action_buttons.append(choice_button)
			buttons_row.add_child(choice_button)
			row_buttons.append(choice_button)
		_story_choice_rows.append({"index": q_index, "answer": str(question.get("answer", "")), "buttons": row_buttons})
		scroller.add_child(panel)
	_story_box.add_child(scroller)
	_confirm_button = _make_confirm_button()
	_confirm_button.pressed.disconnect(_on_confirm_pressed)
	_confirm_button.pressed.connect(_on_story_submit)
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	_story_box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_story_answers.resize(_story_questions.size())
	_refresh_story_choices()


func _on_story_choice(question_index: int, value: String, label: String) -> void:
	if _input_locked or question_index < 0 or question_index >= _story_answers.size():
		return
	_story_answers[question_index] = value
	TTSManager.speak(label, _choice_language())
	SFXManager.play_click()
	_refresh_story_choices()


func _refresh_story_choices() -> void:
	var complete := _story_answers.size() > 0
	for row in _story_choice_rows:
		var index := int(row.get("index", -1))
		var selected := "" if index < 0 or index >= _story_answers.size() else _story_answers[index]
		for button in row.get("buttons", []):
			var value := str(button.get_meta("tile_value", ""))
			_highlight_tile(button as Button, value == selected)
		if selected.is_empty():
			complete = false
	if _confirm_button != null:
		_confirm_button.disabled = not complete


func _on_story_submit() -> void:
	if _input_locked:
		return
	var order_values: Array[String] = []
	for index in _story_order:
		order_values.append(str(_story_cards[index].get("value", "")))
	var answer := ">".join(order_values) + "|" + ">".join(_story_answers)
	_submit_answer(answer)


func _build_spot_error() -> void:
	_spot_selected = -1
	_spot_fix = ""
	var tokens: Array = _task.get("tokens", [])
	var fixes: Array = _task.get("fix_choices", [])
	if tokens.is_empty() or fixes.is_empty():
		return
	var box := _new_box(840.0)
	var token_flow := HFlowContainer.new()
	token_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	token_flow.add_theme_constant_override("h_separation", 6)
	token_flow.add_theme_constant_override("v_separation", 6)
	box.add_child(token_flow)
	for index in tokens.size():
		var token := str(tokens[index])
		var button := Button.new()
		button.text = token
		button.custom_minimum_size = Vector2(maxf(54.0, minf(210.0, token.length() * 14.0 + 26.0)), 46)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 14)
		FillTheme.style_button_text(button, 18, FillTheme.INK)
		button.set_meta("spot_token_index", index)
		button.pressed.connect(_on_spot_token_pressed.bind(index))
		_action_buttons.append(button)
		token_flow.add_child(button)
	var fix_label := Label.new()
	fix_label.text = "Was muss dort stehen?"
	FillTheme.style_label(fix_label, 16, FillTheme.MUTED, true)
	box.add_child(fix_label)
	var fix_flow := HFlowContainer.new()
	fix_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	fix_flow.add_theme_constant_override("h_separation", 8)
	for choice in fixes:
		var value := _choice_value(choice)
		var label := _choice_label(choice)
		var fix_button := _make_tile_button(value, label, _choice_image(choice), Vector2(150, 46))
		fix_button.add_theme_font_size_override("font_size", 16)
		fix_button.pressed.connect(_on_spot_fix_pressed.bind(value))
		_action_buttons.append(fix_button)
		fix_flow.add_child(fix_button)
	box.add_child(fix_flow)
	_confirm_button = _make_confirm_button()
	_confirm_button.disabled = true
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_add_centered(box)


func _on_spot_token_pressed(index: int) -> void:
	if _input_locked:
		return
	_spot_selected = index
	SFXManager.play_click()
	for button in _action_buttons:
		if not is_instance_valid(button) or not button.has_meta("spot_token_index"):
			continue
		var token_index := int(button.get_meta("spot_token_index", -1))
		if token_index >= 0:
			_highlight_tile(button as Button, token_index == index)
	_update_spot_ready()


func _on_spot_fix_pressed(value: String) -> void:
	if _input_locked:
		return
	_spot_fix = value
	SFXManager.play_click()
	for button in _action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			_highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	_update_spot_ready()


func _update_spot_ready() -> void:
	var ready := _spot_selected >= 0 and not _spot_fix.is_empty()
	_selected_value = "%d:%s" % [_spot_selected, _spot_fix] if ready else ""
	if _confirm_button != null:
		_confirm_button.disabled = not ready


func _build_balance() -> void:
	_balance_sum = 0
	_balance_placed.clear()
	var left := int(_task.get("left", 10))
	var weights: Array = _task.get("weights", [])
	if weights.is_empty():
		return
	var box := _new_box(620.0)
	var scale_row := HBoxContainer.new()
	scale_row.alignment = BoxContainer.ALIGNMENT_CENTER
	scale_row.add_theme_constant_override("separation", 18)
	box.add_child(scale_row)
	var left_panel := PanelContainer.new()
	left_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 20, 20, 12))
	var left_box := VBoxContainer.new()
	var left_title := Label.new()
	left_title.text = "Waage links"
	FillTheme.style_label(left_title, 15, FillTheme.MUTED, true)
	var left_value := Label.new()
	left_value.text = str(left)
	FillTheme.style_title(left_value, 42, FillTheme.TEAL_DEEP)
	left_box.add_child(left_title)
	left_box.add_child(left_value)
	left_panel.add_child(left_box)
	scale_row.add_child(left_panel)
	var equals := Label.new()
	equals.text = "="
	FillTheme.style_title(equals, 44, FillTheme.MUTED)
	scale_row.add_child(equals)
	var right_panel := PanelContainer.new()
	right_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#FFF7D6"), 20, 20, 12))
	var right_box := VBoxContainer.new()
	var right_title := Label.new()
	right_title.text = "Waage rechts"
	FillTheme.style_label(right_title, 15, FillTheme.MUTED, true)
	_balance_sum_label = Label.new()
	_balance_sum_label.text = "0"
	FillTheme.style_title(_balance_sum_label, 42, FillTheme.TEAL_DEEP)
	right_box.add_child(right_title)
	right_box.add_child(_balance_sum_label)
	_balance_flow = HFlowContainer.new()
	_balance_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	right_box.add_child(_balance_flow)
	right_panel.add_child(right_box)
	scale_row.add_child(right_panel)
	var tray := HFlowContainer.new()
	tray.alignment = FlowContainer.ALIGNMENT_CENTER
	tray.add_theme_constant_override("h_separation", 8)
	tray.add_theme_constant_override("v_separation", 8)
	box.add_child(tray)
	for weight in weights:
		var value := int(weight)
		if value <= 0:
			continue
		var button := _make_tile_button(str(value), str(value), null, Vector2(86, 50))
		button.pressed.connect(_on_balance_weight_pressed.bind(value))
		_action_buttons.append(button)
		tray.add_child(button)
	_confirm_button = _make_confirm_button()
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_add_centered(box)


func _on_balance_weight_pressed(value: int) -> void:
	if _input_locked:
		return
	_balance_sum += value
	var chip := Button.new()
	chip.text = str(value)
	chip.custom_minimum_size = Vector2(54, 38)
	chip.focus_mode = Control.FOCUS_ALL
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(chip, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(chip, 15, FillTheme.INK)
	chip.pressed.connect(_on_balance_chip_pressed.bind(chip))
	_action_buttons.append(chip)
	_balance_flow.add_child(chip)
	_balance_placed.append({"value": value, "button": chip})
	_balance_sum_label.text = str(_balance_sum)
	_selected_value = str(_balance_sum)
	_update_balance_confirm()
	SFXManager.play_click()


func _on_balance_chip_pressed(chip: Button) -> void:
	if _input_locked:
		return
	var index := -1
	for i in _balance_placed.size():
		if _balance_placed[i].get("button") == chip:
			index = i
			break
	if index < 0:
		return
	var entry: Dictionary = _balance_placed[index]
	var button := entry.get("button") as Button
	if is_instance_valid(button):
		button.queue_free()
	_balance_sum -= int(entry.get("value", 0))
	_balance_placed.remove_at(index)
	_balance_sum_label.text = str(_balance_sum)
	_selected_value = str(_balance_sum) if _balance_sum > 0 else ""
	_update_balance_confirm()
	SFXManager.play_click()


func _update_balance_confirm() -> void:
	if _confirm_button != null:
		_confirm_button.disabled = _balance_sum <= 0


func _on_balance_submit() -> void:
	if _balance_sum <= 0:
		return
	_submit_answer(str(_balance_sum))


func _build_bar_model() -> void:
	_bar_selected = ""
	var parts: Array = _task.get("parts", [])
	var total := int(_task.get("total", 0))
	var unknown := int(_task.get("unknown", -1))
	if parts.is_empty() or total <= 0:
		return
	var box := _new_box(620.0)
	var total_label := Label.new()
	total_label.text = "Ganzes: %d" % total
	FillTheme.style_label(total_label, 18, FillTheme.MUTED, true)
	box.add_child(total_label)
	var bar := HBoxContainer.new()
	bar.custom_minimum_size = Vector2(620, 74)
	bar.add_theme_constant_override("separation", 4)
	box.add_child(bar)
	for index in parts.size():
		var part := int(parts[index])
		var segment := PanelContainer.new()
		segment.custom_minimum_size = Vector2(maxf(44.0, 620.0 * float(part) / float(total)), 74)
		var color := Color("#E6F8F8") if index != unknown else Color("#FFF7D6")
		segment.add_theme_stylebox_override("panel", FillTheme.rounded_style(color, 12, 8, 8))
		var label := Label.new()
		label.text = "?" if index == unknown else str(part)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		FillTheme.style_title(label, 24, FillTheme.TEAL_DEEP)
		segment.add_child(label)
		bar.add_child(segment)
	var choices: Array = _task.get("choices", [])
	if choices.is_empty():
		return
	var flow := HFlowContainer.new()
	flow.alignment = FlowContainer.ALIGNMENT_CENTER
	flow.add_theme_constant_override("h_separation", 10)
	box.add_child(flow)
	for choice in choices:
		var value := _choice_value(choice)
		var label := _choice_label(choice)
		var button := _make_tile_button(value, label, null, Vector2(110, 48))
		button.pressed.connect(_on_bar_choice_pressed.bind(value))
		_action_buttons.append(button)
		flow.add_child(button)
	_confirm_button = _make_confirm_button()
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_add_centered(box)


func _on_bar_choice_pressed(value: String) -> void:
	if _input_locked:
		return
	_bar_selected = value
	_selected_value = value
	SFXManager.play_click()
	for button in _action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			_highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	if _confirm_button != null:
		_confirm_button.disabled = false


func _build_clock_set() -> void:
	var box := _new_box(700.0)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	box.add_child(row)
	_clock_face = ClockFace.new()
	_clock_face.custom_minimum_size = Vector2(280, 280)
	_clock_face.set_show_24h(true)
	_clock_face.set_time(12, 0)
	row.add_child(_clock_face)
	var controls := VBoxContainer.new()
	controls.add_theme_constant_override("separation", 10)
	controls.custom_minimum_size = Vector2(320, 0)
	row.add_child(controls)
	_clock_hour_label = Label.new()
	_clock_hour_label.text = "Stunde: 12"
	FillTheme.style_label(_clock_hour_label, 16, FillTheme.MUTED, true)
	controls.add_child(_clock_hour_label)
	_clock_hour_slider = HSlider.new()
	_clock_hour_slider.min_value = 0
	_clock_hour_slider.max_value = 23
	_clock_hour_slider.step = 1
	_clock_hour_slider.value = 12
	_clock_hour_slider.custom_minimum_size = Vector2(300, 40)
	_clock_hour_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_clock_hour_slider.accessibility_name = "Stunde (0 bis 23)"
	FillTheme.style_slider(_clock_hour_slider)
	_extra_sliders.append(_clock_hour_slider)
	controls.add_child(_clock_hour_slider)
	_clock_minute_label = Label.new()
	_clock_minute_label.text = "Minute: 00"
	FillTheme.style_label(_clock_minute_label, 16, FillTheme.MUTED, true)
	controls.add_child(_clock_minute_label)
	_clock_minute_slider = HSlider.new()
	_clock_minute_slider.min_value = 0
	_clock_minute_slider.max_value = 55
	_clock_minute_slider.step = 5
	_clock_minute_slider.value = 0
	_clock_minute_slider.custom_minimum_size = Vector2(300, 40)
	_clock_minute_slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_clock_minute_slider.accessibility_name = "Minute (5er-Schritte)"
	FillTheme.style_slider(_clock_minute_slider)
	_extra_sliders.append(_clock_minute_slider)
	controls.add_child(_clock_minute_slider)
	_clock_hour_slider.value_changed.connect(_update_clock_face)
	_clock_minute_slider.value_changed.connect(_update_clock_face)
	_confirm_button = _make_confirm_button()
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_update_clock_face(0.0)
	_add_centered(box)


func _update_clock_face(_value: float) -> void:
	if _clock_face == null:
		return
	var hour := int(round(_clock_hour_slider.value))
	var minute := int(round(_clock_minute_slider.value))
	_clock_face.set_time(hour, minute)
	if _clock_hour_label != null:
		_clock_hour_label.text = "Stunde: %02d" % hour
	if _clock_minute_label != null:
		_clock_minute_label.text = "Minute: %02d" % minute
	_selected_value = "%02d:%02d" % [hour, minute]
	if _confirm_button != null:
		_confirm_button.disabled = false


func _build_money_pay() -> void:
	_money_paid = 0
	_money_placed.clear()
	_show_money_total = bool(_task.get("show_paid_total", true))
	var price := int(_task.get("price_cents", 0))
	var coins: Array = _task.get("coins", [])
	if price <= 0 or coins.is_empty():
		return
	var box := _new_box(700.0)
	var price_label := Label.new()
	price_label.text = "Preis: %s" % _format_cents(price)
	price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(price_label, 26, FillTheme.TEAL_DEEP)
	box.add_child(price_label)
	var paid_panel := PanelContainer.new()
	paid_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F4F8F9"), 16, 14, 10))
	var paid_box := VBoxContainer.new()
	_money_label = Label.new()
	_money_label.text = "Bezahlt: 0 €" if _show_money_total else "Gelegte Münzen"
	_money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(_money_label, 18, FillTheme.INK, true)
	paid_box.add_child(_money_label)
	_money_flow = HFlowContainer.new()
	_money_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	paid_box.add_child(_money_flow)
	paid_panel.add_child(paid_box)
	box.add_child(paid_panel)
	var coin_flow := HFlowContainer.new()
	coin_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	coin_flow.add_theme_constant_override("h_separation", 8)
	box.add_child(coin_flow)
	for coin in coins:
		var value := int(coin)
		if value <= 0:
			continue
		var button := _make_tile_button(str(value), _format_cents(value), null, Vector2(100, 52))
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(_on_money_coin_pressed.bind(value))
		_action_buttons.append(button)
		coin_flow.add_child(button)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var reset_button := Button.new()
	reset_button.text = "Zurücksetzen"
	reset_button.custom_minimum_size = Vector2(180, 50)
	reset_button.focus_mode = Control.FOCUS_ALL
	reset_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(reset_button, Color("#E4E9EC"), FillTheme.INK, 16)
	FillTheme.style_button_text(reset_button, 16, FillTheme.INK)
	reset_button.pressed.connect(_reset_money_paid)
	_confirm_button = _make_confirm_button()
	actions.add_child(reset_button)
	actions.add_child(_confirm_button)
	_action_buttons.append(reset_button)
	_action_buttons.append(_confirm_button)
	box.add_child(actions)
	_add_centered(box)


func _on_money_coin_pressed(value: int) -> void:
	if _input_locked:
		return
	_money_paid += value
	var chip := Button.new()
	chip.text = _format_cents(value)
	chip.custom_minimum_size = Vector2(76, 38)
	chip.focus_mode = Control.FOCUS_ALL
	chip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(chip, FillTheme.WHITE, FillTheme.INK, 10)
	FillTheme.style_button_text(chip, 13, FillTheme.INK)
	chip.pressed.connect(_on_money_chip_pressed.bind(chip))
	_action_buttons.append(chip)
	_money_flow.add_child(chip)
	_money_placed.append({"value": value, "button": chip})
	_update_money_label()
	_selected_value = str(_money_paid)
	_update_money_confirm()
	SFXManager.play_coin()


func _on_money_chip_pressed(chip: Button) -> void:
	if _input_locked:
		return
	var index := -1
	for i in _money_placed.size():
		if _money_placed[i].get("button") == chip:
			index = i
			break
	if index < 0:
		return
	var entry: Dictionary = _money_placed[index]
	var button := entry.get("button") as Button
	if is_instance_valid(button):
		button.queue_free()
	_money_paid -= int(entry.get("value", 0))
	_money_placed.remove_at(index)
	_update_money_label()
	_selected_value = str(_money_paid) if _money_paid > 0 else ""
	_update_money_confirm()
	SFXManager.play_click()


func _reset_money_paid() -> void:
	if _input_locked:
		return
	for entry in _money_placed:
		var button := entry.get("button") as Button
		if is_instance_valid(button):
			button.queue_free()
	_money_placed.clear()
	_money_paid = 0
	_update_money_label()
	_selected_value = ""
	_update_money_confirm()
	SFXManager.play_click()


func _update_money_confirm() -> void:
	if _confirm_button != null:
		_confirm_button.disabled = _money_paid <= 0


func _update_money_label() -> void:
	if _money_label == null:
		return
	if _show_money_total:
		_money_label.text = "Bezahlt: %s" % _format_cents(_money_paid)
	else:
		_money_label.text = "Gelegte Münzen"


func _format_cents(cents: int) -> String:
	if cents % 100 == 0:
		return "%d €" % (cents / 100)
	return "%d,%02d €" % [cents / 100, cents % 100]


func _build_trace() -> void:
	_trace_canvas = null
	var glyph := str(_task.get("glyph", "")).strip_edges()
	var waypoints: Array = _task.get("waypoints", [])
	if glyph.is_empty():
		return
	var box := _new_box(520.0)
	var frame := Control.new()
	frame.custom_minimum_size = Vector2(320, 320)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var guide := Label.new()
	guide.text = glyph
	guide.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(guide, 210, Color("#DDE8EB"))
	frame.add_child(guide)
	var canvas := TraceCanvas.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.setup(waypoints, float(_task.get("trace_tolerance", 0.22)))
	frame.add_child(canvas)
	_trace_canvas = canvas
	var trace_panel := PanelContainer.new()
	var trace_style := FillTheme.rounded_style(Color("#FFFFFF"), 22, 12, 12)
	trace_style.border_color = Color("#D3DDE2")
	trace_style.border_width_left = 2
	trace_style.border_width_right = 2
	trace_style.border_width_top = 2
	trace_style.border_width_bottom = 2
	trace_panel.add_theme_stylebox_override("panel", trace_style)
	trace_panel.add_child(frame)
	box.add_child(trace_panel)
	_trace_status = Label.new()
	_trace_status.text = "Zeichne über die graue Linie – du musst nicht perfekt sein."
	_trace_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_trace_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_trace_status.custom_minimum_size = Vector2(500, 0)
	FillTheme.style_label(_trace_status, 15, FillTheme.MUTED, false)
	box.add_child(_trace_status)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_CENTER
	actions.add_theme_constant_override("separation", 10)
	var clear_button := Button.new()
	clear_button.text = "Löschen"
	clear_button.custom_minimum_size = Vector2(160, 50)
	clear_button.focus_mode = Control.FOCUS_ALL
	clear_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(clear_button, Color("#E4E9EC"), FillTheme.INK, 16)
	FillTheme.style_button_text(clear_button, 16, FillTheme.INK)
	clear_button.pressed.connect(_on_trace_clear)
	var done_button := Button.new()
	done_button.text = "Fertig"
	done_button.custom_minimum_size = Vector2(160, 50)
	done_button.focus_mode = Control.FOCUS_ALL
	done_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(done_button, FillTheme.SUCCESS, FillTheme.WHITE, 16)
	FillTheme.style_button_text(done_button, 16, FillTheme.WHITE)
	done_button.pressed.connect(_on_trace_done)
	actions.add_child(clear_button)
	actions.add_child(done_button)
	_action_buttons.append(clear_button)
	_action_buttons.append(done_button)
	box.add_child(actions)
	_add_centered(box)


func _on_trace_clear() -> void:
	if _input_locked or _trace_canvas == null:
		return
	_trace_canvas.clear_strokes()
	if _trace_status != null:
		_trace_status.text = "Zeichne über die graue Linie – du musst nicht perfekt sein."
	SFXManager.play_click()


func _on_trace_done() -> void:
	if _input_locked or _trace_canvas == null:
		return
	var glyph := str(_task.get("glyph", ""))
	var coverage := _trace_canvas.coverage()
	var threshold := clampf(float(_task.get("min_coverage", 0.45)), 0.35, 0.6)
	if _trace_canvas.has_ink() and coverage >= threshold:
		_submit_answer(glyph)
		return
	SFXManager.play_error()
	if _trace_status != null:
		_trace_status.text = "Fast! Spure die graue Linie noch etwas weiter nach."
		_trace_status.add_theme_color_override("font_color", FillTheme.ORANGE)


func _build_tap_rhythm() -> void:
	_rhythm_count = 0
	_rhythm_target = int(_task.get("taps", 1))
	var box := _new_box(560.0)
	var dots := HBoxContainer.new()
	dots.alignment = BoxContainer.ALIGNMENT_CENTER
	dots.add_theme_constant_override("separation", 10)
	dots.custom_minimum_size = Vector2(0, 46)
	box.add_child(dots)
	var tap_button := Button.new()
	tap_button.text = "Klopfen"
	tap_button.custom_minimum_size = Vector2(280, 120)
	tap_button.focus_mode = Control.FOCUS_ALL
	tap_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(tap_button, FillTheme.TEAL, FillTheme.WHITE, 28)
	FillTheme.style_button_text(tap_button, 30, FillTheme.WHITE)
	tap_button.pressed.connect(_on_rhythm_tap.bind(dots))
	_action_buttons.append(tap_button)
	var wrap := CenterContainer.new()
	wrap.add_child(tap_button)
	box.add_child(wrap)
	_rhythm_timer = Timer.new()
	_rhythm_timer.one_shot = true
	_rhythm_timer.wait_time = 1.2
	_rhythm_timer.timeout.connect(_finish_rhythm)
	box.add_child(_rhythm_timer)
	_add_centered(box)


func _on_rhythm_tap(dots: HBoxContainer) -> void:
	if _input_locked:
		return
	_rhythm_count += 1
	SFXManager.play_click()
	var dot := PanelContainer.new()
	dot.custom_minimum_size = Vector2(34, 34)
	dot.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL, 17, 0, 0))
	dots.add_child(dot)
	if _rhythm_timer != null:
		_rhythm_timer.start()


func _finish_rhythm() -> void:
	if _input_locked:
		return
	if _rhythm_count == _rhythm_target and _rhythm_target > 0:
		_submit_answer(str(_rhythm_target))
	else:
		SFXManager.play_error()
		_submit_answer("__wrong__")


func _build_experiment() -> void:
	_experiment_predict = ""
	_experiment_explain = ""
	var box := _new_box(700.0)
	_experiment_box = box
	var predict_label := Label.new()
	predict_label.text = "Was vermutest du?"
	FillTheme.style_label(predict_label, 17, FillTheme.MUTED, true)
	box.add_child(predict_label)
	var predict_flow := HFlowContainer.new()
	predict_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	predict_flow.add_theme_constant_override("h_separation", 10)
	box.add_child(predict_flow)
	for choice in _task.get("predict_choices", []):
		var value := _choice_value(choice)
		var label := _choice_label(choice)
		var button := _make_tile_button(value, label, null, Vector2(180, 48))
		button.add_theme_font_size_override("font_size", 16)
		button.pressed.connect(_on_experiment_predict.bind(value))
		_action_buttons.append(button)
		predict_flow.add_child(button)
	var observation := str(_task.get("observation", "")).strip_edges()
	if not observation.is_empty():
		_experiment_observation_label = Label.new()
		_experiment_observation_label.text = "Beobachtung: " + observation
		_experiment_observation_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_experiment_observation_label.visible = false
		FillTheme.style_label(_experiment_observation_label, 17, FillTheme.TEAL_DEEP, true)
		box.add_child(_experiment_observation_label)
	_experiment_explain_host = VBoxContainer.new()
	_experiment_explain_host.add_theme_constant_override("separation", 6)
	_experiment_explain_host.visible = false
	box.add_child(_experiment_explain_host)
	var explain_label := Label.new()
	explain_label.text = "Warum ist das so?"
	FillTheme.style_label(explain_label, 17, FillTheme.MUTED, true)
	_experiment_explain_host.add_child(explain_label)
	var explain_flow := HFlowContainer.new()
	explain_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	explain_flow.add_theme_constant_override("h_separation", 10)
	_experiment_explain_host.add_child(explain_flow)
	for choice in _task.get("explain_choices", []):
		var value := _choice_value(choice)
		var label := _choice_label(choice)
		var button := _make_tile_button(value, label, null, Vector2(210, 48))
		button.add_theme_font_size_override("font_size", 15)
		button.pressed.connect(_on_experiment_explain.bind(value))
		_action_buttons.append(button)
		explain_flow.add_child(button)
	_experiment_confirm = _make_confirm_button()
	_experiment_confirm.pressed.disconnect(_on_confirm_pressed)
	_experiment_confirm.pressed.connect(_on_experiment_submit)
	var wrap := CenterContainer.new()
	wrap.add_child(_experiment_confirm)
	box.add_child(wrap)
	_action_buttons.append(_experiment_confirm)
	_add_centered(box)


func _on_experiment_predict(value: String) -> void:
	if _input_locked:
		return
	_experiment_predict = value
	if _experiment_observation_label != null:
		_experiment_observation_label.visible = true
	if _experiment_explain_host != null:
		_experiment_explain_host.visible = true
	SFXManager.play_click()
	for button in _action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			_highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	_update_experiment_ready()


func _on_experiment_explain(value: String) -> void:
	if _input_locked:
		return
	_experiment_explain = value
	SFXManager.play_click()
	for button in _action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			_highlight_tile(button as Button, str(button.get_meta("tile_value", "")) == value)
	_update_experiment_ready()


func _update_experiment_ready() -> void:
	if _experiment_confirm != null:
		_experiment_confirm.disabled = _experiment_predict.is_empty() or _experiment_explain.is_empty()


func _on_experiment_submit() -> void:
	if _experiment_predict.is_empty() or _experiment_explain.is_empty():
		return
	_submit_answer("%s|%s" % [_experiment_predict, _experiment_explain])


func _build_scenario() -> void:
	_scenario_steps = _task.get("steps", [])
	_scenario_index = 0
	_scenario_answers.clear()
	_scenario_selected = ""
	_scenario_selected_label = ""
	_scenario_choice_buttons.clear()
	if _scenario_steps.is_empty():
		return
	var box := _new_box(620.0)
	_scenario_box = box
	_add_centered(box)
	_show_scenario_step()


func _show_scenario_step() -> void:
	_clear_box(_scenario_box)
	_scenario_selected = ""
	_scenario_selected_label = ""
	_scenario_choice_buttons.clear()
	_scenario_continue = null
	if _scenario_index >= _scenario_steps.size():
		return
	var step: Dictionary = _scenario_steps[_scenario_index]
	var prompt := Label.new()
	prompt.text = str(step.get("prompt", ""))
	prompt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(prompt, 19, FillTheme.INK)
	_scenario_box.add_child(prompt)
	var choices: Array = step.get("choices", [])
	var flow := VBoxContainer.new()
	flow.add_theme_constant_override("separation", 8)
	_scenario_box.add_child(flow)
	for choice in choices:
		var value := _choice_value(choice)
		var label := _choice_label(choice)
		var button := _make_wide_button(label, FillTheme.WHITE, FillTheme.INK)
		button.custom_minimum_size = Vector2(700, 50)
		button.pressed.connect(_on_scenario_choice.bind(value, label, button))
		_action_buttons.append(button)
		_scenario_choice_buttons.append(button)
		flow.add_child(button)
	var continue_wrap := CenterContainer.new()
	_scenario_continue = _make_wide_button(
		"Prüfen" if _scenario_index + 1 >= _scenario_steps.size() else "Weiter",
		FillTheme.TEAL_STRONG,
		FillTheme.WHITE
	)
	_scenario_continue.custom_minimum_size = Vector2(700, 54)
	_scenario_continue.disabled = true
	_scenario_continue.pressed.connect(_on_scenario_continue)
	_action_buttons.append(_scenario_continue)
	continue_wrap.add_child(_scenario_continue)
	_scenario_box.add_child(continue_wrap)
	var counter := Label.new()
	counter.text = "Schritt %d von %d" % [_scenario_index + 1, _scenario_steps.size()]
	FillTheme.style_label(counter, 13, FillTheme.MUTED, false)
	_scenario_box.add_child(counter)


func _on_scenario_choice(value: String, label: String, button: Button) -> void:
	if _input_locked:
		return
	_scenario_selected = value
	_scenario_selected_label = label
	SFXManager.play_click()
	TTSManager.speak(label, _choice_language())
	for choice_button in _scenario_choice_buttons:
		if is_instance_valid(choice_button):
			_highlight_tile(choice_button, choice_button == button)
	if _scenario_continue != null:
		_scenario_continue.disabled = false


func _on_scenario_continue() -> void:
	if _input_locked or _scenario_selected.is_empty():
		return
	SFXManager.play_click()
	_scenario_answers.append(_scenario_selected)
	_scenario_index += 1
	if _scenario_index >= _scenario_steps.size():
		_submit_answer("|".join(_scenario_answers))
		return
	_show_scenario_step()


func _build_source_check() -> void:
	_source_selected.clear()
	var box := _new_box(620.0)
	var claim := Label.new()
	claim.text = "Behauptung: " + str(_task.get("claim", ""))
	claim.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(claim, 19, FillTheme.INK)
	box.add_child(claim)
	var source := Label.new()
	source.text = "Quelle: " + str(_task.get("source", ""))
	source.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(source, 16, FillTheme.MUTED, false)
	box.add_child(source)
	var hint := Label.new()
	hint.text = "Was muss man prüfen? Wähle alle passenden Punkte."
	FillTheme.style_label(hint, 16, FillTheme.MUTED, true)
	box.add_child(hint)
	var flow := VBoxContainer.new()
	flow.add_theme_constant_override("separation", 8)
	box.add_child(flow)
	for criterion in _task.get("criteria", []):
		var value := str((criterion as Dictionary).get("id", ""))
		var label := str((criterion as Dictionary).get("label", value))
		var button := _make_tile_button(value, label, null, Vector2(600, 46))
		button.toggle_mode = true
		button.pressed.connect(_on_source_toggle.bind(value))
		_action_buttons.append(button)
		flow.add_child(button)
	_confirm_button = _make_confirm_button()
	var wrap := CenterContainer.new()
	wrap.add_child(_confirm_button)
	box.add_child(wrap)
	_action_buttons.append(_confirm_button)
	_add_centered(box)


func _on_source_toggle(value: String) -> void:
	if _input_locked:
		return
	if _source_selected.has(value):
		_source_selected.erase(value)
	else:
		_source_selected.append(value)
	SFXManager.play_click()
	for button in _action_buttons:
		if is_instance_valid(button) and button.has_meta("tile_value"):
			var selected := _source_selected.has(str(button.get_meta("tile_value", "")))
			_highlight_tile(button as Button, selected)
	if _confirm_button != null:
		_confirm_button.disabled = _source_selected.is_empty()
	var sorted_selection := _source_selected.duplicate()
	sorted_selection.sort()
	_selected_value = "|".join(sorted_selection)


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
	FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(button, 22, FillTheme.WHITE)
	button.add_theme_stylebox_override("disabled", FillTheme.rounded_style(Color("#DDE8EB"), 18, 18, 12))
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
					style.border_color = FillTheme.TEAL_DEEP if selected else Color("#D3DDE2")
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
				style.border_color = FillTheme.TEAL_DEEP if selected else Color("#D3DDE2")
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
	_hint_button.tooltip_text = "Tipp anhören"
	_hint_button.custom_minimum_size = Vector2(0, 48)
	_hint_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hint_button.focus_mode = Control.FOCUS_ALL
	_hint_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_hint_button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(_hint_button, 17, FillTheme.TEAL_DEEP)
	_hint_button.pressed.connect(_on_hint_pressed)
	_hint_button.visible = true
	actions_column.add_child(_hint_button)


func _task_has_scratchpad() -> bool:
	var value: Variant = _task.get("scratchpad", false)
	return typeof(value) == TYPE_BOOL and bool(value)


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
	FillTheme.apply_button_skin(button, Color("#DDF4F7"), FillTheme.TEAL_DEEP, 16)
	FillTheme.style_button_text(button, 17, FillTheme.TEAL_DEEP)


func _encouragement(task_type: String) -> String:
	match task_type:
		"dictation", "keyboard":
			return "Hör gut zu!"
		"audio", "scene_tap":
			return "Hör genau hin!"
		"learn_quiz":
			return "Lies erst die Merksätze."
		"choice", "visual_choice", "color_choice", "drag", "drag_count", "order", "memory", "match_pairs", "sort_bins", "size_tap":
			return "Schau genau hin!"
		"story":
			return "Bring die Bilder in Ordnung."
		"place_parts":
			return "Ordne die Teile!"
		"puzzle":
			return "Knoble weiter!"
		_:
			return "Du schaffst das!"


func _build_goal_dots() -> void:
	if goal_dots == null:
		return
	for child in goal_dots.get_children():
		child.queue_free()
	var target := SaveManager.get_daily_goal()
	for index in target:
		var dot := PanelContainer.new()
		dot.custom_minimum_size = Vector2(18, 18)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		goal_dots.add_child(dot)


func _refresh_goal() -> void:
	if goal_label == null or goal_dots == null:
		return
	var stats := SaveManager.get_daily_stats()
	var target := SaveManager.get_daily_goal()
	var done := mini(int(stats.get("questions", 0)), target)
	goal_label.text = "Dein Übungsziel: %d von %d Aufgaben" % [done, target]
	var dots := goal_dots.get_children()
	for index in dots.size():
		var dot := dots[index] as PanelContainer
		if dot == null:
			continue
		var filled := index < done
		var style := FillTheme.rounded_style(FillTheme.TEAL_STRONG if filled else Color("#F7FBFC"), 9, 0, 0)
		style.border_color = FillTheme.TEAL_STRONG if filled else Color("#9CC9CF")
		style.border_width_left = 0 if filled else 2
		style.border_width_right = 0 if filled else 2
		style.border_width_top = 0 if filled else 2
		style.border_width_bottom = 0 if filled else 2
		dot.add_theme_stylebox_override("panel", style)


func _sync_input_host_height() -> void:
	if input_host == null or input_scroll == null:
		return
	var card := get_node_or_null("Main/HBox/TaskColumn/TaskCard") as PanelContainer
	var main := get_node_or_null("Main") as MarginContainer
	if card == null or main == null:
		return
	var style := card.get_theme_stylebox("panel") as StyleBoxFlat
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
	FillTheme.apply_button_skin(button, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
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


func _pulse_speech_bubble() -> void:
	if _speech_bubble_panel == null:
		return
	_speech_bubble_panel.pivot_offset = _speech_bubble_panel.size * 0.5
	var tween := create_tween()
	tween.tween_property(_speech_bubble_panel, "scale", Vector2(1.04, 1.04), 0.1)
	tween.tween_property(_speech_bubble_panel, "scale", Vector2.ONE, 0.16)


func _hint_matches(prompt: String, word: String) -> bool:
	var needle := str(word).to_lower()
	if needle.contains(" ") or needle.contains("-") or needle.contains("/") or needle.contains(","):
		return prompt.contains(needle)
	var padded := " " + prompt + " "
	for separator in [".", ",", "?", "!", ":", ";", "(", ")", "\"", "„", "“", "’", "'", "/", "-"]:
		padded = padded.replace(separator, " ")
	return padded.contains(" " + needle + " ")


func _specific_grammar_hint() -> String:
	if str(_subject.get("id", "")) != "fill_deutsch":
		return ""
	var prompt := str(_task.get("prompt", "")).to_lower()
	for entry in GRAMMAR_HINTS:
		for word in entry.get("words", []):
			if _hint_matches(prompt, str(word)):
				return str(entry.get("hint", ""))
	return ""


func _hint_text() -> String:
	var grammar := _specific_grammar_hint()
	if not grammar.is_empty():
		return grammar
	var existing := str(_task.get("hint", "")).strip_edges()
	if not existing.is_empty() and not _hint_reveals_answer(existing):
		return existing
	return _generated_hint()


func _hint_reveals_answer(hint: String) -> bool:
	var answer := str(_task.get("answer", "")).strip_edges()
	if answer.is_empty():
		return false
	var normalized_hint := hint.to_lower()
	for raw_part in answer.split("|", false):
		var part := str(raw_part).strip_edges().to_lower()
		if part.contains(":"):
			part = part.split(":")[-1].strip_edges()
		if part.is_empty():
			continue
		if part.length() >= 2 and normalized_hint.contains(part):
			return true
	return false


func _generated_hint() -> String:
	var task_type := str(_task.get("type", "choice")).to_lower()
	if str(_subject.get("id", "")) == "fill_math":
		var math_hint := _math_hint(str(_task.get("prompt", "")).to_lower())
		if not math_hint.is_empty():
			return math_hint
	match task_type:
		"dictation", "keyboard":
			return "Hör das Wort noch einmal und sprich es langsam in Silben. Schreibe dann Laut für Laut mit."
		"audio":
			if str(_task.get("prompt", "")).to_lower().contains("wort"):
				return "Hör dir das Wort über den Lautsprecher an. Überlege, welches der Wörter du gehört hast."
			return "Hör dir die Aufnahme noch einmal an. Überlege, was du gehört hast, und vergleiche mit den Antworten."
		"scene_tap":
			return "Hör den Satz noch einmal. Suche zuerst das wichtigste Ding im Bild und tippe dann darauf."
		"teach_fill":
			return "Erkläre in deinen Worten, warum deine Antwort stimmt. Ein Beispiel hilft dir dabei."
		"color_choice":
			return "Schau dir die Farbfelder genau an und tippe die gesuchte Farbe an."
		"choice", "visual_choice":
			if not _spoken_target().is_empty():
				return "Hör dir das Wort über den Lautsprecher an. Tippe dann die passende Antwort an."
			if str(_task.get("language", "de")).to_lower().begins_with("en"):
				return "Lies die englische Frage. Überlege, welches Wort du schon kennst, und schließe Antworten aus, die nicht passen."
			return "Lies alle Antworten genau durch. Schließe zuerst die aus, die eindeutig nicht passen."
		"order":
			return "Überlege zuerst, welches Teil an den Anfang gehört. Sortiere dann Schritt für Schritt weiter."
		"drag":
			if not _spoken_target().is_empty():
				return "Hör dir das Wort über den Lautsprecher an. Lies dann die Auswahl und ziehe das passende Wort in das Feld."
			return "Lies die Aufgabe genau. Vergleiche die Auswahl und ziehe die passende Antwort in das Feld."
		"place_parts":
			return "Lege zuerst die großen Teile, dann die kleinen. Antippen geht auch."
		"drag_count":
			return "Zähle die Bilder einzeln ab. Lege genau so viele in den Behälter."
		"puzzle":
			var puzzle_kind := str(_task.get("puzzle_kind", "")).to_lower()
			match puzzle_kind:
				"number_house":
					return "Das Dach ist die Summe der beiden Fenster. Rechne die bekannte Zahl plus die gesuchte."
				"missing_number":
					return "Du kannst rückwärts rechnen: Ziehe die bekannte Zahl vom Ergebnis ab."
				"clock_read":
					return "Der kleine Zeiger zeigt die Stunde, der große die Minuten. Zähle in Fünf-Minuten-Schritten."
				"number_trace":
					return "Fahre langsam und ohne Eile auf der grauen Linie. Du kannst auch neu ansetzen."
				"sound_picture":
					return "Hör dir das Geräusch noch einmal an. Überlege, wozu es gehört, und ziehe das passende Bild in den Rahmen."
			return "Schau dir das Puzzle genau an und probiere Schritt für Schritt."
		"match_pairs", "memory":
			return "Merke dir die Positionen der Karten. Drehe zuerst zwei Karten um, die zusammengehören könnten."
		"sort_bins":
			var labels: Array[String] = []
			for bin_data in _task.get("bins", []):
				if bin_data is Dictionary:
					labels.append(str(bin_data.get("label", "")))
			if labels.is_empty():
				return "Tippe ein Wort an. Überlege, was es bedeutet, und wähle dann den passenden Korb."
			return "Tippe ein Wort an und überlege, ob es eher zu „%s“ gehört." % "“ oder „".join(labels)
		"size_tap":
			match str(_task.get("target", "")).to_lower():
				"smallest":
					return "Vergleiche die Formen. Die kleinste Form hat den kleinsten Umriss."
				"largest":
					return "Vergleiche die Formen. Die größte Form nimmt am meisten Platz ein."
				"thinnest":
					return "Achte nur auf die Dicke, nicht auf die Länge. Die dünnste Form ist am schmalsten."
				"thickest":
					return "Achte nur auf die Dicke, nicht auf die Länge. Die dickste Form ist am breitesten."
			return "Vergleiche die Formen ganz genau."
		"story":
			return "Überlege, welches Bild zuerst passiert. Achte auf kleine Hinweise in den Bildern."
		"spot_error":
			return "Lies langsam. Achte auf Großschreibung, Endungen und die Zeitform."
		"learn_quiz":
			return "Tippe auf „Wissen“ und lies die Merksätze. Suche dann die Antwort, die dazu passt."
		"scenario":
			return "Überlege, was als Nächstes passiert und welche Folgen deine Wahl hat."
		"source_check":
			return "Frage dich: Wer hat das geschrieben? Gibt es Belege? Ist die Quelle aktuell?"
		"experiment":
			return "Überlege zuerst, was du vermutest. Beobachte dann genau und vergleiche mit deiner Vermutung."
		"trace":
			return "Fahre langsam und ohne Eile auf der Linie. Du kannst auch neu ansetzen."
		"tap_rhythm":
			return "Sprich das Wort langsam und klatsche bei jeder Silbe einmal."
		"balance":
			return "Auf beiden Seiten der Waage muss am Ende gleich viel liegen."
		"clock_set":
			return "Der kleine Zeiger zeigt die Stunde, der große die Minuten."
		"money_pay":
			return "Zähle die Münzen und Scheine zusammen. Ein Euro sind 100 Cent."
		"bar_model":
			return "Der ganze Streifen ist die Gesamtzahl. Überlege, welcher Teil gesucht ist."
		"number_line":
			return "Schau, zwischen welchen beiden Markierungen die gesuchte Zahl liegt."
		_:
			return "Lies die Aufgabe noch einmal langsam. Markiere, was du schon weißt, und gehe Schritt für Schritt vor."


func _math_hint(prompt: String) -> String:
	if prompt.contains("einer") or prompt.contains("zehner") or prompt.contains("hunderter") or prompt.contains("tausender"):
		return "Schau genau auf die Stelle der Zahl: Einer stehen ganz rechts, davor kommen Zehner, Hunderter und Tausender."
	if prompt.contains("uhr") or prompt.contains("minuten") or prompt.contains("stunde"):
		return "Der kleine Zeiger zeigt die Stunde, der große die Minuten. Zähle in Fünf-Minuten-Schritten."
	if prompt.contains("waage") or prompt.contains("gleichgewicht"):
		return "Auf beiden Seiten der Waage muss am Ende gleich viel liegen."
	if prompt.contains("zahlenstrahl") or prompt.contains("strahl"):
		return "Schau, zwischen welchen beiden Markierungen die gesuchte Zahl liegt."
	if prompt.contains("streifen") or prompt.contains("bar"):
		return "Der ganze Streifen ist die Gesamtzahl. Überlege, welcher Teil gesucht ist."
	if prompt.contains("€") or prompt.contains("cent") or prompt.contains("geld") or prompt.contains("bezahl"):
		return "Rechne Euro und Cent getrennt. Achte auf die Umrechnung zwischen Euro und Cent."
	if prompt.contains("runde") or prompt.contains("gerundet"):
		return "Schau auf die Ziffer direkt hinter der Stelle, auf die du rundest."
	if prompt.contains("schriftlich"):
		return "Rechne von rechts nach links, Stelle für Stelle. Denke an den Übertrag."
	if prompt.contains("rest"):
		return "Teile so oft wie möglich. Was übrig bleibt, ist der Rest."
	if prompt.contains("meter") or prompt.contains("zentimeter") or prompt.contains("kilometer") or prompt.contains("gramm") or prompt.contains("kilogramm"):
		return "Achte auf die Einheit und wandle in die kleinere Einheit um."
	if prompt.contains("bruch") or prompt.contains("zähler") or prompt.contains("nenner"):
		return "Der Nenner sagt, in wie viele Teile geteilt wird. Der Zähler zählt die Teile."
	if prompt.contains("durchschnitt"):
		return "Zähle alle Werte zusammen und teile durch die Anzahl der Werte."
	if prompt.contains("umfang"):
		return "Addiere alle Seitenlängen der Form."
	if prompt.contains("fläche") or prompt.contains("flächeninhalt"):
		return "Rechne Länge mal Breite."
	if prompt.contains("gerade") or prompt.contains("ungerade"):
		return "Gerade Zahlen lassen sich in zwei gleiche Teile teilen, ungerade nicht."
	if prompt.contains("nachfolger") or prompt.contains("vorgänger") or prompt.contains("kommt nach") or prompt.contains("kommt vor"):
		return "Zähle in Gedanken einen Schritt weiter oder zurück."
	if prompt.contains("größer") or prompt.contains("kleiner") or prompt.contains("vergleiche"):
		return "Vergleiche zuerst die größere Stelle, dann die nächste."
	if prompt.contains("ordne") or prompt.contains("reihenfolge") or prompt.contains("sortiere"):
		return "Vergleiche die Zahlen und ordne sie von klein nach groß."
	if prompt.contains("verdopp") or prompt.contains("halbier"):
		return "Verdoppeln heißt zweimal die Zahl, halbieren heißt in zwei gleiche Teile teilen."
	if prompt.contains("muster") or prompt.contains("setze die reihe fort") or prompt.contains("reihe fort"):
		return "Schau, wie sich die Zahlen von Schritt zu Schritt verändern."
	if prompt.contains("fehlt") or prompt.contains("fehlen"):
		return "Zähle von der bekannten Zahl bis zur Zielzahl."
	if prompt.contains("ecke") or prompt.contains("seite") or prompt.contains("form") or prompt.contains("dreieck") or prompt.contains("quadrat") or prompt.contains("kreis"):
		return "Zähle Ecken und Seiten genau ab. Schau dir die Form Schritt für Schritt an."
	if prompt.contains("geteilt") or prompt.contains(":") or prompt.contains("÷"):
		return "Überlege, wie oft die zweite Zahl in die erste passt. Teilen ist das Gegenteil von Malnehmen."
	if prompt.contains("mal") or prompt.contains("×") or prompt.contains("·"):
		return "Nutze eine Reihe, die du schon sicher kannst, und zähle die Schritte."
	if prompt.contains("minus") or prompt.contains("-"):
		return "Zerlege die Zahl in leichte Teile oder zähle rückwärts. Du kannst auch erst bis zur Zehnerzahl rechnen."
	if prompt.contains("plus") or prompt.contains("+"):
		return "Zerlege die Zahlen in leichte Teile. Rechne zuerst bis zur nächsten Zehnerzahl und dann weiter."
	if prompt.contains("zähle") or prompt.contains("wie viele"):
		if _task_shows_count_marks():
			return "Zähle langsam und in kleinen Gruppen. Tippe die Dinge an und streiche sie ab."
		return "Zähle langsam und in kleinen Gruppen."
	return "Rechne Schritt für Schritt. Zerlege die Aufgabe in kleine Teile, wenn es hilft."


func _task_shows_count_marks() -> bool:
	var task_type := str(_task.get("type", "")).to_lower()
	return (task_type == "visual_numpad" or task_type == "visual_choice") and int(_task.get("left", 0)) > 0


func _grade_label(grade: int) -> String:
	return ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"][clampi(grade, 0, 4)]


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
	var text := _speech_text()
	if not text.is_empty():
		TTSManager.speak(text, _speech_language())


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
	var text := _speech_text()
	if not text.is_empty():
		TTSManager.speak(text, _speech_language())


func _choice_language() -> String:
	var explicit := str(_task.get("choice_language", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	return str(_task.get("language", "de"))


func _spoken_language() -> String:
	var explicit := str(_task.get("spoken_language", "")).strip_edges()
	if not explicit.is_empty():
		return explicit
	var task_type := str(_task.get("type", "choice")).to_lower()
	if task_type == "audio" or task_type == "dictation":
		return str(_task.get("language", "de"))
	return "de"


func _speech_language() -> String:
	var prompt_language := str(_task.get("prompt_language", "")).strip_edges()
	if not prompt_language.is_empty():
		return prompt_language
	var task_type := str(_task.get("type", "choice")).to_lower()
	if task_type == "dictation" or task_type == "keyboard" or task_type == "numpad" or task_type == "visual_numpad" or task_type == "drag_count":
		return _spoken_language()
	return "de"


func _prompt_is_listening() -> bool:
	var prompt := str(_task.get("prompt", "")).to_lower()
	for cue in ["welches wort hörst du", "welches geräusch hörst du", "hör zu", "höre zu", "listen", "hear", "sound"]:
		if prompt.contains(cue):
			return true
	return false


func _spoken_button_label(spoken: String) -> String:
	if _choice_language().begins_with("en"):
		return "Listen"
	return "Satz anhören" if spoken.contains(" ") else "Wort anhören"


func _spoken_target() -> String:
	var task_type := str(_task.get("type", "choice")).to_lower()
	if task_type not in ["choice", "drag", "visual_choice", "color_choice"]:
		return ""
	if not _prompt_is_listening():
		return ""
	var spoken := str(_task.get("spoken", "")).strip_edges()
	if spoken.is_empty():
		return ""
	var prompt := str(_task.get("prompt", "")).strip_edges()
	if spoken.to_lower() == prompt.to_lower():
		return ""
	var accepted: Array[String] = []
	var answer := str(_task.get("answer", "")).strip_edges()
	if not answer.is_empty():
		accepted.append(answer)
	var extra: Variant = _task.get("answers", [])
	if extra is Array:
		for item in extra:
			accepted.append(str(item).strip_edges())
	for candidate in accepted:
		for part in candidate.split("|"):
			if part.strip_edges().to_lower() == spoken.to_lower():
				return spoken
	return ""


func _speech_text() -> String:
	var task_type := str(_task.get("type", "choice")).to_lower()
	var spoken := str(_task.get("spoken", "")).strip_edges()
	var text := ""
	if task_type == "dictation" and spoken.is_empty():
		# Im Eltern-Generator ist das Diktatwort die Lösung; ein eigener
		# Vorlesetext ist optional. Ohne diesen Fallback würde bei solchen
		# Aufgaben weder Kontext noch Lösung vorgelesen.
		spoken = str(_task.get("answer", "")).strip_edges()
	if (task_type == "dictation" or task_type == "keyboard") and not spoken.is_empty():
		var context := str(_task.get("context", "")).strip_edges()
		if context.is_empty():
			text = spoken
		else:
			text = context + " " + spoken + "."
	elif task_type == "scene_tap":
		var command := str(_task.get("command", spoken)).strip_edges()
		text = command if not command.is_empty() else str(_task.get("prompt", spoken)).strip_edges()
	elif task_type == "scenario" and _scenario_index < _scenario_steps.size():
		var setup := str(_task.get("prompt", spoken)).strip_edges()
		var step: Dictionary = _scenario_steps[_scenario_index]
		var step_text := str(step.get("prompt", "")).strip_edges()
		text = (setup + " " + step_text).strip_edges() if not step_text.is_empty() else setup
	elif (task_type == "numpad" or task_type == "visual_numpad" or task_type == "drag_count") and not spoken.is_empty():
		text = spoken
	else:
		text = str(_task.get("prompt", spoken)).strip_edges()
	if task_type in ["choice", "drag", "visual_choice", "color_choice"]:
		var spoken_target := _spoken_target()
		if not spoken_target.is_empty():
			text = (text + " " + spoken_target).strip_edges()
	var passage := str(_task.get("passage", "")).strip_edges()
	if not passage.is_empty():
		return passage + " " + text
	return text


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
		TTSManager.speak(_speech_text(), _speech_language())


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
	if _coin_tween != null and _coin_tween.is_valid():
		_coin_tween.kill()
	coin_pill.pivot_offset = coin_pill.size * 0.5
	_coin_tween = create_tween()
	_coin_tween.tween_property(coin_pill, "scale", Vector2(1.08, 1.08), 0.1)
	_coin_tween.tween_property(coin_pill, "scale", Vector2.ONE, 0.18)


func _on_back_pressed() -> void:
	if _input_locked and not result_overlay.visible:
		return
	SFXManager.play_click()
	back_requested.emit()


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
