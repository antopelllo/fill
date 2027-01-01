class_name CodeRunner
extends Control

## FillCode: Programmieren mit Fill.
##
## Aufbau: links Fills Sprechblase und das Spielfeld (`CodeBoard`), rechts die
## Programmleiste (`CodeProgramBar`), die Befehls-Palette und „Los!“.
## Die Spielregeln stehen in `CodeSimulator`: der Runner berechnet einen Lauf
## vorab und spielt dessen Ereignisse auf dem Brett ab. Ein Fehlversuch führt
## nicht zur nächsten Aufgabe: Fill läuft zurück, das Programm bleibt stehen.

signal run_finished(success: bool)
signal task_finished(solved: bool)

const MAIN_SCENE := "res://main.tscn"
const SUBJECT_ID := "fill_code"
const GRID_SIZE := 5
const SUCCESS_RATIO := 0.6
const SUCCESS_THRESHOLD := 6
const MAX_ATTEMPTS := 3
const TUTORIAL_ORDER := ["program", "turn", "edit", "repeat", "until_goal", "if", "winter", "wait", "stones", "function", "step"]
const MAX_HINT_LEVEL := 3
const HINT_STAR_CAP := 2
const SPEED_FACTORS := [1.7, 1.0, 0.55]
const SPEED_NAMES := ["Langsam", "Normal", "Schnell"]
const PROGRAM_MODES := ["move", "collect", "loop", "debug"]

const FILL_THINKING := preload("res://assets/mascot/fill_thinking.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")
const FILL_POINT := preload("res://assets/mascot/hd/fill_point.png")
const CHECK_ICON := preload("res://assets/ui/icon_check.png")
const CROSS_ICON := preload("res://assets/ui/icon_cross.png")
const ICON_SPEAKER := preload("res://assets/ui/icon_speaker.png")
const ICON_BULB := preload("res://assets/ui/icon_bulb.png")
const STICKER_UNLOCK_SCENE := preload("res://src/core_ui/StickerUnlockView.tscn")

var _subject: Dictionary = {}
var _grade := 0
var _tasks: Array[Dictionary] = []
var _task: Dictionary = {}
var _index := 0
var _correct := 0
var _mistakes := 0
var _stars_total := 0
var _stars_possible := 0
var _session_active := false
var _input_locked := false
var _running := false
var _stop_requested := false
var _demo := false
var _run_id := 0
var _attempts := 0
var _task_done := false
var _analytics_recorded := false
var _session_stickers: Array[Dictionary] = []
var _sticker_unlock_view: Control
var _exit_overlay: Control
var _modal_layer: Control
var _launch: Dictionary = {}
var _sim: CodeSimulator
var _start_cell := Vector2i.ZERO
var _goal := Vector2i.ZERO
var _start_facing := 0
var _player_cell := Vector2i.ZERO
var _player_facing := 0
var _walls: Dictionary = {}
var _collectibles: Dictionary = {}
var _remaining_collectibles: Dictionary = {}
var _water: Dictionary = {}
var _ice: Dictionary = {}
var _jump_tiles: Dictionary = {}
var _inventory := {"jump": 0, "ice": 0}
var _initial_inventory := {"jump": 0, "ice": 0}
var _selected_stone := ""
var _prediction := ""
var _last_outcome := ""
var _trace_path: Array[Vector2i] = []
var _trace_index := 0
var _parsons_chips: Array = []
var _parsons_used: Array[int] = []
var _prediction_buttons: Array[Button] = []
var _special_buttons: Dictionary = {}
var _special_panel: Control
var _special_row: Control
var _reset_button: Button
var _active_bar: CodeProgramBar
var _fail_count := 0
var _variants: Array = []
var _variant_index := 0
var _replay_level := false
var _bonus_ready := false
var _bonus_waiting := false
var _section_finished := false
var _map_open := false
var _map_from_finish := false
var _map_prev_locked := false
var _tutorial_active := false
var _tutorial_saved: Dictionary = {}
var _hint_level := 0
var _hint_max_level := 0
var _stepping := false
var _step_busy := false
var _step_index := 0
var _step_result: Dictionary = {}

var board: CodeBoard
var program_bar: CodeProgramBar
var function_bar: CodeProgramBar
var palette_card: PanelContainer
var palette_title: Label
var palette_flow: HFlowContainer
var palette_blocks: Dictionary = {}
var fill_image: TextureRect
var prompt_label: Label
var hint_label: Label
var speak_button: Button
var hint_button: Button
var help_button: Button
var map_button: Button
var result_map_button: Button
var level_map: CodeLevelMap
var level_editor: CodeLevelEditor
var bonus_view: CodeBonusView
var speech_panel: PanelContainer
var tutorial: CodeTutorial
var undo_button: Button
var clear_button: Button
var run_button: Button
var speed_button: Button
var step_button: Button
var help_row: HBoxContainer
var solution_button: Button
var skip_button: Button
var side_fill: TextureRect
var star_row: CodeStarRow
var action_row: HBoxContainer
var right_column: VBoxContainer

@onready var back_button: Button = $RootMargin/VBox/TopBar/BackButton
@onready var subject_label: Label = $RootMargin/VBox/TopBar/TitleBox/SubjectLabel
@onready var task_counter: Label = $RootMargin/VBox/TopBar/TitleBox/TaskCounter
@onready var progress_tracker: ProgressTracker = $RootMargin/VBox/TopBar/ProgressPill/Row/ProgressTracker
@onready var progress_label: Label = $RootMargin/VBox/TopBar/ProgressPill/Row/ProgressLabel
@onready var coin_pill: PanelContainer = $RootMargin/VBox/TopBar/CoinPill
@onready var coin_label: Label = $RootMargin/VBox/TopBar/CoinPill/CoinRow/CoinLabel
@onready var content_row: HBoxContainer = $RootMargin/VBox/Content
@onready var feedback_layer: Control = $FeedbackLayer
@onready var feedback_badge: TextureRect = $FeedbackLayer/Badge
@onready var result_overlay: Control = $ResultOverlay
@onready var result_fill: TextureRect = $ResultOverlay/Center/Card/VBox/ResultFill
@onready var result_title: Label = $ResultOverlay/Center/Card/VBox/ResultTitle
@onready var result_stats: Label = $ResultOverlay/Center/Card/VBox/ResultStats
@onready var result_message: Label = $ResultOverlay/Center/Card/VBox/ResultMessage
@onready var restart_button: Button = $ResultOverlay/Center/Card/VBox/Buttons/RestartButton
@onready var menu_button: Button = $ResultOverlay/Center/Card/VBox/Buttons/MenuButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	_subject = SubjectRegistry.get_subject(SUBJECT_ID)
	var selected_grade := SaveManager.get_selected_grade()
	if selected_grade == 0:
		DisplayServer.window_set_title("Fill – Programmieren (Vorschule)")
	else:
		DisplayServer.window_set_title("Fill – Programmieren (Klasse %d)" % selected_grade)
	_style_top_bar()
	_build_layout()
	_modal_layer = Control.new()
	_modal_layer.name = "ModalLayer"
	_modal_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_layer.z_index = 90
	add_child(_modal_layer)
	_modal_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back_button.pressed.connect(_on_back_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	CoinManager.coins_changed.connect(_on_coins_changed)
	RewardManager.sticker_unlocked.connect(_on_sticker_unlocked)
	_on_coins_changed(CoinManager.get_coins())
	_start_section()


# ------------------------------------------------------------ Aufbau der Oberfläche

func _style_top_bar() -> void:
	subject_label.text = "Programmieren"
	FillTheme.style_title(subject_label, 22, FillTheme.TEAL_DEEP)
	FillTheme.style_label(task_counter, 16, FillTheme.MUTED, false)
	FillTheme.style_title(progress_label, 17, FillTheme.TEAL_DEEP)
	FillTheme.style_title(result_title, 32, FillTheme.TEAL_DEEP)
	FillTheme.style_title(result_stats, 24, FillTheme.INK)
	FillTheme.style_label(result_message, 17, CodeStyle.PRINT, false)
	var pill_style := CodeStyle.paper(12, 12, 4)
	($RootMargin/VBox/TopBar/ProgressPill as PanelContainer).add_theme_stylebox_override("panel", pill_style)
	($RootMargin/VBox/TopBar/CoinPill as PanelContainer).add_theme_stylebox_override("panel", CodeStyle.paper(12, 12, 4, CodeStyle.NOTE))
	var result_card := $ResultOverlay/Center/Card as PanelContainer
	result_card.add_theme_stylebox_override("panel", CodeStyle.paper(10, 30, 24))
	CodeStyle.tape(result_card, CodeStyle.TAPE_TEAL, 5)
	($ResultOverlay/Dimmer as ColorRect).color = Color(0.17, 0.12, 0.07, 0.45)
	CodeStyle.button(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 24)
	FillTheme.style_button_text(back_button, 20, FillTheme.TEAL_DEEP)
	back_button.accessibility_name = "Zurück zum Start"
	CodeStyle.button(restart_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(restart_button, 21, FillTheme.WHITE)
	CodeStyle.button(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	feedback_layer.visible = false
	result_overlay.visible = false


func _build_layout() -> void:
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio = 1.0
	left.add_theme_constant_override("separation", 8)
	content_row.add_child(left)
	left.add_child(_build_speech_row())
	board = CodeBoard.new()
	board.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board.size_flags_vertical = Control.SIZE_EXPAND_FILL
	board.cell_pressed.connect(_on_board_cell_pressed)
	board.collected.connect(_on_board_collected)
	left.add_child(board)
	star_row = CodeStarRow.new()
	star_row.visible = false
	star_row.anchor_left = 0.5
	star_row.anchor_right = 0.5
	star_row.anchor_top = 0.0
	star_row.anchor_bottom = 0.0
	star_row.offset_left = -105.0
	star_row.offset_right = 105.0
	star_row.offset_top = 10.0
	star_row.offset_bottom = 74.0
	board.add_child(star_row)

	right_column = VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.size_flags_stretch_ratio = 0.92
	right_column.custom_minimum_size = Vector2(500, 0)
	right_column.add_theme_constant_override("separation", 8)
	content_row.add_child(right_column)

	program_bar = CodeProgramBar.new()
	program_bar.custom_minimum_size = Vector2(0, 130)
	program_bar.size_flags_stretch_ratio = 1.0
	program_bar.program_changed.connect(_on_program_changed)
	program_bar.message.connect(_on_bar_message)
	program_bar.activated.connect(_on_bar_activated.bind(program_bar))
	right_column.add_child(program_bar)
	_active_bar = program_bar

	function_bar = CodeProgramBar.new()
	function_bar.scope_name = "fn"
	function_bar.custom_minimum_size = Vector2(0, 130)
	function_bar.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	function_bar.visible = false
	function_bar.program_changed.connect(_on_program_changed)
	function_bar.message.connect(_on_bar_message)
	function_bar.activated.connect(_on_bar_activated.bind(function_bar))
	right_column.add_child(function_bar)

	side_fill = TextureRect.new()
	side_fill.texture = FILL_POINT
	side_fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	side_fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	side_fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	side_fill.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_fill.custom_minimum_size = Vector2(0, 150)
	side_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	side_fill.visible = false
	right_column.add_child(side_fill)

	palette_card = PanelContainer.new()
	palette_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	palette_card.size_flags_stretch_ratio = 0.3
	palette_card.add_theme_stylebox_override("panel", CodeProgramBar.paper_style(22, 12, 10))
	CodeStyle.tape(palette_card, CodeStyle.TAPE_YELLOW, 7)
	right_column.add_child(palette_card)
	var palette_box := VBoxContainer.new()
	palette_box.add_theme_constant_override("separation", 6)
	palette_card.add_child(palette_box)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	palette_box.add_child(title_row)
	palette_title = Label.new()
	palette_title.text = "Befehle"
	palette_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	palette_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	FillTheme.style_title(palette_title, 20, FillTheme.TEAL_DEEP)
	title_row.add_child(palette_title)
	help_button = _make_text_button("?", FillTheme.WHITE, FillTheme.TEAL_DEEP, 22, Vector2(52, 44))
	help_button.tooltip_text = "Zeig mir, wie es geht"
	help_button.accessibility_name = "Zeig mir, wie es geht"
	help_button.pressed.connect(_on_help_pressed)
	title_row.add_child(help_button)
	var top_spacer := Control.new()
	top_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palette_box.add_child(top_spacer)
	palette_flow = HFlowContainer.new()
	palette_flow.alignment = FlowContainer.ALIGNMENT_CENTER
	palette_flow.add_theme_constant_override("h_separation", 10)
	palette_flow.add_theme_constant_override("v_separation", 10)
	palette_box.add_child(palette_flow)
	var bottom_spacer := Control.new()
	bottom_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bottom_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	palette_box.add_child(bottom_spacer)
	_special_panel = palette_card
	_special_row = palette_flow

	action_row = HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	right_column.add_child(action_row)
	undo_button = _make_text_button("Zurück", FillTheme.NEUTRAL_BG, FillTheme.INK, 17, Vector2(0, 50))
	undo_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	undo_button.pressed.connect(_on_undo_pressed)
	action_row.add_child(undo_button)
	clear_button = _make_text_button("Alles weg", FillTheme.NEUTRAL_BG, FillTheme.INK, 17, Vector2(0, 50))
	clear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_button.pressed.connect(_on_clear_pressed)
	action_row.add_child(clear_button)
	speed_button = _make_text_button("Tempo: Normal", FillTheme.WHITE, FillTheme.TEAL_DEEP, 17, Vector2(160, 50))
	speed_button.pressed.connect(_on_speed_pressed)
	action_row.add_child(speed_button)
	step_button = _make_text_button("Schritt", FillTheme.WHITE, FillTheme.TEAL_DEEP, 17, Vector2(110, 50))
	step_button.tooltip_text = "Das Programm Befehl für Befehl ablaufen lassen"
	step_button.pressed.connect(_on_step_pressed)
	action_row.add_child(step_button)
	_reset_button = _make_text_button("Neu starten", FillTheme.WHITE, FillTheme.TEAL_DEEP, 17, Vector2(0, 50))
	_reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reset_button.pressed.connect(_on_reset_pressed)
	action_row.add_child(_reset_button)

	run_button = _make_text_button("▶  Los!", FillTheme.SUCCESS, FillTheme.WHITE, 28, Vector2(0, 66))
	run_button.pressed.connect(_on_run_pressed)
	right_column.add_child(run_button)

	help_row = HBoxContainer.new()
	help_row.add_theme_constant_override("separation", 10)
	help_row.visible = false
	right_column.add_child(help_row)
	solution_button = _make_text_button("Lösung zeigen", FillTheme.YELLOW, FillTheme.TEAL_DEEP, 20, Vector2(0, 58))
	solution_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	solution_button.pressed.connect(_on_solution_pressed)
	help_row.add_child(solution_button)
	skip_button = _make_text_button("Weiter", FillTheme.WHITE, FillTheme.TEAL_DEEP, 20, Vector2(0, 58))
	skip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skip_button.pressed.connect(_on_skip_pressed)
	help_row.add_child(skip_button)

	tutorial = CodeTutorial.new()
	tutorial.finished.connect(_on_tutorial_finished)
	add_child(tutorial)
	level_map = CodeLevelMap.new()
	level_map.level_selected.connect(_on_level_selected)
	level_map.closed.connect(_on_map_closed)
	level_map.build_requested.connect(_on_build_requested)
	add_child(level_map)
	level_editor = CodeLevelEditor.new()
	level_editor.closed.connect(_on_editor_closed)
	level_editor.play_requested.connect(_on_my_level_play)
	add_child(level_editor)
	bonus_view = CodeBonusView.new()
	bonus_view.continue_requested.connect(_on_bonus_continue)
	add_child(bonus_view)
	map_button = _make_text_button("Karte", FillTheme.WHITE, FillTheme.TEAL_DEEP, 20, Vector2(116, 54))
	map_button.tooltip_text = "Alle Level dieses Abschnitts"
	map_button.accessibility_name = "Level-Karte"
	map_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	map_button.visible = false
	map_button.pressed.connect(_on_map_pressed)
	var top_bar := back_button.get_parent()
	top_bar.add_child(map_button)
	top_bar.move_child(map_button, 2)
	result_map_button = _make_text_button("Zur Karte", FillTheme.WHITE, FillTheme.TEAL_DEEP, 20, Vector2(200, 58))
	result_map_button.visible = false
	result_map_button.pressed.connect(_on_result_map_pressed)
	restart_button.get_parent().add_child(result_map_button)
	restart_button.get_parent().move_child(result_map_button, 1)


func _build_speech_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.custom_minimum_size = Vector2(0, 108)
	fill_image = TextureRect.new()
	fill_image.texture = FILL_THINKING
	fill_image.custom_minimum_size = Vector2(112, 112)
	fill_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fill_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill_image.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(fill_image)
	var bubble := PanelContainer.new()
	bubble.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bubble.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bubble.add_theme_stylebox_override("panel", CodeStyle.note(18, 12))
	CodeStyle.tape(bubble, CodeStyle.TAPE_PINK, 9, true)
	row.add_child(bubble)
	speech_panel = bubble
	var text_box := VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 2)
	bubble.add_child(text_box)
	prompt_label = Label.new()
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_title(prompt_label, 24, FillTheme.INK)
	text_box.add_child(prompt_label)
	hint_label = Label.new()
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(hint_label, 17, FillTheme.MUTED, false)
	text_box.add_child(hint_label)
	var tools := VBoxContainer.new()
	tools.add_theme_constant_override("separation", 6)
	row.add_child(tools)
	speak_button = _make_icon_button(ICON_SPEAKER, "Aufgabe vorlesen")
	speak_button.pressed.connect(_on_speak_task)
	tools.add_child(speak_button)
	hint_button = _make_icon_button(ICON_BULB, "Tipp")
	hint_button.pressed.connect(_on_hint_pressed)
	tools.add_child(hint_button)
	return row


func _make_text_button(label_text: String, base: Color, text_color: Color, font_size: int, min_size: Vector2) -> Button:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = min_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(button, base, text_color, 20)
	FillTheme.style_button_text(button, font_size, text_color)
	return button


func _make_icon_button(icon: Texture2D, tooltip: String) -> Button:
	var button := Button.new()
	button.icon = icon
	FillTheme.apply_icon_filter(button, icon)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 26)
	button.custom_minimum_size = Vector2(56, 46)
	button.tooltip_text = tooltip
	button.accessibility_name = tooltip
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 16)
	return button


# ------------------------------------------------------------ Abschnitt starten

func _start_section() -> void:
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
	_session_stickers.clear()
	_clear_sticker_unlock()
	_close_exit_overlay()
	_session_active = false
	_running = false
	_input_locked = false
	_grade = SaveManager.get_selected_grade()
	if not SubjectRegistry.is_grade_supported(SUBJECT_ID, _grade):
		_grade = SubjectRegistry.nearest_supported_grade(SUBJECT_ID, _grade)
	if _launch.is_empty():
		_launch = LessonLaunchManager.consume_launch(SUBJECT_ID, _grade)
		if _launch.is_empty():
			_launch = FuehrerscheinManager.consume_launch(SUBJECT_ID, _grade)
	var launch_mode := str(_launch.get("mode", ""))
	if bool(_launch.get("my_level", false)):
		var my_tasks: Array[Dictionary] = []
		my_tasks.append((_launch.get("task", {}) as Dictionary).duplicate(true))
		_tasks = my_tasks
	elif LessonLaunchManager.is_custom_launch(_launch):
		_tasks = LessonLaunchManager.load_tasks(_launch)
	elif launch_mode == "module":
		_tasks = CodeLessonLoader.load_tasks_by_id(_grade, str(_launch.get("section_id", "")))
	elif launch_mode == "exam":
		var scheme_id := str(_launch.get("scheme_id", ""))
		var section_ids := FuehrerscheinManager.get_level_module_ids(scheme_id, _grade)
		var target := FuehrerscheinManager.get_exam_question_count(scheme_id, _grade)
		_tasks = CodeLessonLoader.load_exam_tasks(_grade, section_ids, target)
	else:
		var section_count := CodeLessonLoader.get_section_count(_grade)
		var preferred_section := SaveManager.get_section_index(SUBJECT_ID, _grade)
		if section_count > 0:
			preferred_section = posmod(preferred_section, section_count)
		_tasks = CodeLessonLoader.load_tasks(_grade, preferred_section)
	_index = 0
	_correct = 0
	_mistakes = 0
	_stars_total = 0
	_stars_possible = 0
	result_overlay.visible = false
	if _tasks.is_empty():
		_show_unavailable()
		return
	progress_tracker.setup(_tasks.size())
	_restore_solved_progress()
	_session_active = true
	var lesson_mode := "regular"
	if LessonLaunchManager.is_custom_launch(_launch):
		lesson_mode = "custom"
	elif launch_mode == "module" or launch_mode == "exam":
		lesson_mode = "fuehrerschein"
	if lesson_mode == "regular":
		var first_task: Dictionary = _tasks[0]
		SaveManager.set_last_lesson(
			SUBJECT_ID,
			_grade,
			str(first_task.get("section_id", "")),
			str(first_task.get("section_title", "")),
			lesson_mode
		)
	AnalyticsManager.start_session(SUBJECT_ID, _grade)
	AnalyticsManager.record_section_started(SUBJECT_ID, _grade)
	_section_finished = false
	_replay_level = false
	var start_index := 0
	var show_map_first := false
	if _has_map():
		start_index = _first_unsolved_index()
		if start_index < 0:
			start_index = 0
			show_map_first = true
	_load_task(start_index)
	if show_map_first:
		_show_level_map.call_deferred(false)


## Füllt den Fortschrittsbalken mit bereits gespeicherten Lösungen, wenn ein
## Abschnitt erneut geöffnet wird (z. B. nach einem Abstecher ins Hauptmenü).
func _restore_solved_progress() -> void:
	if not _tracks_saved_progress():
		return
	for index in _tasks.size():
		if _is_saved_solved(index):
			progress_tracker.mark(index, true)


## Zeigt der Fortschrittsbalken gespeicherte Lösungen? (nicht bei Prüfung oder eigenen Leveln)
func _tracks_saved_progress() -> bool:
	return not (_is_exam() or LessonLaunchManager.is_custom_launch(_launch) or bool(_launch.get("my_level", false)))


func _is_saved_solved(index: int) -> bool:
	if index < 0 or index >= _tasks.size():
		return false
	var task_id := str((_tasks[index] as Dictionary).get("id", ""))
	return not task_id.is_empty() and bool(SaveManager.get_code_level(task_id).get("solved", false))


## Feste Level-Karte? (10 nummerierte Level, keine Prüfung)
func _has_map() -> bool:
	if _is_exam() or _tasks.size() != CodeLessonLoader.MAP_LEVELS:
		return false
	for task in _tasks:
		if int((task as Dictionary).get("map", 0)) <= 0:
			return false
	return not LessonLaunchManager.is_custom_launch(_launch)


func _task_ids() -> Array:
	var ids: Array = []
	for task in _tasks:
		ids.append(str((task as Dictionary).get("id", "")))
	return ids


func _first_unsolved_index() -> int:
	for index in _tasks.size():
		if not bool(SaveManager.get_code_level(str((_tasks[index] as Dictionary).get("id", ""))).get("solved", false)):
			return index
	return -1


## Nächstes noch nicht gelöstes Level nach `index`, sonst -1.
func _next_unsolved_after(index: int) -> int:
	for next_index in range(index + 1, _tasks.size()):
		if not bool(SaveManager.get_code_level(str((_tasks[next_index] as Dictionary).get("id", ""))).get("solved", false)):
			return next_index
	return -1


func _mode() -> String:
	return str(_task.get("mode", "move"))


func _is_exam() -> bool:
	return FuehrerscheinManager.is_exam_launch(_launch)


func _load_task(task_index: int) -> void:
	TTSManager.stop()
	if _tutorial_active:
		# Eine laufende Vorführung gehört zur alten Aufgabe.
		_tutorial_active = false
		_tutorial_saved = {}
		tutorial.cancel()
	_run_id += 1
	_index = task_index
	_task = _tasks[_index].duplicate(true)
	_attempts = 0
	_fail_count = 0
	_bonus_ready = false
	_hint_level = 0
	_hint_max_level = 0
	_task_done = false
	_analytics_recorded = false
	_running = false
	_stepping = false
	_step_busy = false
	_input_locked = false
	_stop_requested = false
	_demo = false
	_selected_stone = ""
	_prediction = ""
	_last_outcome = ""
	_trace_path.clear()
	_trace_index = 0
	_parsons_chips.clear()
	_parsons_used.clear()
	var variants_value: Variant = _task.get("variants", [])
	_variants = (variants_value as Array) if variants_value is Array and (variants_value as Array).size() > 1 else []
	_variant_index = 0
	_sim = CodeSimulator.from_task(_task)
	_sim.begin_live()
	_sync_live_refs()
	_start_cell = _sim.start_cell
	_goal = _sim.goal_cell
	_start_facing = _sim.start_facing
	_collectibles = _sim.collectibles
	_initial_inventory = _sim.inventory
	board.motion_enabled = not SaveManager.is_reduced_motion()
	board.speed_scale = float(SPEED_FACTORS[SaveManager.get_code_speed()])
	board.setup(_task)
	_prepare_mode_data()
	_configure_layout()
	_build_palette()
	feedback_layer.visible = false
	star_row.visible = false
	fill_image.texture = FILL_THINKING
	prompt_label.text = str(_task.get("prompt", "Bringe Fill zum Ziel."))
	hint_label.text = _opening_message()
	var level := int(_task.get("level", 1))
	if _has_map():
		task_counter.text = "Level %d von %d · Stufe %d" % [_index + 1, _tasks.size(), level]
	else:
		task_counter.text = "Stufe %d · Aufgabe %d von %d" % [level, _index + 1, _tasks.size()]
	map_button.visible = _has_map()
	if level_map != null and _map_open:
		level_map.close_map()
		_map_open = false
	progress_tracker.set_current(_index)
	progress_label.text = "%d/%d" % [_index + 1, _tasks.size()]
	_update_run_button()
	_update_speed_button()
	_update_special_ui()
	_set_commands_enabled(true)
	_sync_player_from_board()
	_maybe_show_tutorial.call_deferred(_run_id)


## Schaltet bei Aufgaben mit mehreren Gärten auf Garten `index` um (Brett und Regeln).
func _activate_variant(index: int) -> void:
	if _variants.is_empty() or index < 0 or index >= _variants.size():
		return
	_variant_index = index
	var variant: Dictionary = _variants[index]
	_sim = CodeSimulator.from_task(variant)
	_sim.begin_live()
	_start_cell = _sim.start_cell
	_goal = _sim.goal_cell
	_start_facing = _sim.start_facing
	_collectibles = _sim.collectibles
	_initial_inventory = _sim.inventory
	board.setup(variant)
	_sync_live_refs()
	_sync_player_from_board()


func _has_conditions() -> bool:
	return _allow_conditions() or not _variants.is_empty()


func _allow_conditions() -> bool:
	if _mode() not in ["move", "collect", "loop", "debug"]:
		return false
	return bool(_task.get("until_goal", false)) or not (_task.get("conditions", []) as Array).is_empty()


func _sync_live_refs() -> void:
	_walls = _sim.walls
	_water = _sim.live_water()
	_ice = _sim.live_ice()
	_jump_tiles = _sim.live_jump()
	_remaining_collectibles = _sim.live_remaining()
	_inventory = _sim.live_inventory()
	_player_cell = _sim.live_cell()
	_player_facing = _sim.live_facing()


func _sync_player_from_board() -> void:
	_player_cell = board.fill_cell
	_player_facing = board.fill_facing


func _prepare_mode_data() -> void:
	var mode := _mode()
	if mode == "parsons":
		var chips_value: Variant = _task.get("chips", [])
		if chips_value is Array:
			for chip in (chips_value as Array):
				if chip is Dictionary:
					_parsons_chips.append((chip as Dictionary).duplicate(true))
	elif mode == "trace_path":
		var path_value: Variant = _task.get("path", [])
		if path_value is Array:
			for cell in (path_value as Array):
				if cell is Vector2i:
					_trace_path.append(cell)
		# Fill steht schon auf dem ersten Feld des Wegs: Tippen beginnt beim nächsten.
		_trace_index = 1 if _trace_path.size() > 1 and _trace_path[0] == _sim.start_cell else 0


func _function_limit() -> int:
	return clampi(int(_task.get("function_limit", 0)), 0, 6)


func _has_function() -> bool:
	return _function_limit() > 0 or not (_task.get("function", []) as Array).is_empty()


func _allow_loops() -> bool:
	return bool(_task.get("loops", true)) and _mode() in ["move", "collect", "loop", "debug"]


func _configure_layout() -> void:
	var mode := _mode()
	var tap := mode == "tap_path"
	var trace := mode == "trace_path"
	var predict := mode == "predict"
	var parsons := mode == "parsons"
	var show_program := not tap and not trace
	var editable := mode in PROGRAM_MODES
	board.interactive = tap or trace
	board.show_facing = true
	var initial: Array = _task.get("initial_commands", [])
	var limit := maxi(int(_task.get("max_commands", 8)), CodeSimulator.count_commands(initial))
	if parsons:
		limit = maxi(limit, _parsons_chips.size())
	var bar_title := "Dein Programm"
	if parsons:
		bar_title = "Baue das Programm"
	elif predict:
		bar_title = "Das Programm"
	var with_function := show_program and _has_function() and mode in PROGRAM_MODES
	program_bar.visible = show_program
	program_bar.configure(limit, editable, _allow_loops(), bar_title, with_function, parsons)
	program_bar.allow_conditions = _allow_conditions()
	program_bar.conditions = (_task.get("conditions", []) as Array).duplicate()
	if mode == "debug" or predict:
		program_bar.set_program(initial)
	_active_bar = program_bar
	var function_visible := show_program and _has_function() and mode in PROGRAM_MODES
	function_bar.visible = function_visible
	if function_visible:
		var function_editable := _function_limit() > 0
		function_bar.configure(maxi(_function_limit(), 1), function_editable, false, "Zauberspruch", true, false)
		function_bar.scope_name = "fn"
		if not function_editable:
			function_bar.set_program(_task.get("function", []))
	else:
		function_bar.configure(1, false, false, "Zauberspruch")
	program_bar.set_active(true)
	function_bar.set_active(false)
	run_button.visible = show_program
	speed_button.visible = show_program
	step_button.visible = editable and _grade >= 3 and _variants.is_empty()
	undo_button.visible = editable or parsons
	clear_button.visible = editable or parsons
	side_fill.visible = not show_program
	if not show_program:
		side_fill.texture = FILL_POINT
	_reset_button.visible = tap and (_initial_inventory.get("jump", 0) > 0 or _initial_inventory.get("ice", 0) > 0)
	help_row.visible = false
	right_column.visible = true


# ------------------------------------------------------------ Palette

func _build_palette() -> void:
	for child in palette_flow.get_children():
		palette_flow.remove_child(child)
		child.queue_free()
	palette_blocks.clear()
	_special_buttons.clear()
	_prediction_buttons.clear()
	var mode := _mode()
	var tap := mode == "tap_path"
	var has_stones := int(_initial_inventory.get("jump", 0)) > 0 or int(_initial_inventory.get("ice", 0)) > 0
	palette_card.visible = false
	match mode:
		"trace_path":
			return
		"tap_path":
			palette_title.text = "Steine"
			palette_card.visible = has_stones
			if has_stones:
				_add_special_blocks(true)
			return
		"predict":
			palette_title.text = "Was passiert?"
			palette_card.visible = true
			_build_prediction_choices()
			return
		"parsons":
			palette_title.text = "Teile"
			palette_card.visible = true
			_rebuild_parsons_tray()
			return
	palette_title.text = "Befehle"
	palette_card.visible = true
	var commands: Array = []
	if str(_task.get("controls", "turn")) == "absolute":
		for dir_name in ["north", "east", "south", "west"]:
			commands.append({"kind": "go", "dir": dir_name})
	else:
		commands.append({"kind": "forward"})
		commands.append({"kind": "left"})
		commands.append({"kind": "right"})
	if _allow_loops():
		commands.append({"kind": "repeat", "times": 2, "body": []})
	if bool(_task.get("wait", false)):
		commands.append({"kind": "wait"})
	if _allow_conditions():
		if bool(_task.get("until_goal", false)):
			commands.append({"kind": "until_goal", "body": []})
		var cond_list: Array = _task.get("conditions", [])
		if not cond_list.is_empty():
			commands.append({"kind": "if", "cond": str(cond_list[0]), "then": [], "else": []})
	if _has_function():
		commands.append({"kind": "call"})
	var small := commands.size() + _special_kinds().size() > 4
	for command in commands:
		_add_palette_block(_palette_key(command), command, small)
	_add_special_blocks(false)
	if tap:
		return


func _palette_key(command: Dictionary) -> String:
	var kind := str(command.get("kind", ""))
	if kind == "go":
		return "go_" + str(command.get("dir", "east"))
	return kind


func _special_kinds() -> Array:
	var kinds: Array = []
	if int(_initial_inventory.get("jump", 0)) > 0:
		kinds.append("jump")
	if int(_initial_inventory.get("ice", 0)) > 0:
		kinds.append("ice")
	return kinds


func _add_special_blocks(tap_mode: bool) -> void:
	var small := not tap_mode and (palette_blocks.size() + _special_kinds().size()) > 4
	for kind in _special_kinds():
		var command := {"kind": "place_" + str(kind)}
		var block := _add_palette_block("place_" + str(kind), command, small and not tap_mode)
		_special_buttons[kind] = block
	_update_special_ui()


func _add_palette_block(key: String, command: Dictionary, small: bool) -> CodeBlock:
	var block := CodeBlock.make(command, "palette")
	if small:
		block.custom_minimum_size = Vector2(104, 96)
		block.size = block.custom_minimum_size
	var editable := _mode() in PROGRAM_MODES
	block.drag_enabled = editable
	block.pressed.connect(_on_palette_pressed.bind(command.duplicate(true)))
	palette_flow.add_child(block)
	palette_blocks[key] = block
	return block


func _build_prediction_choices() -> void:
	var choices: Variant = _task.get("choices", [])
	if not (choices is Array):
		return
	for choice in (choices as Array):
		var value := str(choice)
		var button := Button.new()
		button.text = value
		button.custom_minimum_size = Vector2(150, 56)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_choice_button(button, value == _prediction)
		button.pressed.connect(_on_prediction_selected.bind(value))
		palette_flow.add_child(button)
		_prediction_buttons.append(button)


func _style_choice_button(button: Button, selected: bool) -> void:
	CodeStyle.button(button, FillTheme.YELLOW if selected else FillTheme.WHITE, FillTheme.TEAL_DEEP if selected else FillTheme.INK, 16)
	FillTheme.style_button_text(button, 19, FillTheme.TEAL_DEEP if selected else FillTheme.INK)


func _rebuild_parsons_tray() -> void:
	for child in palette_flow.get_children():
		palette_flow.remove_child(child)
		child.queue_free()
	palette_blocks.clear()
	var small := _parsons_chips.size() > 4
	for index in _parsons_chips.size():
		var chip: Dictionary = _parsons_chips[index]
		var block := CodeBlock.make(chip, "palette")
		if small:
			block.custom_minimum_size = Vector2(104, 96)
			block.size = block.custom_minimum_size
		if _parsons_used.has(index):
			block.set_block_state("used")
			block.disabled = true
		block.pressed.connect(_on_parsons_chip_pressed.bind(index))
		palette_flow.add_child(block)
		palette_blocks["chip_%d" % index] = block


func _on_parsons_chip_pressed(index: int) -> void:
	if _input_locked or _mode() != "parsons":
		return
	if index < 0 or index >= _parsons_chips.size() or _parsons_used.has(index):
		return
	_parsons_used.append(index)
	_apply_parsons_program()
	SFXManager.play_click()
	var remaining := maxi(0, _parsons_chips.size() - _parsons_used.size())
	hint_label.text = "Noch %d Teile übrig." % remaining if remaining != 1 else "Noch 1 Teil übrig."


func _apply_parsons_program() -> void:
	var program: Array = []
	for index in _parsons_used:
		program.append((_parsons_chips[index] as Dictionary).duplicate(true))
	program_bar.set_program(program)
	_rebuild_parsons_tray()
	_set_commands_enabled(true)


# ------------------------------------------------------------ Befehle bauen

func _on_palette_pressed(command: Dictionary) -> void:
	if _input_locked or not _session_active:
		return
	var mode := _mode()
	if mode == "tap_path":
		var kind := str(command.get("kind", "")).trim_prefix("place_")
		_select_stone(kind)
		return
	var command_kind := str(command.get("kind", ""))
	if command_kind in ["place_jump", "place_ice"]:
		var stone := command_kind.trim_prefix("place_")
		if _special_remaining(stone) <= 0:
			SFXManager.play_error()
			hint_label.text = "Kein %s mehr übrig." % ("Sprungstein" if stone == "jump" else "Eisstein")
			return
	var bar := _active_bar if _active_bar != null and _active_bar.visible else program_bar
	var result := bar.add_command(command)
	if bool(result.get("ok", false)):
		SFXManager.play_code("code_block_place", "click")
	elif str(result.get("reason", "")) in ["limit", "max"]:
		SFXManager.play_error()


func _add_command_kind(kind: String) -> void:
	_on_palette_pressed({"kind": kind})


func _on_add_forward() -> void:
	_add_command_kind("forward")


func _on_add_left() -> void:
	_add_command_kind("left")


func _on_add_right() -> void:
	_add_command_kind("right")


func _on_bar_activated(bar: CodeProgramBar) -> void:
	_active_bar = bar
	program_bar.set_active(bar == program_bar)
	function_bar.set_active(bar == function_bar)


func _on_bar_message(text: String) -> void:
	hint_label.text = text


func _on_program_changed(_program: Array) -> void:
	if not _session_active:
		return
	_update_special_ui()
	if _mode() in PROGRAM_MODES and not _running:
		var limit := int(program_bar.limit)
		var remaining := maxi(0, limit - program_bar.count())
		if not program_bar.is_empty():
			hint_label.text = "Noch ein Befehl übrig." if remaining == 1 else "Noch %d Befehle übrig." % remaining


func _on_undo_pressed() -> void:
	if _input_locked:
		return
	if _mode() == "parsons":
		if _parsons_used.is_empty():
			return
		_parsons_used.pop_back()
		SFXManager.play_click()
		_apply_parsons_program()
		hint_label.text = "Das letzte Teil ist wieder frei."
		return
	if program_bar.undo():
		SFXManager.play_code("code_block_remove", "click")
		hint_label.text = "Das war der letzte Schritt zurück."


func _on_clear_pressed() -> void:
	if _input_locked:
		return
	if _mode() == "parsons":
		if _parsons_used.is_empty():
			return
		_parsons_used.clear()
		SFXManager.play_click()
		_apply_parsons_program()
		hint_label.text = "Baue das Programm aus den vorgegebenen Teilen."
		return
	var was_function := _active_bar == function_bar and function_bar.visible
	var cleared := (function_bar if was_function else program_bar).clear()
	if cleared:
		SFXManager.play_code("code_block_remove", "click")
		hint_label.text = "Alles weg. Mit „Zurück“ holst du es wieder."


func _on_speed_pressed() -> void:
	var next := (SaveManager.get_code_speed() + 1) % SPEED_NAMES.size()
	SaveManager.set_code_speed(next)
	board.speed_scale = float(SPEED_FACTORS[next])
	SFXManager.play_click()
	_update_speed_button()


func _update_speed_button() -> void:
	speed_button.text = "Tempo: " + str(SPEED_NAMES[SaveManager.get_code_speed()])
	speed_button.tooltip_text = speed_button.text


func _update_run_button() -> void:
	if _running:
		run_button.text = "■  Stopp"
		CodeStyle.button(run_button, FillTheme.ERROR, FillTheme.WHITE, 22)
		FillTheme.style_button_text(run_button, 28, FillTheme.WHITE)
	else:
		run_button.text = "▶  Los!"
		CodeStyle.button(run_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
		FillTheme.style_button_text(run_button, 28, FillTheme.WHITE)


# ------------------------------------------------------------ Spezialsteine

func _reserved_count(kind: String) -> int:
	return _count_kind(program_bar.get_program(), "place_" + kind)


func _count_kind(program: Array, kind: String) -> int:
	var total := 0
	for item in program:
		var command: Dictionary = item
		if str(command.get("kind", "")) == kind:
			total += 1
		elif str(command.get("kind", "")) == "repeat":
			total += _count_kind(command.get("body", []), kind) * int(command.get("times", 1))
		elif str(command.get("kind", "")) == "until_goal":
			total += _count_kind(command.get("body", []), kind)
	return total


func _special_remaining(kind: String) -> int:
	if _mode() == "tap_path":
		return int(_inventory.get(kind, 0))
	var available := int(_initial_inventory.get(kind, 0))
	return maxi(0, available - _count_kind(program_bar.get_program(), "place_" + kind))


func _update_special_ui() -> void:
	for kind in _special_buttons:
		var block := _special_buttons[kind] as CodeBlock
		if block == null or not is_instance_valid(block):
			continue
		var remaining := _special_remaining(kind)
		block.set_badge("%d×" % remaining)
		if _mode() == "tap_path":
			block.set_block_state("selected" if _selected_stone == kind else "normal")
		block.disabled = remaining <= 0 or _input_locked


func _select_stone(kind: String) -> void:
	if _input_locked or _special_remaining(kind) <= 0:
		return
	_selected_stone = "" if _selected_stone == kind else kind
	SFXManager.play_click()
	_update_special_ui()
	_update_tap_marks()
	if _selected_stone == "ice":
		hint_label.text = "Tippe auf ein Wasserfeld direkt neben Fill."
	elif _selected_stone == "jump":
		hint_label.text = "Tippe auf ein freies Feld direkt neben Fill."
	else:
		hint_label.text = _opening_message()


func _on_special_pressed(kind: String) -> void:
	if _mode() == "tap_path":
		_select_stone(kind)
	else:
		_on_palette_pressed({"kind": "place_" + kind})


func _on_reset_pressed() -> void:
	if _running or not _session_active:
		return
	SFXManager.play_click()
	_load_task(_index)


# ------------------------------------------------------------ Vorhersage

func _on_prediction_selected(value: String) -> void:
	if _input_locked:
		return
	_prediction = value
	for button in _prediction_buttons:
		_style_choice_button(button, button.text == value)
	SFXManager.play_click()
	hint_label.text = "Vorhersage: %s. Starte jetzt das Programm." % value
	_set_commands_enabled(true)


# ------------------------------------------------------------ Lauf

func _on_run_pressed() -> void:
	if _running:
		if _stepping and not _step_busy:
			_abort_run()
			return
		_stop_requested = true
		return
	_run_program()


func _run_program() -> void:
	if not _runnable():
		return
	SFXManager.play_click()
	var result := await _execute_program(false)
	if result.is_empty() or bool(result.get("aborted", false)):
		return
	_handle_result(result)


## Prüft, ob das Programm jetzt laufen darf; zeigt sonst einen Hinweis.
func _runnable() -> bool:
	if _input_locked or _running or not _session_active:
		return false
	var mode := _mode()
	if mode == "tap_path" or mode == "trace_path":
		return false
	if mode == "predict" and _prediction.is_empty():
		SFXManager.play_error()
		hint_label.text = "Wähle zuerst, was passiert."
		return false
	var check := program_bar.check_runnable()
	if check == "leer":
		SFXManager.play_error()
		hint_label.text = "Tippe zuerst die Teile an." if mode == "parsons" else "Baue zuerst ein Programm."
		return false
	if check == "wenn_leer":
		SFXManager.play_error()
		hint_label.text = "Im Wenn-Block fehlt noch ein Befehl bei „dann“ oder „sonst“."
		return false
	if check == "schleife_leer":
		SFXManager.play_error()
		hint_label.text = "In der Schleife fehlt noch ein Befehl."
		var empty_index := program_bar.first_empty_repeat()
		if empty_index >= 0:
			program_bar.set_cursor(empty_index, 0)
		return false
	if program_bar.count() > int(program_bar.limit):
		SFXManager.play_error()
		hint_label.text = "Zu viele Befehle! Nutze eine Schleife."
		return false
	return true


## Sperrt die Oberfläche, setzt das Brett zurück und berechnet den Lauf.
func _prepare_run(demo: bool) -> Dictionary:
	_running = true
	_input_locked = true
	_stop_requested = false
	_demo = demo
	back_button.disabled = true
	_set_commands_enabled(false)
	_update_run_button()
	run_button.disabled = false
	help_row.visible = false
	hint_label.text = ""
	program_bar.set_locked(true)
	function_bar.set_locked(true)
	program_bar.clear_highlight()
	function_bar.clear_highlight()
	board.clear_marks()
	board.reset_to_start()
	_sync_player_from_board()
	_sim.function_body = CodeSimulator.normalize_program(function_bar.get_program()) if function_bar.visible else []
	return _sim.run(program_bar.get_program())


## Spielt ein Ereignis ab: Hervorheben, Ton, Animation, bei Absturz den Fehler markieren.
func _play_run_event(event: Dictionary, run_id: int) -> bool:
	_highlight_event(event, "active")
	_play_event_sound(event)
	await board.play_event(event)
	if not _run_alive(run_id):
		return false
	_apply_event_to_player(event)
	if str(event.get("type", "")) == "crash":
		_highlight_event(event, "error")
	return true


## Berechnet den Lauf und spielt ihn auf dem Brett ab. Liefert {} wenn die
## Szene inzwischen gewechselt hat, {"aborted": true} nach „Stopp“.
func _execute_program(demo: bool) -> Dictionary:
	var run_id := _run_id
	var gardens := maxi(1, _variants.size())
	if gardens > 1 and _variant_index != 0:
		_activate_variant(0)
	var result := {}
	for garden in gardens:
		if garden > 0:
			_activate_variant(garden)
		result = _prepare_run(demo)
		if gardens > 1:
			hint_label.text = "Garten %d von %d" % [garden + 1, gardens]
		var events: Array = result.get("events", [])
		var aborted := false
		for event_value in events:
			var event: Dictionary = event_value
			if not _run_alive(run_id):
				return {}
			if _stop_requested:
				aborted = true
				break
			if not await _play_run_event(event, run_id):
				return {}
			if _stop_requested:
				aborted = true
				break
		if not _run_alive(run_id):
			return {}
		if aborted:
			_abort_run()
			return {"aborted": true}
		if gardens > 1 and garden < gardens - 1 and bool(result.get("success", false)):
			hint_label.text = "Geschafft! Fill probiert den nächsten Garten."
			await get_tree().create_timer(0.8 if board.motion_enabled else 0.3).timeout
			if not _run_alive(run_id):
				return {}
			continue
		break
	if gardens > 1 and not bool(result.get("success", false)):
		result["garden"] = _variant_index + 1
	_running = false
	back_button.disabled = false
	_update_run_button()
	return result


## Einzelschritt: jedes Tippen spielt genau ein Ereignis des Programms ab.
func _on_step_pressed() -> void:
	if _step_busy or not _session_active:
		return
	if not _stepping:
		if not _runnable():
			return
		SFXManager.play_click()
		_step_result = _prepare_run(false)
		_stepping = true
		_step_index = 0
		hint_label.text = "Tippe „Schritt“ für den nächsten Befehl."
	var events: Array = _step_result.get("events", [])
	if _step_index >= events.size():
		return
	var run_id := _run_id
	var event: Dictionary = events[_step_index]
	_step_index += 1
	_step_busy = true
	step_button.disabled = true
	var alive := await _play_run_event(event, run_id)
	if not alive:
		_step_busy = false
		return
	_step_busy = false
	step_button.disabled = false
	if _step_index < events.size():
		return
	_stepping = false
	_running = false
	back_button.disabled = false
	_update_run_button()
	_handle_result(_step_result)


func _run_alive(run_id: int) -> bool:
	return run_id == _run_id and is_inside_tree() and _session_active


func _abort_run() -> void:
	_running = false
	_stepping = false
	_step_busy = false
	_input_locked = false
	_demo = false
	back_button.disabled = false
	board.reset_to_start()
	board.clear_marks()
	_sync_player_from_board()
	program_bar.clear_highlight()
	function_bar.clear_highlight()
	program_bar.set_locked(false)
	function_bar.set_locked(false)
	_update_run_button()
	_set_commands_enabled(true)
	hint_label.text = "Gestoppt. Du kannst dein Programm ändern."


func _highlight_event(event: Dictionary, state: String) -> void:
	var path: Array = event.get("path", [])
	if path.is_empty():
		return
	if str(event.get("scope", "main")) == "fn":
		var call_path: Array = event.get("call_path", [])
		if not call_path.is_empty():
			program_bar.highlight(call_path, state)
		function_bar.highlight(path, state)
	else:
		program_bar.highlight(path, state)


func _play_event_sound(event: Dictionary) -> void:
	match str(event.get("type", "")):
		"turn":
			SFXManager.play_code("code_turn", "click", -16.0)
		"fox_move":
			SFXManager.play_code("code_fox", "", -6.0)
		"move":
			if bool(event.get("key", false)):
				SFXManager.play_code("code_lemon_5", "point", -4.0)
			elif bool(event.get("switch", false)):
				SFXManager.play_code("code_block_place", "click")
			match str(event.get("kind", "walk")):
				"jump":
					SFXManager.play_code("code_jump", "click", -14.0)
				"slide":
					SFXManager.play_code("code_slide", "click", -14.0)
				_:
					SFXManager.play_code("code_step", "click", -14.0)
		"place_ice":
			SFXManager.play_code("code_ice", "click", -8.0)
		"place_jump":
			SFXManager.play_code("code_block_place", "click", -8.0)
		"crash":
			if str(event.get("reason", "")) == "wasser":
				SFXManager.play_code("code_splash", "error", -8.0)
			else:
				SFXManager.play_code("code_bump", "error", -8.0)


func _apply_event_to_player(event: Dictionary) -> void:
	_player_cell = board.fill_cell
	_player_facing = board.fill_facing


func _on_board_collected(_cell: Vector2i) -> void:
	var pling := clampi(board.collected_count(), 1, 5)
	SFXManager.play_code("code_lemon_%d" % pling, "point", -4.0)
	if _mode() in PROGRAM_MODES and not _running:
		return
	_remaining_collectibles.erase(_cell)


func _failure_message(result: Dictionary) -> String:
	var reason := str(result.get("reason", ""))
	if bool(result.get("crashed", false)):
		match reason:
			"wasser":
				if int(_initial_inventory.get("ice", 0)) > 0:
					return "Wasser! Lege zuerst einen Eisstein ab."
				return "Wasser! Hier kommt Fill nicht durch."
			"kein_landeplatz":
				return "Der Sprung braucht ein freies Landefeld."
			"mauer":
				return "Fill ist gegen ein Hindernis gestoßen."
			"rand":
				return "Da ist das Feld zu Ende."
			"kein_sprungstein":
				return "Kein Sprungstein mehr übrig."
			"sprung_ungueltig":
				return "Vor Fill kann kein Sprungstein liegen."
			"kein_eisstein":
				return "Kein Eisstein mehr übrig."
			"kein_wasser":
				return "Vor Fill ist kein Wasser zum Einfrieren."
			"kein_unterprogramm":
				return "Der Zauberspruch ist noch leer."
			"im_kreis":
				return "Fill läuft im Kreis! Überlege, was ihn zum Ziel bringt."
			"tuer":
				return "Die Tür ist zu. Hol zuerst den Schlüssel!"
			"bruecke":
				return "Die Brücke fehlt noch. Tritt zuerst auf den Schalter!"
			"fuchs":
				return "Der Eisfuchs war im Weg! Warte oder geh einen anderen Weg."
			"kein_fuchs":
				return "Hier gibt es keinen Eisfuchs zum Warten."
		return "Da geht es nicht weiter."
	var missing := (result.get("remaining", []) as Array).size()
	if bool(result.get("at_goal", false)) and missing > 0:
		return "Fill ist am Ziel, aber es fehlt noch eine Zitrone." if missing == 1 else "Fill ist am Ziel, aber es fehlen noch %d Zitronen." % missing
	return "Fill ist noch nicht am Ziel."


func _handle_result(result: Dictionary) -> void:
	var outcome := str(result.get("outcome", ""))
	var success := bool(result.get("success", false))
	_last_outcome = outcome
	var mode := _mode()
	run_finished.emit(success)
	if mode == "predict":
		var predicted := not _prediction.is_empty() and _prediction == outcome
		_record_once(predicted)
		hint_label.text = _failure_message(result) if not success else "Fill ist am Ziel."
		_finish_task(predicted)
		return
	_attempts += 1
	_record_once(success and _attempts == 1)
	if success:
		_celebrate_success()
		return
	_fail_count += 1
	hint_label.text = _failure_message(result)
	if int(result.get("garden", 0)) > 1:
		hint_label.text += " (Garten %d)" % int(result.get("garden", 0))
	if _is_exam():
		_finish_task(false)
		return
	_soft_fail()


func _record_once(correct: bool) -> void:
	if bool(_launch.get("my_level", false)):
		return
	if _analytics_recorded:
		return
	_analytics_recorded = true
	AnalyticsManager.record_answer(SUBJECT_ID, correct, _grade)


func _soft_fail() -> void:
	var run_id := _run_id
	fill_image.texture = FILL_THINKING
	SFXManager.play_error()
	if _attempts >= MAX_ATTEMPTS:
		_offer_help()
		return
	await get_tree().create_timer(0.9 if board.motion_enabled else 0.5).timeout
	if not _run_alive(run_id):
		return
	await board.glide_back_to_start()
	if not _run_alive(run_id):
		return
	_sync_player_from_board()
	_input_locked = false
	program_bar.set_locked(false)
	function_bar.set_locked(false)
	_set_commands_enabled(true)
	if _attempts == 2:
		_hint_level = maxi(_hint_level, 1)
		_hint_max_level = maxi(_hint_max_level, 1)
		hint_label.text = "Tipp: " + _hint_text()
		_pulse_hint_label()
		if SaveManager.is_tts_autoplay():
			TTSManager.speak("Tipp. " + _hint_text(), "de")
	else:
		hint_label.text += " Probiere es noch einmal."


func _offer_help() -> void:
	_input_locked = true
	_set_commands_enabled(false)
	hint_label.text = "Das ist knifflig! Möchtest du sehen, wie es geht?"
	solution_button.visible = not _solution_program().is_empty() or _mode() == "trace_path"
	help_row.visible = true
	run_button.visible = false


func _on_skip_pressed() -> void:
	if not _session_active or _task_done:
		return
	SFXManager.play_click()
	help_row.visible = false
	_finish_task(false)


func _on_solution_pressed() -> void:
	if not _session_active or _task_done:
		return
	SFXManager.play_click()
	help_row.visible = false
	var run_id := _run_id
	if _mode() == "trace_path":
		await _show_trace_solution(run_id)
		return
	var solution := _solution_program()
	if solution.is_empty():
		_finish_task(false)
		return
	_running = false
	program_bar.set_locked(false)
	program_bar.set_program(solution)
	if _has_function() and function_bar.visible:
		function_bar.set_locked(false)
		var spell: Array = CodeSimulator.normalize_program(_task.get("solution_function", []))
		if not spell.is_empty() and _function_limit() > 0:
			function_bar.set_program(spell)
	run_button.visible = true
	var result := await _execute_program(true)
	if result.is_empty() or bool(result.get("aborted", false)):
		if _run_alive(run_id):
			_finish_task(false)
		return
	hint_label.text = "So geht es! Beim nächsten Mal schaffst du das."
	await get_tree().create_timer(1.0 if board.motion_enabled else 0.6).timeout
	if _run_alive(run_id):
		_finish_task(false, true)


func _solution_program() -> Array:
	var raw: Variant = _task.get("solution", [])
	if raw is Array and not (raw as Array).is_empty() and not _sim.has_specials():
		var normalized := CodeSimulator.normalize_program(raw as Array)
		if not normalized.is_empty():
			return normalized
	elif raw is Array and not (raw as Array).is_empty():
		var special := CodeSimulator.normalize_program(raw as Array)
		if not special.is_empty():
			return special
	var mode := _mode()
	if mode == "parsons":
		return CodeSimulator.normalize_program(_task.get("program", []))
	if _sim.has_specials() or mode == "tap_path" or mode == "trace_path" or _has_function():
		return []
	var limit := int(_task.get("max_commands", 8))
	return _sim.solve(limit, bool(_task.get("loops", true)), str(_task.get("controls", "turn")) == "absolute")


func _show_trace_solution(run_id: int) -> void:
	board.reset_to_start()
	board.interactive = false
	for cell in _trace_path:
		if not _run_alive(run_id):
			return
		if cell == board.fill_cell:
			continue
		await board.animate_move([cell], "walk", [cell] if board.remaining.has(cell) else [])
	if _run_alive(run_id):
		_finish_task(false, true)


# ------------------------------------------------------------ Aufgabe abschließen

func _stars_for(used: int, par: int, hint_level: int = 0) -> int:
	if par <= 0:
		return 0
	var stars := 1
	if used <= par:
		stars = 3
	elif used <= par + 2:
		stars = 2
	if hint_level >= MAX_HINT_LEVEL:
		stars = mini(stars, HINT_STAR_CAP)
	return stars


func _celebrate_success() -> void:
	_finish_task(true)


## Sterne eines gelösten Levels: bei Aufgaben mit `par` nach Programmlänge,
## sonst nach Fehlversuchen (3 ohne, 2 mit). Hilfe-Stufe 3 begrenzt auf 2.
func _compute_stars() -> int:
	var par := int(_task.get("par", 0))
	if par > 0:
		var used := program_bar.count() + (function_bar.count() if function_bar.visible else 0)
		return _stars_for(used, par, _hint_max_level)
	var stars := 3 if _fail_count == 0 else 2
	if _hint_max_level >= MAX_HINT_LEVEL:
		stars = mini(stars, HINT_STAR_CAP)
	return stars


## Speichert das Level; „perfekt“ = erster Versuch, 3 Sterne, keine Hilfe ab Stufe 2.
func _record_level(stars: int) -> void:
	if _is_exam() or LessonLaunchManager.is_custom_launch(_launch):
		return
	var task_id := str(_task.get("id", ""))
	var perfect := _fail_count == 0 and stars == 3 and _hint_max_level < 2 and int(_task.get("map", 0)) > 0
	var outcome := SaveManager.record_code_level(task_id, true, stars, perfect)
	if bool(outcome.get("bonus_ready", false)):
		_bonus_ready = true


## Meldet die Aufgabe dem Elternbericht („Programmieren genauer“); Wiederholungen und Prüfungen zählen nicht.
func _record_concept(solved: bool, after_demo: bool, stars: int) -> void:
	if _is_exam() or LessonLaunchManager.is_custom_launch(_launch) or _replay_level:
		return
	var first_try := solved and not after_demo and (_mode() == "predict" or (_attempts <= 1 and _fail_count == 0))
	AnalyticsManager.record_code_task(_grade, CodeConcepts.concept_for_task(_task), first_try, _attempts, _hint_max_level, after_demo, stars)


## Beendet die Aufgabe: zählt, markiert, feiert/tröstet und lädt die nächste.
func _finish_task(solved: bool, after_demo: bool = false) -> void:
	if _task_done or not _session_active:
		return
	_task_done = true
	_running = false
	_demo = false
	_input_locked = true
	back_button.disabled = false
	_set_commands_enabled(false)
	_update_run_button()
	run_button.visible = _mode() not in ["tap_path", "trace_path"]
	var run_id := _run_id
	var motion := board.motion_enabled
	var mode := _mode()
	var stars := 0
	if solved:
		stars = _compute_stars()
		_record_level(stars)
		if stars > 0:
			_stars_possible += 3
			_stars_total += stars
	_record_concept(solved, after_demo, stars)
	if solved:
		_correct += 1
		SFXManager.play_code("code_goal", "success")
		fill_image.texture = FILL_CHEER
		hint_label.text = "Super gemacht!"
		if mode in PROGRAM_MODES or mode in ["parsons", "tap_path", "trace_path"]:
			board.play_goal_celebration()
		if stars > 0 and not _is_exam():
			star_row.set_filled(stars)
			star_row.visible = true
			star_row.animate_in(motion)
			hint_label.text = "Super gemacht!" + ("  Perfekt!" if stars == 3 and _fail_count == 0 and _hint_max_level < 2 else "")
	else:
		_mistakes += 1
		if not after_demo:
			SFXManager.play_error()
		fill_image.texture = FILL_SAD if not after_demo else FILL_THINKING
		if mode == "predict" or _is_exam() or mode == "trace_path":
			hint_label.text = hint_label.text if not hint_label.text.is_empty() else "Fast! Schau dir den Weg noch einmal an."
	# Ein bereits gelöstes Level bleibt im Balken grün, auch wenn die Wiederholung misslingt.
	progress_tracker.mark(_index, solved or (_tracks_saved_progress() and _is_saved_solved(_index)))
	var use_badge := mode == "predict" or not solved and not after_demo and _is_exam()
	if use_badge:
		feedback_badge.texture = CHECK_ICON if solved else CROSS_ICON
		FillTheme.apply_icon_filter(feedback_badge, feedback_badge.texture)
		feedback_layer.visible = true
		feedback_badge.visible = true
		feedback_badge.pivot_offset = feedback_badge.size * 0.5
		feedback_badge.scale = Vector2(0.4, 0.4)
		var tween := create_tween()
		tween.tween_property(feedback_badge, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	task_finished.emit(solved)
	var pause := 1.7 if motion else 1.0
	if not solved:
		pause = 1.2
	await get_tree().create_timer(pause).timeout
	if not _run_alive(run_id):
		return
	feedback_layer.visible = false
	if _bonus_ready:
		_bonus_ready = false
		var owed := SaveManager.claim_code_bonus()
		if owed > 0:
			if SaveManager.is_minigames_enabled():
				await _show_bonus(owed)
				if not _run_alive(run_id):
					return
			else:
				# Wie Lektions- und Sticker-Münzen: still gutschreiben, nur ohne Anzeige.
				CoinManager.add_coins(owed * SaveManager.CODE_BONUS_COINS)
	_after_level_finished()


## Nach einem Level: Wiederholung → zurück zur Karte; sonst nächstes offenes Level
## oder das Abschnittsende.
func _after_level_finished() -> void:
	if _has_map():
		RewardManager.check_code_star_stickers(_grade)
		if _replay_level:
			_show_level_map(true)
			return
		var next_index := _next_unsolved_after(_index)
		if next_index >= 0:
			_load_task(next_index)
			return
		_finish_section()
		return
	if _index + 1 >= _tasks.size():
		_finish_section()
		return
	_load_task(_index + 1)


# ------------------------------------------------------------ Level-Karte und Bonus

func _show_level_map(from_finish: bool = false) -> void:
	if not _session_active and not from_finish and not result_overlay.visible:
		return
	if not _has_map() or _tutorial_active:
		return
	TTSManager.stop()
	var levels: Array[Dictionary] = []
	for task in _tasks:
		var task_id := str((task as Dictionary).get("id", ""))
		var state := SaveManager.get_code_level(task_id)
		levels.append({
			"id": task_id,
			"solved": bool(state.get("solved", false)),
			"stars": SaveManager.get_code_stars(task_id),
			"perfect": bool(state.get("perfect", false))
		})
	var title := str((_tasks[0] as Dictionary).get("section_title", "Level"))
	level_map.setup(title, levels, SaveManager.code_perfect_until_bonus())
	level_map.set_close_text("Zum Start" if from_finish else "Zurück")
	_map_from_finish = from_finish
	_map_prev_locked = _input_locked
	_input_locked = true
	_map_open = true
	result_overlay.visible = false
	level_map.open_map()


func _on_map_pressed() -> void:
	if _running or _tutorial_active or _map_open or not _session_active:
		return
	SFXManager.play_click()
	_show_level_map(false)


func _on_result_map_pressed() -> void:
	SFXManager.play_click()
	_show_level_map(true)


func _on_map_closed() -> void:
	level_map.close_map()
	_map_open = false
	if _map_from_finish:
		_leave_lesson()
		return
	_input_locked = _map_prev_locked
	if is_instance_valid(result_overlay) and not _session_active:
		result_overlay.visible = true


func _on_level_selected(index: int) -> void:
	if index < 0 or index >= _tasks.size():
		return
	level_map.close_map()
	_map_open = false
	var task_id := str((_tasks[index] as Dictionary).get("id", ""))
	_replay_level = bool(SaveManager.get_code_level(task_id).get("solved", false))
	if not _session_active:
		_session_active = true
		AnalyticsManager.start_session(SUBJECT_ID, _grade)
	result_overlay.visible = false
	_load_task(index)


func _on_build_requested() -> void:
	level_map.close_map()
	_map_open = false
	level_editor.open_editor()


func _on_editor_closed() -> void:
	_map_open = true
	level_map.open_map()


## Spielt ein selbst gebautes Level als eigene kleine Sitzung (ohne Sterne, Bonus oder Fortschritt).
func _on_my_level_play(level: Dictionary) -> void:
	_map_open = false
	level_map.close_map()
	var task := CodeLessonLoader.task_from_my_level(level)
	if task.is_empty():
		return
	_launch = {"mode": LessonLaunchManager.MODE_CUSTOM, "my_level": true, "task": task}
	_input_locked = false
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
	_start_section()


func _show_bonus(owed: int) -> void:
	var coins := owed * SaveManager.CODE_BONUS_COINS
	CoinManager.add_coins(coins)
	_bonus_waiting = true
	var perfect_total := maxi(1, int(SaveManager.get_code_perfect().get("rewarded", 1))) * SaveManager.CODE_BONUS_EVERY
	bonus_view.show_bonus(coins, perfect_total, coin_pill.get_global_rect().get_center(), board.motion_enabled)
	while _bonus_waiting and is_inside_tree():
		await get_tree().process_frame


func _on_bonus_continue() -> void:
	_bonus_waiting = false


func _finish_section() -> void:
	_session_active = false
	_running = false
	_input_locked = true
	_set_commands_enabled(false)
	back_button.disabled = false
	AnalyticsManager.end_session(SUBJECT_ID)
	var is_exam := FuehrerscheinManager.is_exam_launch(_launch)
	var is_module := FuehrerscheinManager.is_module_launch(_launch)
	var is_custom := LessonLaunchManager.is_custom_launch(_launch)
	var threshold_ratio := SUCCESS_RATIO
	if is_exam:
		threshold_ratio = _exam_pass_ratio()
	var threshold := mini(SUCCESS_THRESHOLD, int(ceil(float(_tasks.size()) * threshold_ratio)))
	if is_exam:
		threshold = int(ceil(float(_tasks.size()) * threshold_ratio))
	var mapped := _has_map()
	var done_count := SaveManager.get_code_solved_count(_task_ids()) if mapped else _correct
	var success := done_count >= threshold
	_section_finished = true
	if success:
		if is_exam:
			if FuehrerscheinManager.finish_launch(_launch, _correct, _tasks.size()):
				CoinManager.add_coins(1)
		else:
			AnalyticsManager.record_section_completed(SUBJECT_ID, _grade)
			RewardManager.record_section_completed(SUBJECT_ID, str(_task.get("section_id", "")), str(_task.get("section_title", "")), _grade)
			if not is_custom:
				var should_advance := true
				if is_module:
					var launch_index := int(_launch.get("section_index", -1))
					should_advance = launch_index < 0 or launch_index == SaveManager.get_section_index(SUBJECT_ID, _grade)
				if should_advance:
					SaveManager.advance_section(SUBJECT_ID, _grade)
			CoinManager.add_coins(1)
	result_fill.texture = FILL_CHEER if success else FILL_SAD
	result_title.text = "Super gemacht!" if success else "Das war knapp!"
	result_stats.text = "%d von %d geschafft" % [done_count, _tasks.size()]
	if is_exam:
		var scheme_id := str(_launch.get("scheme_id", ""))
		if success:
			result_title.text = "Prüfung bestanden!"
			result_message.text = "Dein Stempel ist verdient." if not FuehrerscheinManager.has_certificate(scheme_id, _grade) else "Dein Zertifikat ist bereit!"
		else:
			result_title.text = "Fast geschafft!"
			result_message.text = "Schau dir die Module noch einmal an und probier es erneut."
		menu_button.text = "Zum Pfad"
	elif bool(_launch.get("my_level", false)):
		result_title.text = "Dein Level geschafft!" if success else "Fast geschafft!"
		result_message.text = "Toll gebaut und gelöst!" if success else "Probier es noch einmal. Dein Level ist lösbar!"
		menu_button.text = "Zum Start"
	elif is_custom:
		result_title.text = "Eigene Lektion geschafft!" if success else "Das war knapp!"
		result_message.text = "Von Eltern oder aus dem Creator." if success else "Schau noch einmal genau hin und probier es erneut."
		menu_button.text = "Zu meinen Lektionen"
	else:
		if success:
			result_message.text = "Du hast eine Münze verdient!" if SaveManager.is_minigames_enabled() else "Weiter so!"
		else:
			result_message.text = "Nicht aufgeben – beim nächsten Mal klappt es!"
		var story_done := str(_task.get("section_story_done", "")).strip_edges()
		if success and not story_done.is_empty():
			result_message.text = story_done + " " + result_message.text
		if is_module:
			menu_button.text = "Zum Pfad"
	if mapped:
		var star_sum := 0
		for task_id in _task_ids():
			star_sum += SaveManager.get_code_stars(str(task_id))
		result_stats.text += "  ·  %d von %d Sternen" % [star_sum, _tasks.size() * 3]
	elif _stars_possible > 0:
		result_stats.text += "  ·  %d von %d Sternen" % [_stars_total, _stars_possible]
	result_map_button.visible = mapped
	restart_button.visible = true
	restart_button.text = "Nächster Abschnitt" if (success and mapped) else "Neue Aufgaben" if success and not is_exam else ("Prüfung wiederholen" if success else ("Nochmal prüfen" if is_exam else "Nochmal versuchen"))
	var accent := FillTheme.SUCCESS if success else FillTheme.YELLOW
	var text_color := FillTheme.WHITE if success else FillTheme.TEAL_DEEP
	CodeStyle.button(restart_button, accent, text_color, 22)
	FillTheme.style_button_text(restart_button, 21, text_color)
	CodeStyle.button(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	TTSManager.stop()
	result_overlay.visible = true
	result_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(result_overlay, "modulate:a", 1.0, 0.18)
	_present_sticker_unlock.call_deferred()


func _on_sticker_unlocked(sticker: Dictionary) -> void:
	_session_stickers.append(sticker.duplicate(true))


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
	SceneTransition.change_scene(MAIN_SCENE)


func _show_unavailable() -> void:
	_session_active = false
	_input_locked = true
	back_button.disabled = false
	_set_commands_enabled(false)
	result_fill.texture = FILL_SAD
	result_title.text = "Keine Aufgaben gefunden"
	result_stats.text = ""
	result_message.text = "Für diese Klassenstufe sind noch keine Programmieraufgaben hinterlegt."
	restart_button.visible = false
	CodeStyle.button(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0


func _set_commands_enabled(enabled: bool) -> void:
	var mode := _mode()
	var off := not enabled
	for key in palette_blocks:
		var block := palette_blocks[key] as CodeBlock
		if block != null and is_instance_valid(block):
			block.disabled = off or str(key).begins_with("chip_") and _parsons_used.has(int(str(key).trim_prefix("chip_")))
			block.drag_enabled = enabled and mode in PROGRAM_MODES
	for button in _prediction_buttons:
		if is_instance_valid(button):
			button.disabled = off
	undo_button.disabled = off
	clear_button.disabled = off
	run_button.disabled = off
	step_button.disabled = off
	_reset_button.disabled = off
	speed_button.disabled = false
	board.interactive = enabled and mode in ["tap_path", "trace_path"]
	if enabled and mode == "predict":
		run_button.disabled = _prediction.is_empty()
	_update_special_ui()
	if mode == "tap_path" or mode == "trace_path":
		return
	if enabled:
		return


# ------------------------------------------------------------ Tipp- und Spurmodus

func _on_board_cell_pressed(cell: Vector2i) -> void:
	if cell.x < 0 or cell.x >= GRID_SIZE or cell.y < 0 or cell.y >= GRID_SIZE:
		return
	_on_grid_cell_pressed(cell.y * GRID_SIZE + cell.x)


func _on_grid_cell_pressed(index: int) -> void:
	if _input_locked:
		return
	var mode := _mode()
	if mode == "tap_path":
		_on_tap_path_cell(index)
		return
	if mode != "trace_path":
		return
	if index < 0 or index >= GRID_SIZE * GRID_SIZE:
		return
	var cell := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
	if cell == board.fill_cell and _trace_index > 0 and cell == _trace_path[_trace_index - 1]:
		return
	if _trace_index >= _trace_path.size() or cell != _trace_path[_trace_index]:
		_trace_failed()
		return
	_trace_index += 1
	var collected: Array = [cell] if board.remaining.has(cell) else []
	SFXManager.play_click()
	var trace_run := _run_id
	_input_locked = true
	await board.animate_move([cell], "walk", collected)
	if not _run_alive(trace_run):
		return
	_sync_player_from_board()
	_input_locked = false
	if _trace_index >= _trace_path.size():
		_record_once(_attempts == 0)
		_finish_task(true)
	else:
		hint_label.text = "Weiter zum nächsten Feld."


func _trace_failed() -> void:
	SFXManager.play_error()
	_attempts += 1
	_fail_count += 1
	_record_once(false)
	hint_label.text = "Das ist nicht das nächste Feld. Tippe das Feld direkt neben Fill an."
	_trace_index = 1 if _trace_path.size() > 1 and _trace_path[0] == _sim.start_cell else 0
	board.reset_to_start()
	_sync_player_from_board()
	if _attempts >= MAX_ATTEMPTS:
		_offer_help()


func _on_tap_path_cell(index: int) -> void:
	if _input_locked or index < 0 or index >= GRID_SIZE * GRID_SIZE:
		return
	var cell := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
	if _selected_stone != "":
		_try_place_stone(cell)
		return
	if cell == _player_cell:
		return
	var delta := cell - _player_cell
	if absi(delta.x) + absi(delta.y) != 1:
		SFXManager.play_error()
		hint_label.text = "Tippe ein Feld direkt neben Fill an."
		_pulse_hint_label()
		return
	_sim.live_set_cell(_player_cell)
	var result := _sim.live_move(delta)
	if not bool(result.get("ok", false)):
		_show_blocked_hint(str(result.get("reason", "")))
		var crash_run := _run_id
		_input_locked = true
		await board.animate_crash(str(result.get("reason", "")), cell)
		if not _run_alive(crash_run):
			return
		_input_locked = false
		board.clear_marks()
		_update_tap_marks()
		return
	var path: Array[Vector2i] = []
	for step in (result.get("path", []) as Array):
		path.append(step)
	var collected: Array = result.get("collected", [])
	await _animate_tap_path(path, str(result.get("kind", "walk")), collected)


func _try_place_stone(cell: Vector2i) -> void:
	if not _is_adjacent(cell, _player_cell):
		SFXManager.play_error()
		hint_label.text = "Tippe ein Feld direkt neben Fill an."
		_pulse_hint_label()
		return
	_sim.live_set_cell(_player_cell)
	if _selected_stone == "ice":
		if not _water.has(cell) or _ice.has(cell):
			SFXManager.play_error()
			hint_label.text = "Der Eisstein braucht ein Wasserfeld."
			_pulse_hint_label()
			return
		if not _sim.live_place_ice(cell):
			return
		_selected_stone = ""
		SFXManager.play("click", -6.0)
		var ice_run := _run_id
		_input_locked = true
		await board.animate_place("ice", cell)
		if not _run_alive(ice_run):
			return
		_input_locked = false
		_update_special_ui()
		_update_tap_marks()
		hint_label.text = "Das Wasser ist jetzt Eis. Tippe darauf, um zu rutschen."
		return
	if _selected_stone == "jump":
		if not _sim.is_placeable_jump(cell):
			SFXManager.play_error()
			hint_label.text = "Dort kann der Sprungstein nicht liegen."
			_pulse_hint_label()
			return
		if not _sim.live_place_jump(cell):
			return
		_selected_stone = ""
		SFXManager.play("click", -6.0)
		var jump_run := _run_id
		_input_locked = true
		await board.animate_place("jump", cell)
		if not _run_alive(jump_run):
			return
		_input_locked = false
		_update_special_ui()
		_update_tap_marks()
		hint_label.text = "Der Sprungstein liegt. Tippe ihn an, um zu springen."


func _update_tap_marks() -> void:
	if _mode() != "tap_path":
		return
	var marks := {}
	for direction in CodeSimulator.FACING_VECTORS:
		var neighbor: Vector2i = _player_cell + direction
		if not _in_bounds(neighbor):
			continue
		if _selected_stone == "ice" and _water.has(neighbor) and not _ice.has(neighbor):
			marks[neighbor] = Color(0.35, 0.78, 1.0, 0.42)
		elif _selected_stone == "jump" and _sim.is_placeable_jump(neighbor):
			marks[neighbor] = Color(1.0, 0.85, 0.2, 0.42)
		elif _selected_stone == "" and _sim.is_walkable_now(neighbor):
			marks[neighbor] = Color(0.9, 1.0, 1.0, 0.34)
	board.set_marks(marks)


func _show_blocked_hint(reason: String) -> void:
	if reason == "wasser":
		if int(_inventory.get("ice", 0)) > 0:
			hint_label.text = "Wasser! Wähle den Eisstein und friere das Wasser ein."
		else:
			hint_label.text = "Wasser! Hier fehlt ein Eisstein."
	elif reason == "mauer":
		hint_label.text = "Da ist ein Hindernis. Tippe ein anderes Feld an."
	elif reason == "kein_landeplatz":
		hint_label.text = "Der Sprung braucht ein freies Landefeld."
	else:
		hint_label.text = "Da geht es nicht weiter."
	SFXManager.play_error()
	_pulse_hint_label()


func _animate_tap_path(path: Array[Vector2i], kind: String, collected: Array) -> void:
	if path.is_empty():
		return
	var run_id := _run_id
	_input_locked = true
	board.clear_marks()
	_update_facing_for_delta(path[0] - _player_cell)
	board.fill_facing = _player_facing
	SFXManager.play("click", -14.0)
	await board.animate_move(path, kind, collected)
	if not _run_alive(run_id):
		return
	_sync_player_from_board()
	_input_locked = false
	if _player_cell == _goal and _remaining_collectibles.is_empty():
		hint_label.text = "Super! Fill ist am Ziel."
		_record_once(true)
		_finish_task(true)
	else:
		_update_tap_marks()
		if _task_has_specials():
			hint_label.text = "Tippe das nächste Feld an."
		else:
			var distance := _shortest_distance(_player_cell, _goal)
			if distance == 1:
				hint_label.text = "Noch 1 Schritt bis zum Ziel."
			elif distance > 1:
				hint_label.text = "Noch %d Schritte bis zum Ziel." % distance
			else:
				hint_label.text = "Tippe ein Feld direkt neben Fill an."


func _update_facing_for_delta(delta: Vector2i) -> void:
	var step := Vector2i(signi(delta.x), signi(delta.y))
	var facing := CodeSimulator.FACING_VECTORS.find(step)
	if facing >= 0:
		_player_facing = facing
		_sim.live_set_facing(facing)


func _shortest_distance(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var queue: Array[Vector2i] = [from_cell]
	var distances := {from_cell: 0}
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		if current == to_cell:
			return int(distances[current])
		for direction in CodeSimulator.FACING_VECTORS:
			var next: Vector2i = current + direction
			if not _sim.is_walkable_now(next) or distances.has(next):
				continue
			distances[next] = int(distances[current]) + 1
			queue.append(next)
	return -1


# Dünne Hüllen um den Simulator (Tests und Werkzeuge nutzen sie).

func _in_bounds(cell: Vector2i) -> bool:
	return _sim.in_bounds(cell)


func _is_adjacent(first: Vector2i, second: Vector2i) -> bool:
	return absi(first.x - second.x) + absi(first.y - second.y) == 1


func _compute_move(from_cell: Vector2i, direction: Vector2i) -> Dictionary:
	return _sim.compute_move(from_cell, direction)


func _is_placeable_jump(cell: Vector2i) -> bool:
	_sim.live_set_cell(_player_cell)
	return _sim.is_placeable_jump(cell)


func _task_has_specials() -> bool:
	return _sim != null and _sim.has_specials()


# ------------------------------------------------------------ Texte

func _opening_message() -> String:
	if _index == 0 and _attempts == 0:
		var story := str(_task.get("section_story", "")).strip_edges()
		if not story.is_empty():
			return story
	return _initial_queue_hint()


func _hint_text() -> String:
	var hint := str(_task.get("hint", "")).strip_edges()
	if not hint.is_empty():
		return hint
	if _task_has_specials():
		if _mode() == "tap_path":
			return "Laufe zur Flussbank. Wähle unten den passenden Stein und tippe auf das Feld."
		return "Laufe zur Bank, lege den Stein ab und gehe dann vorwärts."
	match _mode():
		"collect":
			return "Sammle erst alle Zitronen und gehe dann zum Ziel."
		"debug":
			return "Prüfe jeden Befehl. Manchmal fehlt ein Schritt."
		"loop":
			return "Der Wiederhole-Block führt seine Befehle mehrmals aus. Tippe die Zahl, um sie zu ändern."
		"parsons":
			return "Tippe die Befehle in der richtigen Reihenfolge an."
		"predict":
			return "Lies das Programm und wähle, was passieren wird."
		"trace_path":
			return "Tippe den Weg Feld für Feld an."
		"tap_path":
			return "Tippe ein Feld direkt neben Fill an. Fill springt einen Stein weiter und dreht sich in die Richtung."
		_:
			return "Drehe Fill in die richtige Richtung und gehe Schritt für Schritt."


func _initial_queue_hint() -> String:
	if _task_has_specials() and _special_kinds().is_empty():
		return "Plane den Weg und starte dann das Programm."
	if _task_has_specials():
		if _mode() == "tap_path":
			return "Wähle einen Stein und tippe auf ein Feld direkt neben Fill."
		return "Lege zuerst den passenden Stein ab und starte dann das Programm."
	match _mode():
		"collect":
			return "Sammle %d Zitronen und erreiche das Ziel." % _remaining_collectibles.size()
		"debug":
			return "Das Programm hat einen Fehler. Repariere es und starte dann."
		"loop":
			return "Erreiche das Ziel mit wenigen Befehlen. Nutze den Wiederhole-Block."
		"parsons":
			return "Baue das Programm aus den vorgegebenen Teilen."
		"predict":
			return "Programm: %s. Was passiert?" % program_bar.describe()
		"trace_path":
			return "Tippe den Weg vom Start bis zum Ziel."
		"tap_path":
			return "Tippe die Steine an, bis Fill am Ziel ist."
		_:
			return "Baue dein Programm und drücke auf „Los!“."


func _speech_text() -> String:
	var spoken := str(_task.get("spoken", "")).strip_edges()
	if spoken.is_empty():
		spoken = str(_task.get("prompt", ""))
	var level := int(_task.get("level", 1))
	var text := "Stufe %d. %s" % [level, spoken]
	if _index == 0:
		var story := str(_task.get("section_story", "")).strip_edges()
		if not story.is_empty():
			text = story + " " + text
	return text


func _on_speak_task() -> void:
	var text := _speech_text()
	if not text.is_empty():
		TTSManager.speak(text, "de")


# ------------------------------------------------------------ Vorführungen

func _tutorial_applies() -> bool:
	if not _session_active or _is_exam() or _task_done:
		return false
	if _mode() not in PROGRAM_MODES:
		return false
	return not _applicable_concepts().is_empty()


func _applicable_concepts() -> Array:
	var concepts: Array = ["program"]
	if palette_blocks.has("left") or palette_blocks.has("right"):
		concepts.append("turn")
	if _mode() == "debug":
		concepts.append("edit")
	if _allow_loops() and palette_blocks.has("repeat"):
		concepts.append("repeat")
	if palette_blocks.has("until_goal"):
		concepts.append("until_goal")
	if palette_blocks.has("if"):
		concepts.append("if")
	if _sim != null and _sim.has_winter():
		concepts.append("winter")
	if palette_blocks.has("wait"):
		concepts.append("wait")
	if palette_blocks.has("place_ice") or palette_blocks.has("place_jump"):
		concepts.append("stones")
	if function_bar.visible and palette_blocks.has("call"):
		concepts.append("function")
	if step_button.visible:
		concepts.append("step")
	return concepts


## Das erste noch nicht gesehene Konzept dieser Aufgabe (oder "").
func _next_unseen_concept() -> String:
	var applicable := _applicable_concepts()
	for concept in TUTORIAL_ORDER:
		if applicable.has(concept) and not SaveManager.has_seen_code_tutorial(str(concept)):
			return str(concept)
	return ""


func _maybe_show_tutorial(run_id: int) -> void:
	if run_id != _run_id or not _session_active or _tutorial_active or tutorial.is_running():
		return
	if not SaveManager.is_code_tutorials_enabled() or not _tutorial_applies():
		return
	var concept := _next_unseen_concept()
	if concept.is_empty():
		return
	_play_tutorial(concept)


## „?“-Knopf: zeigt das fortgeschrittenste Konzept dieser Aufgabe noch einmal.
func _on_help_pressed() -> void:
	if _input_locked or _tutorial_active or not _session_active:
		return
	if not _tutorial_applies():
		hint_label.text = _hint_text()
		return
	SFXManager.play_click()
	var applicable := _applicable_concepts()
	var chosen := "program"
	for concept in TUTORIAL_ORDER:
		if applicable.has(concept):
			chosen = str(concept)
	_play_tutorial(chosen)


func _play_tutorial(concept: String) -> void:
	if tutorial.is_running():
		return
	var steps := _tutorial_steps(concept)
	if steps.is_empty():
		return
	_tutorial_active = true
	_input_locked = true
	TTSManager.stop()
	_tutorial_saved = {
		"concept": concept,
		"program": program_bar.get_program(),
		"function": function_bar.get_program() if function_bar.visible else [],
		"run_id": _run_id
	}
	SaveManager.mark_code_tutorial_seen(concept)
	program_bar.clear_selection()
	program_bar.set_program([])
	if function_bar.visible:
		function_bar.set_program([])
	board.reset_to_start()
	# Erst warten, bis die Oberfläche fertig angeordnet ist (beim ersten Start sonst falsche Größen).
	await get_tree().process_frame
	await get_tree().process_frame
	if not _tutorial_active:
		return
	tutorial.set_bubble_rect(speech_panel.get_global_rect())
	tutorial.play(steps, not SaveManager.is_reduced_motion())


func _on_tutorial_finished(_skipped: bool) -> void:
	if not _tutorial_active:
		return
	_tutorial_active = false
	var same_task := int(_tutorial_saved.get("run_id", -1)) == _run_id
	if is_inside_tree() and same_task:
		program_bar.clear_selection()
		program_bar.set_program(_tutorial_saved.get("program", []))
		if function_bar.visible:
			function_bar.set_program(_tutorial_saved.get("function", []))
		_on_bar_activated(program_bar)
		board.reset_to_start()
		_sync_player_from_board()
		_input_locked = false
		hint_label.text = _opening_message()
	_tutorial_saved = {}


func _tutorial_palette(key: String) -> Control:
	return palette_blocks.get(key) as Control


func _tutorial_steps(concept: String) -> Array:
	var absolute := str(_task.get("controls", "turn")) == "absolute"
	var first_key := "go_east" if absolute else "forward"
	var first_command: Dictionary = {"kind": "go", "dir": "east"} if absolute else {"kind": "forward"}
	var first_block := _tutorial_palette(first_key)
	var steps: Array = []
	match concept:
		"program":
			if first_block == null:
				return steps
			steps.append({
				"target": first_block,
				"say": "Tippe einen Pfeil an. Fill geht ein Feld in diese Richtung." if absolute else "Das sind die Befehle für Fill. Tippe einen an – oder zieh ihn in dein Programm.",
				"hold": 1.0
			})
			steps.append({
				"target": program_bar, "from": first_block,
				"say": "So kommt der Befehl in dein Programm.",
				"action": func() -> void: program_bar.add_command(first_command)
			})
			steps.append({"target": run_button, "say": "Mit „Los!“ läuft Fill dein Programm ab.", "hold": 1.0})
			steps.append({"target": board, "say": "Fill sammelt die Zitronen und geht zum Limonadenglas.", "hold": 1.2})
		"turn":
			var turn_block := _tutorial_palette("right")
			if turn_block == null:
				return steps
			steps.append({"target": turn_block, "say": "Mit diesen Pfeilen dreht sich Fill auf der Stelle.", "hold": 1.0})
			steps.append({
				"target": program_bar, "from": turn_block,
				"say": "Erst drehen, dann vorwärts gehen.",
				"action": func() -> void:
					program_bar.add_command({"kind": "right"})
					await board.animate_turn((board.fill_facing + 1) % 4)
			})
			steps.append({"target": board, "say": "Fill hat sich gedreht. Gegangen ist er noch nicht.", "hold": 1.2})
		"edit":
			steps.append({
				"target": program_bar,
				"say": "In diesem Programm steckt ein Fehler. Zum Glück kannst du es reparieren!",
				"action": func() -> void: program_bar.set_program(_tutorial_saved.get("program", [])),
				"hold": 1.0
			})
			steps.append({
				"target": func() -> Control: return program_bar.get_block([0]),
				"say": "Tippe einen Befehl an.",
				"action": func() -> void: program_bar.select_path([0]),
				"hold": 1.0
			})
			steps.append({"target": program_bar, "say": "Dann kannst du ihn tauschen, wegmachen oder davor etwas einfügen.", "hold": 1.4})
		"repeat":
			var repeat_block := _tutorial_palette("repeat")
			if repeat_block == null or first_block == null:
				return steps
			steps.append({"target": repeat_block, "say": "Der Wiederhole-Block macht dasselbe mehrmals.", "hold": 1.0})
			steps.append({
				"target": program_bar, "from": repeat_block,
				"say": "Leg ihn in dein Programm.",
				"action": func() -> void: program_bar.add_command({"kind": "repeat", "times": 2, "body": []})
			})
			steps.append({
				"target": program_bar, "from": first_block,
				"say": "Lege jetzt einen Befehl hinein.",
				"action": func() -> void: program_bar.add_command(first_command)
			})
			steps.append({
				"target": func() -> Control: return program_bar.get_header(0),
				"say": "Tippe die Zahl. So oft wird wiederholt.",
				"action": func() -> void:
					program_bar.set_times(0, 3)
					program_bar.finish_loop(0),
				"hold": 1.2
			})
		"until_goal":
			var until_block := _tutorial_palette("until_goal")
			if until_block == null or first_block == null:
				return steps
			steps.append({"target": until_block, "say": "Dieser Block wiederholt so lange, bis Fill am Limonadenglas ist.", "hold": 1.2})
			steps.append({
				"target": program_bar, "from": until_block,
				"say": "Leg ihn in dein Programm.",
				"action": func() -> void: program_bar.add_command({"kind": "until_goal", "body": []})
			})
			steps.append({
				"target": program_bar, "from": first_block,
				"say": "Dann kommt hinein, was Fill immer wieder tun soll.",
				"action": func() -> void:
					program_bar.add_command(first_command)
					program_bar.finish_loop(0)
			})
		"if":
			var if_block := _tutorial_palette("if")
			if if_block == null:
				return steps
			var cond_list: Array = _task.get("conditions", [])
			var demo_if := {"kind": "if", "cond": str(cond_list[0]) if not cond_list.is_empty() else "path_ahead", "then": [{"kind": "left"}], "else": [{"kind": "forward"}]}
			steps.append({"target": if_block, "say": "Der Wenn-Block schaut vor Fill. Je nachdem macht er etwas anderes.", "hold": 1.2})
			steps.append({
				"target": program_bar, "from": if_block,
				"say": "Tippe das erste Feld: Das ist die Frage, zum Beispiel „Ist da ein Busch?“.",
				"action": func() -> void: program_bar.add_command(demo_if.duplicate(true)),
				"hold": 1.4
			})
			steps.append({
				"target": program_bar,
				"say": "Bei „dann“ steht, was Fill tut, wenn die Antwort Ja ist. Bei „sonst“, wenn sie Nein ist. Tippe die Felder, um den Befehl zu wechseln.",
				"hold": 2.0
			})
		"winter":
			var lines: Array[String] = []
			if not _sim.keys.is_empty():
				lines.append("Der Schlüssel öffnet die Tür. Hol ihn zuerst, dann kommst du durch.")
			if not _sim.switches.is_empty():
				lines.append("Tritt auf den Schalter, dann erscheint die Brücke über das Wasser.")
			if not _sim.fox_path.is_empty():
				lines.append("Der Eisfuchs zieht nach jedem Schritt von Fill ein Feld weiter. Stoß nicht mit ihm zusammen!")
			for line in lines:
				steps.append({"target": board, "say": line, "hold": 2.2})
		"wait":
			var wait_block := _tutorial_palette("wait")
			if wait_block == null:
				return steps
			steps.append({"target": wait_block, "say": "Die Sanduhr heißt Warten. Fill bleibt stehen, der Eisfuchs zieht weiter.", "hold": 1.6})
			steps.append({
				"target": program_bar, "from": wait_block,
				"say": "So wartest du, bis der Fuchs den Weg frei macht.",
				"action": func() -> void: program_bar.add_command({"kind": "wait"})
			})
		"stones":
			var stone_key := "place_ice" if palette_blocks.has("place_ice") else "place_jump"
			var stone_block := _tutorial_palette(stone_key)
			if stone_block == null:
				return steps
			steps.append({
				"target": stone_block,
				"say": "Das ist ein Eisstein. Er macht aus Wasser Eis." if stone_key == "place_ice" else "Das ist ein Sprungstein. Fill springt darüber.",
				"hold": 1.0
			})
			steps.append({
				"target": program_bar, "from": stone_block,
				"say": "Der Stein liegt vor Fill. Lege ihn ins Programm, bevor Fill losläuft.",
				"action": func() -> void: program_bar.add_command({"kind": stone_key})
			})
		"function":
			var call_block := _tutorial_palette("call")
			if call_block == null or first_block == null:
				return steps
			steps.append({
				"target": function_bar,
				"say": "Das ist der Zauberspruch. Was sich wiederholt, kommt hierher.",
				"action": func() -> void: _on_bar_activated(function_bar),
				"hold": 1.0
			})
			steps.append({
				"target": function_bar, "from": first_block,
				"say": "Baue den Zauberspruch.",
				"action": func() -> void: function_bar.add_command(first_command)
			})
			steps.append({
				"target": program_bar, "from": call_block,
				"say": "Mit dem grünen Stern rufst du ihn auf – so oft du willst.",
				"action": func() -> void:
					_on_bar_activated(program_bar)
					program_bar.add_command({"kind": "call"})
			})
		"step":
			steps.append({
				"target": step_button,
				"say": "Mit „Schritt“ läuft dein Programm Befehl für Befehl. So findest du Fehler.",
				"hold": 1.4
			})
	return steps


## Glühbirne: Stufe 1 Text, Stufe 2 falscher Befehl, Stufe 3 erste Befehle vorgeben.
func _on_hint_pressed() -> void:
	if _input_locked or not _session_active:
		return
	SFXManager.play_code("code_hint", "")
	var program_mode: bool = _mode() in PROGRAM_MODES
	var max_level := MAX_HINT_LEVEL if (program_mode and not _is_exam() and not _has_conditions()) else 1
	if _function_limit() > 0:
		max_level = mini(max_level, 2)
	var next_level := mini(_hint_level + 1, max_level)
	if next_level == _hint_level and _hint_level > 0:
		_on_speak_hint()
		return
	if next_level == 1 or not program_mode:
		_hint_level = maxi(_hint_level, 1)
		_hint_max_level = maxi(_hint_max_level, 1)
		_on_speak_hint()
		return
	SFXManager.play_click()
	_hint_level = next_level
	_hint_max_level = maxi(_hint_max_level, next_level)
	if next_level == 2:
		_apply_hint_level_2()
	else:
		_apply_hint_level_3()


## Stufe 2: Der erste Befehl, der nicht zu einer Lösung passt, pulsiert orange.
func _apply_hint_level_2() -> void:
	program_bar.clear_hint()
	var program := program_bar.get_program()
	if program.is_empty():
		hint_label.text = "Fang mit dem ersten Befehl an. " + _hint_text()
		_pulse_hint_label()
		return
	var path := _first_wrong_path(program)
	if path.is_empty():
		hint_label.text = "Bisher stimmt alles. Es fehlt noch etwas am Ende."
		program_bar.set_cursor(-1, program.size())
	else:
		program_bar.mark_hint(path)
		hint_label.text = "Dieser Befehl stimmt noch nicht. Tippe ihn an und ändere ihn."
	_pulse_hint_label()
	if SaveManager.is_tts_autoplay():
		TTSManager.speak(hint_label.text, "de")


func _first_wrong_path(program: Array) -> Array:
	var normalized := CodeSimulator.normalize_program(program)
	var loops_on := bool(_task.get("loops", true))
	var absolute := str(_task.get("controls", "turn")) == "absolute"
	if not _task_has_specials() and _function_limit() == 0 and _sim.function_body.is_empty():
		return _sim.first_off_track(normalized, int(_task.get("max_commands", 8)), loops_on, absolute)
	# Mit Spezialsteinen oder Zauberspruch: Vergleich mit der gespeicherten Lösung.
	var solution := _solution_program()
	for index in normalized.size():
		if index >= solution.size():
			return [index]
		if CodeSimulator.canonical(normalized[index]) != CodeSimulator.canonical(solution[index]):
			return [index]
	return []


## Stufe 3: Fill legt die ersten Befehle der Lösung hin (mit „Zurück“ rücknehmbar).
func _apply_hint_level_3() -> void:
	var solution := _solution_program()
	if solution.is_empty():
		hint_label.text = "Probiere es selbst weiter. Du schaffst das!"
		return
	var given := maxi(1, int(solution.size() / 2))
	var first: Array = solution.slice(0, given)
	if CodeSimulator.count_commands(first) > int(program_bar.limit):
		first = solution.slice(0, 1)
	if program_bar.replace_program(first):
		hint_label.text = "Fill hat die ersten Befehle hingelegt. Mach du den Rest!"
		_pulse_hint_label()
		if SaveManager.is_tts_autoplay():
			TTSManager.speak(hint_label.text, "de")


func _on_speak_hint() -> void:
	var hint := _hint_text()
	if not hint.is_empty():
		hint_label.text = hint
		TTSManager.speak("Tipp. " + hint, "de")


func _on_restart_pressed() -> void:
	SFXManager.play_click()
	_start_section()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		handle_back_request()


## Android-System-Zurück (Geste/Taste): schließt offene Dialoge/Karten und
## verhält sich sonst wie der Zurück-Button (Bestätigung bzw. zurück zu Home).
func handle_back_request() -> void:
	if is_instance_valid(_sticker_unlock_view):
		_clear_sticker_unlock()
		return
	if is_instance_valid(_exit_overlay):
		_close_exit_overlay()
		return
	if _tutorial_active:
		tutorial.cancel()
		_on_tutorial_finished(true)
	if level_editor != null and level_editor.visible:
		level_editor.call("_on_back_pressed")
		return
	if _map_open and level_map != null and level_map.visible:
		_on_map_closed()
		return
	if _running or _bonus_waiting:
		return
	_on_back_pressed()


func _on_back_pressed() -> void:
	if _running:
		return
	if _session_active:
		_show_exit_confirm()
		return
	SFXManager.play_click()
	_leave_lesson()


func _show_exit_confirm() -> void:
	if is_instance_valid(_exit_overlay):
		return
	TTSManager.stop()
	var overlay := Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 90
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.58)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(540, 0)
	panel.add_theme_stylebox_override("panel", CodeStyle.paper(10, 22, 18))
	CodeStyle.tape(panel, CodeStyle.TAPE_TEAL, 13)
	center.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)
	var title := Label.new()
	title.text = "Runde beenden?"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(title, 25, FillTheme.TEAL_DEEP)
	box.add_child(title)
	var message := Label.new()
	message.text = "Dein Programm und der Fortschritt dieser Runde gehen verloren."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(message, 16, CodeStyle.PRINT, false)
	box.add_child(message)
	var keep := Button.new()
	keep.text = "Weiterlernen"
	keep.custom_minimum_size = Vector2(0, 64)
	keep.focus_mode = Control.FOCUS_ALL
	keep.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(keep, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(keep, 18, FillTheme.WHITE)
	keep.pressed.connect(_on_exit_keep)
	box.add_child(keep)
	var leave := Button.new()
	leave.text = "Beenden"
	leave.custom_minimum_size = Vector2(0, 64)
	leave.focus_mode = Control.FOCUS_ALL
	leave.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	CodeStyle.button(leave, FillTheme.ERROR, FillTheme.WHITE, 18)
	FillTheme.style_button_text(leave, 18, FillTheme.WHITE)
	leave.pressed.connect(_on_exit_confirmed)
	box.add_child(leave)
	if _modal_layer != null:
		_modal_layer.add_child(overlay)
	else:
		add_child(overlay)
	_exit_overlay = overlay


func _close_exit_overlay() -> void:
	if is_instance_valid(_exit_overlay):
		if _exit_overlay.is_inside_tree():
			_exit_overlay.queue_free()
		else:
			_exit_overlay.free()
	_exit_overlay = null


func _on_exit_keep() -> void:
	SFXManager.play_click()
	_close_exit_overlay()


func _on_exit_confirmed() -> void:
	SFXManager.play_click()
	_close_exit_overlay()
	_leave_lesson()


func _on_menu_pressed() -> void:
	SFXManager.play_click()
	_leave_lesson()


func _leave_lesson() -> void:
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
		_session_active = false
	TTSManager.stop()
	if LessonLaunchManager.is_custom_launch(_launch):
		SceneTransition.change_scene(MAIN_SCENE)
		return
	if not _launch.is_empty():
		FuehrerscheinManager.active_scheme_id = str(_launch.get("scheme_id", "code"))
		SceneTransition.change_scene(FuehrerscheinManager.get_view_scene_path())
		return
	SceneTransition.change_scene(MAIN_SCENE)


func _exam_pass_ratio() -> float:
	var scheme_id := str(_launch.get("scheme_id", ""))
	var level := FuehrerscheinManager.get_level(scheme_id, int(_launch.get("grade", _grade)))
	var exam_value: Variant = level.get("exam", {})
	if exam_value is Dictionary:
		return clampf(float((exam_value as Dictionary).get("pass_ratio", SUCCESS_RATIO)), 0.1, 1.0)
	return SUCCESS_RATIO


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	if coin_pill == null:
		return
	coin_pill.visible = SaveManager.is_minigames_enabled()
	if not coin_pill.visible:
		coin_pill.scale = Vector2.ONE
		return
	coin_pill.pivot_offset = coin_pill.size * 0.5
	var tween := create_tween()
	tween.tween_property(coin_pill, "scale", Vector2(1.06, 1.06), 0.09)
	tween.tween_property(coin_pill, "scale", Vector2.ONE, 0.16)


func _on_tts_unavailable(reason: String) -> void:
	if reason == "tts_disabled":
		return
	SFXManager.play_pop()
	_pulse_hint_label()


func _pulse_hint_label() -> void:
	hint_label.pivot_offset = hint_label.size * 0.5
	var tween := create_tween()
	tween.tween_property(hint_label, "scale", Vector2(1.02, 1.02), 0.12)
	tween.parallel().tween_property(hint_label, "modulate", Color("#F2A900"), 0.12)
	tween.tween_property(hint_label, "scale", Vector2.ONE, 0.18)
	tween.parallel().tween_property(hint_label, "modulate", Color.WHITE, 0.18)
