class_name CodeRunner
extends Control

const MAIN_SCENE := "res://main.tscn"
const SUBJECT_ID := "fill_code"
const GRID_SIZE := 5
const SUCCESS_RATIO := 0.6
const SUCCESS_THRESHOLD := 6
const MAX_PROGRAM_COMMANDS := 20
const REPEAT_CYCLES := [1, 2, 3, 4]
const FACING_NAMES := ["east", "south", "west", "north"]
const FACING_GLYPHS := ["→", "↓", "←", "↑"]
const FACING_VECTORS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]

const FILL_THINKING := preload("res://assets/mascot/fill_thinking.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")
const CHECK_ICON := preload("res://assets/ui/icon_check.png")
const CROSS_ICON := preload("res://assets/ui/icon_cross.png")

var _subject: Dictionary = {}
var _grade := 0
var _tasks: Array[Dictionary] = []
var _task: Dictionary = {}
var _index := 0
var _correct := 0
var _mistakes := 0
var _session_active := false
var _input_locked := false
var _running := false
var _start_cell := Vector2i.ZERO
var _goal := Vector2i.ZERO
var _player_cell := Vector2i.ZERO
var _start_facing := 0
var _player_facing := 0
var _walls: Dictionary = {}
var _collectibles: Dictionary = {}
var _remaining_collectibles: Dictionary = {}
var _commands: Array[Dictionary] = []
var _repeat_pending := 1
var _grid_cells: Array[PanelContainer] = []
var _grid_labels: Array[Label] = []
var _grid_buttons: Array[Button] = []
var _parsons_root: Control
var _parsons_tray: HFlowContainer
var _parsons_chips: Array[Dictionary] = []
var _parsons_buttons: Array[Button] = []
var _parsons_used: Array[int] = []
var _prediction_root: Control
var _prediction_buttons: Array[Button] = []
var _prediction := ""
var _last_outcome := ""
var _trace_path: Array[Vector2i] = []
var _trace_index := 0
var _trace_trail: Dictionary = {}

@onready var back_button: Button = $RootMargin/VBox/TopBar/BackButton
@onready var subject_label: Label = $RootMargin/VBox/TopBar/TitleBox/SubjectLabel
@onready var task_counter: Label = $RootMargin/VBox/TopBar/TitleBox/TaskCounter
@onready var progress_tracker: ProgressTracker = $RootMargin/VBox/TopBar/ProgressPill/Row/ProgressTracker
@onready var progress_label: Label = $RootMargin/VBox/TopBar/ProgressPill/Row/ProgressLabel
@onready var coin_pill: PanelContainer = $RootMargin/VBox/TopBar/CoinPill
@onready var coin_label: Label = $RootMargin/VBox/TopBar/CoinPill/CoinRow/CoinLabel
@onready var prompt_card: PanelContainer = $RootMargin/VBox/Content/TaskColumn/PromptCard
@onready var prompt_label: Label = $RootMargin/VBox/Content/TaskColumn/PromptCard/Prompt
@onready var grid_card: PanelContainer = $RootMargin/VBox/Content/TaskColumn/GridCard
@onready var grid_container: GridContainer = $RootMargin/VBox/Content/TaskColumn/GridCard/GridCenter/Grid
@onready var queue_card: PanelContainer = $RootMargin/VBox/Content/TaskColumn/QueueCard
@onready var command_chips: HFlowContainer = $RootMargin/VBox/Content/TaskColumn/QueueCard/VBox/Scroll/Chips
@onready var queue_hint: Label = $RootMargin/VBox/Content/TaskColumn/QueueCard/VBox/QueueHint
@onready var fill_image: TextureRect = $RootMargin/VBox/Content/SideColumn/FillImage
@onready var hint_label: Label = $RootMargin/VBox/Content/SideColumn/HintLabel
@onready var speak_button: SpeakerButton = $RootMargin/VBox/Content/SideColumn/SpeakRow/SpeakButton
@onready var hint_button: SpeakerButton = $RootMargin/VBox/Content/SideColumn/SpeakRow/HintButton
@onready var forward_button: Button = $RootMargin/VBox/Content/SideColumn/ForwardButton
@onready var left_button: Button = $RootMargin/VBox/Content/SideColumn/TurnRow/LeftButton
@onready var right_button: Button = $RootMargin/VBox/Content/SideColumn/TurnRow/RightButton
@onready var loop_button: Button = $RootMargin/VBox/Content/SideColumn/LoopButton
@onready var undo_button: Button = $RootMargin/VBox/Content/SideColumn/EditRow/UndoButton
@onready var clear_button: Button = $RootMargin/VBox/Content/SideColumn/EditRow/ClearButton
@onready var run_button: Button = $RootMargin/VBox/Content/SideColumn/RunButton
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
	_style_ui()
	_build_grid()
	back_button.pressed.connect(_on_back_pressed)
	forward_button.pressed.connect(_on_add_forward)
	left_button.pressed.connect(_on_add_left)
	right_button.pressed.connect(_on_add_right)
	loop_button.pressed.connect(_on_loop_pressed)
	undo_button.pressed.connect(_on_undo_pressed)
	clear_button.pressed.connect(_on_clear_pressed)
	run_button.pressed.connect(_on_run_pressed)
	speak_button.speak_requested.connect(_on_speak_task)
	hint_button.speak_requested.connect(_on_speak_hint)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	restart_button.pressed.connect(_on_restart_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	CoinManager.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(CoinManager.get_coins())
	_start_section()


func _style_ui() -> void:
	subject_label.text = "Programmieren"
	FillTheme.style_title(subject_label, 22, FillTheme.TEAL_DEEP)
	FillTheme.style_label(task_counter, 13, FillTheme.MUTED, false)
	FillTheme.style_title(progress_label, 17, FillTheme.TEAL_DEEP)
	FillTheme.style_title(prompt_label, 27, FillTheme.INK)
	var card_style := FillTheme.rounded_style(FillTheme.WHITE, 22, 14, 8)
	card_style.shadow_color = Color(0.04, 0.15, 0.18, 0.12)
	card_style.shadow_size = 6
	card_style.shadow_offset = Vector2(0, 3)
	prompt_card.add_theme_stylebox_override("panel", card_style)
	grid_card.add_theme_stylebox_override("panel", card_style)
	queue_card.add_theme_stylebox_override("panel", card_style)
	FillTheme.style_label(queue_hint, 14, FillTheme.MUTED, false)
	FillTheme.style_label(hint_label, 15, FillTheme.MUTED, false)
	FillTheme.style_title(result_title, 32, FillTheme.TEAL_DEEP)
	FillTheme.style_title(result_stats, 24, FillTheme.INK)
	FillTheme.style_label(result_message, 17, FillTheme.MUTED, false)
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 24)
	FillTheme.style_button_text(back_button, 20, FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(forward_button, FillTheme.TEAL_DEEP, FillTheme.WHITE, 20)
	FillTheme.style_button_text(forward_button, 22, FillTheme.WHITE)
	FillTheme.apply_button_skin(left_button, FillTheme.WHITE, FillTheme.INK, 18)
	FillTheme.style_button_text(left_button, 19, FillTheme.INK)
	FillTheme.apply_button_skin(right_button, FillTheme.WHITE, FillTheme.INK, 18)
	FillTheme.style_button_text(right_button, 19, FillTheme.INK)
	FillTheme.apply_button_skin(loop_button, FillTheme.WHITE, FillTheme.INK, 18)
	FillTheme.style_button_text(loop_button, 19, FillTheme.INK)
	FillTheme.apply_button_skin(undo_button, Color("#E4E9EC"), FillTheme.INK, 18)
	FillTheme.style_button_text(undo_button, 17, FillTheme.INK)
	FillTheme.apply_button_skin(clear_button, Color("#E4E9EC"), FillTheme.INK, 18)
	FillTheme.style_button_text(clear_button, 17, FillTheme.INK)
	FillTheme.apply_button_skin(run_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(run_button, 23, FillTheme.WHITE)
	FillTheme.apply_button_skin(restart_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(restart_button, 21, FillTheme.WHITE)
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	fill_image.texture = FILL_THINKING
	feedback_layer.visible = false
	result_overlay.visible = false


func _build_grid() -> void:
	for child in grid_container.get_children():
		child.queue_free()
	_grid_cells.clear()
	_grid_labels.clear()
	_grid_buttons.clear()
	for index in GRID_SIZE * GRID_SIZE:
		var cell := PanelContainer.new()
		cell.custom_minimum_size = Vector2(64, 64)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", FillTheme.bold_font())
		label.add_theme_font_size_override("font_size", 30)
		cell.add_child(label)
		grid_container.add_child(cell)
		_grid_cells.append(cell)
		_grid_labels.append(label)


func _start_section() -> void:
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
	_session_active = false
	_running = false
	_input_locked = false
	_grade = SaveManager.get_selected_grade()
	if not SubjectRegistry.is_grade_supported(SUBJECT_ID, _grade):
		_grade = SubjectRegistry.nearest_supported_grade(SUBJECT_ID, _grade)
	var section_count := CodeLessonLoader.get_section_count(_grade)
	var preferred_section := SaveManager.get_section_index(SUBJECT_ID, _grade)
	if section_count > 0:
		preferred_section = posmod(preferred_section, section_count)
	_tasks = CodeLessonLoader.load_tasks(_grade, preferred_section)
	_index = 0
	_correct = 0
	_mistakes = 0
	result_overlay.visible = false
	if _tasks.is_empty():
		_show_unavailable()
		return
	progress_tracker.setup(_tasks.size())
	_session_active = true
	AnalyticsManager.start_session(SUBJECT_ID)
	AnalyticsManager.record_section_started(SUBJECT_ID)
	_load_task(0)


func _load_task(task_index: int) -> void:
	TTSManager.stop()
	_index = task_index
	_task = _tasks[_index].duplicate(true)
	_start_cell = _task.get("start", Vector2i.ZERO)
	_goal = _task.get("goal", Vector2i.ZERO)
	_start_facing = _facing_index(str(_task.get("facing", "east")))
	_player_cell = _start_cell
	_player_facing = _start_facing
	_walls.clear()
	var walls_value: Variant = _task.get("walls", [])
	if walls_value is Array:
		for wall in walls_value:
			if wall is Vector2i:
				_walls[wall] = true
	_collectibles.clear()
	_remaining_collectibles.clear()
	var collectibles_value: Variant = _task.get("collectibles", [])
	if collectibles_value is Array:
		for collectible in collectibles_value:
			if collectible is Vector2i and collectible != _start_cell and collectible != _goal and not _walls.has(collectible):
				_collectibles[collectible] = true
				_remaining_collectibles[collectible] = true
	_commands.clear()
	_clear_mode_ui()
	_prediction = ""
	_last_outcome = ""
	_trace_path.clear()
	_trace_index = 0
	_trace_trail.clear()
	var task_mode := str(_task.get("mode", "move"))
	if task_mode == "parsons":
		var chips_value: Variant = _task.get("chips", [])
		if chips_value is Array:
			for chip in chips_value:
				if chip is Dictionary:
					_parsons_chips.append((chip as Dictionary).duplicate(true))
	elif task_mode == "trace_path":
		var path_value: Variant = _task.get("path", [])
		if path_value is Array:
			for cell in path_value:
				if cell is Vector2i:
					_trace_path.append(cell)
	var queue_title := queue_card.get_node_or_null("VBox/QueueTitle") as Label
	var queue_scroll := queue_card.get_node_or_null("VBox/Scroll") as ScrollContainer
	if queue_title != null:
		queue_title.text = "Weg" if task_mode == "trace_path" else ("Was passiert?" if task_mode == "predict" else ("Baue das Programm" if task_mode == "parsons" else "Dein Programm"))
	if queue_scroll != null:
		queue_scroll.visible = task_mode != "trace_path"
	if task_mode == "debug" or task_mode == "predict":
		var initial_value: Variant = _task.get("initial_commands", [])
		if initial_value is Array:
			for raw_command in initial_value:
				if raw_command is Dictionary:
					var kind := str((raw_command as Dictionary).get("kind", "forward"))
					if kind == "forward" or kind == "left" or kind == "right":
						_commands.append({
							"kind": kind,
							"repeat": clampi(int((raw_command as Dictionary).get("repeat", 1)), 1, 4)
						})
	_repeat_pending = 1
	_input_locked = false
	_running = false
	back_button.disabled = false
	feedback_layer.visible = false
	fill_image.texture = FILL_THINKING
	prompt_label.text = str(_task.get("prompt", "Bringe Fill zum Ziel."))
	hint_label.text = _hint_text()
	var level := int(_task.get("level", 1))
	task_counter.text = "Stufe %d · Aufgabe %d von %d" % [level, _index + 1, _tasks.size()]
	progress_tracker.set_current(_index)
	progress_label.text = "%d/%d" % [_index + 1, _tasks.size()]
	_paint_grid()
	_rebuild_mode_chips()
	_update_loop_button()
	_set_commands_enabled(true)
	queue_hint.text = _initial_queue_hint()


func _rebuild_mode_chips() -> void:
	var mode := str(_task.get("mode", "move"))
	if mode == "parsons":
		_rebuild_parsons_chips()
	elif mode == "predict":
		_rebuild_prediction_chips()
	else:
		_rebuild_command_chips()


func _rebuild_parsons_chips() -> void:
	_parsons_buttons.clear()
	for child in command_chips.get_children():
		command_chips.remove_child(child)
		child.queue_free()
	for index in _parsons_chips.size():
		var chip: Dictionary = _parsons_chips[index]
		var button := Button.new()
		button.text = _command_label(str(chip.get("kind", "forward")), int(chip.get("repeat", 1)))
		button.custom_minimum_size = Vector2(0, 36)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 12)
		FillTheme.style_button_text(button, 14, FillTheme.INK)
		if _parsons_used.has(index):
			button.disabled = true
			button.modulate = Color(1, 1, 1, 0.35)
		button.pressed.connect(_on_parsons_chip_pressed.bind(index))
		command_chips.add_child(button)
		_parsons_buttons.append(button)


func _rebuild_prediction_chips() -> void:
	_prediction_buttons.clear()
	for child in command_chips.get_children():
		command_chips.remove_child(child)
		child.queue_free()
	var choices: Variant = _task.get("choices", [])
	if not (choices is Array):
		return
	for choice in choices:
		var value := str(choice)
		var button := Button.new()
		button.text = value
		button.custom_minimum_size = Vector2(0, 38)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		var selected := value == _prediction
		FillTheme.apply_button_skin(button, FillTheme.YELLOW if selected else FillTheme.WHITE, FillTheme.TEAL_DEEP if selected else FillTheme.INK, 12)
		FillTheme.style_button_text(button, 14, FillTheme.TEAL_DEEP if selected else FillTheme.INK)
		button.pressed.connect(_on_prediction_selected.bind(value))
		command_chips.add_child(button)
		_prediction_buttons.append(button)


func _clear_mode_ui() -> void:
	_parsons_chips.clear()
	_parsons_used.clear()
	_parsons_buttons.clear()
	_prediction_buttons.clear()
	if is_instance_valid(_parsons_root):
		_parsons_root.queue_free()
	_parsons_root = null
	if is_instance_valid(_prediction_root):
		_prediction_root.queue_free()
	_prediction_root = null
	for button in _grid_buttons:
		if is_instance_valid(button):
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE


func _build_parsons_ui() -> void:
	if _parsons_chips.is_empty():
		return
	var parent := queue_card.get_node("VBox") as VBoxContainer
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.text = "Baue das Programm:"
	FillTheme.style_label(label, 14, FillTheme.MUTED, true)
	root.add_child(label)
	var tray := HFlowContainer.new()
	tray.add_theme_constant_override("h_separation", 8)
	tray.add_theme_constant_override("v_separation", 4)
	root.add_child(tray)
	parent.add_child(root)
	parent.move_child(root, 1)
	_parsons_root = root
	_parsons_tray = tray
	for index in _parsons_chips.size():
		var chip: Dictionary = _parsons_chips[index]
		var button := Button.new()
		button.text = _command_label(str(chip.get("kind", "forward")), int(chip.get("repeat", 1)))
		button.custom_minimum_size = Vector2(0, 40)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 12)
		FillTheme.style_button_text(button, 15, FillTheme.INK)
		button.pressed.connect(_on_parsons_chip_pressed.bind(index))
		tray.add_child(button)
		_parsons_buttons.append(button)


func _on_parsons_chip_pressed(index: int) -> void:
	if _input_locked or str(_task.get("mode", "move")) != "parsons":
		return
	if index < 0 or index >= _parsons_chips.size() or _parsons_used.has(index):
		return
	var limit := int(_task.get("max_commands", 20))
	if _commands.size() >= limit:
		SFXManager.play_error()
		return
	_parsons_used.append(index)
	var chip: Dictionary = _parsons_chips[index]
	_commands.append({"kind": str(chip.get("kind", "forward")), "repeat": clampi(int(chip.get("repeat", 1)), 1, 4)})
	var button := _parsons_buttons[index]
	button.disabled = true
	button.modulate = Color(1, 1, 1, 0.35)
	_rebuild_parsons_chips()
	SFXManager.play_click()
	queue_hint.text = "Noch %d Teile übrig." % maxi(0, _parsons_chips.size() - _parsons_used.size())


func _restore_parsons() -> void:
	if _input_locked:
		return
	_commands.clear()
	_parsons_used.clear()
	for button in _parsons_buttons:
		if is_instance_valid(button):
			button.disabled = false
			button.modulate = Color.WHITE
	_rebuild_parsons_chips()
	SFXManager.play_click()
	queue_hint.text = "Baue das Programm aus den vorgegebenen Teilen."


func _build_prediction_ui(choices: Array) -> void:
	if choices.is_empty():
		return
	var parent := queue_card.get_node("VBox") as VBoxContainer
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	var label := Label.new()
	label.text = "Was passiert?"
	FillTheme.style_label(label, 14, FillTheme.MUTED, true)
	root.add_child(label)
	var row := HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	root.add_child(row)
	parent.add_child(root)
	parent.move_child(root, 1)
	_prediction_root = root
	for choice in choices:
		var value := str(choice)
		var button := Button.new()
		button.text = value
		button.custom_minimum_size = Vector2(0, 40)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 12)
		FillTheme.style_button_text(button, 15, FillTheme.INK)
		button.pressed.connect(_on_prediction_selected.bind(value))
		row.add_child(button)
		_prediction_buttons.append(button)


func _on_prediction_selected(value: String) -> void:
	if _input_locked:
		return
	_prediction = value
	_rebuild_prediction_chips()
	if run_button != null:
		run_button.disabled = false
	SFXManager.play_click()
	queue_hint.text = "Vorhersage: %s. Starte jetzt das Programm." % value


func _on_grid_cell_pressed(index: int) -> void:
	if _input_locked or str(_task.get("mode", "move")) != "trace_path":
		return
	if index < 0 or index < 0:
		return
	var cell := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
	if _trace_index >= _trace_path.size() or cell != _trace_path[_trace_index]:
		SFXManager.play_error()
		queue_hint.text = "Das ist nicht das nächste Feld."
		_finish_attempt(false)
		return
	_trace_index += 1
	_trace_trail[cell] = true
	SFXManager.play_click()
	_paint_grid()
	if _trace_index >= _trace_path.size():
		_finish_attempt(true)
	else:
		queue_hint.text = "Weiter zum nächsten Feld."


func _paint_grid() -> void:
	for index in _grid_cells.size():
		var cell_pos := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
		var style: StyleBoxFlat
		var text := ""
		var font_color := FillTheme.TEAL_DEEP
		if _walls.has(cell_pos):
			style = FillTheme.rounded_style(FillTheme.TEAL_DEEP, 14, 4, 4)
			text = "×"
			font_color = FillTheme.WHITE
		elif cell_pos == _goal:
			style = FillTheme.rounded_style(Color("#C8F5C9"), 14, 4, 4)
			text = "✓"
			font_color = Color("#2E7D32")
		elif _collectibles.has(cell_pos):
			style = FillTheme.rounded_style(Color("#FFF4C2"), 14, 4, 4)
			if _remaining_collectibles.has(cell_pos):
				text = "★"
				font_color = Color("#C99A00")
		else:
			style = FillTheme.rounded_style(FillTheme.WHITE, 14, 4, 4)
		if _trace_trail.has(cell_pos):
			style = FillTheme.rounded_style(Color("#B2EBF2"), 14, 4, 4)
		if cell_pos == _player_cell:
			style = FillTheme.rounded_style(FillTheme.YELLOW, 14, 4, 4)
			text = str(FACING_GLYPHS[_player_facing])
			font_color = FillTheme.TEAL_DEEP
		style.border_color = FillTheme.TEAL_DEEP
		style.border_width_left = 2
		style.border_width_right = 2
		style.border_width_top = 2
		style.border_width_bottom = 2
		var panel := _grid_cells[index]
		var label := _grid_labels[index]
		panel.add_theme_stylebox_override("panel", style)
		label.text = text
		label.add_theme_color_override("font_color", font_color)


func _rebuild_command_chips() -> void:
	for child in command_chips.get_children():
		command_chips.remove_child(child)
		child.queue_free()
	if _commands.is_empty():
		var empty_label := Label.new()
		empty_label.text = "Noch keine Befehle."
		FillTheme.style_label(empty_label, 15, FillTheme.MUTED, false)
		command_chips.add_child(empty_label)
		return
	for command in _commands:
		var kind := str(command.get("kind", "forward"))
		var repeat := int(command.get("repeat", 1))
		var chip := PanelContainer.new()
		chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var background := Color("#E6F8F8")
		if kind == "forward":
			background = Color("#D8F0FF")
		elif repeat > 1:
			background = FillTheme.YELLOW
		chip.add_theme_stylebox_override("panel", FillTheme.rounded_style(background, 12, 10, 5))
		var label := Label.new()
		label.text = _command_label(kind, repeat)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		FillTheme.style_label(label, 15, FillTheme.TEAL_DEEP, true)
		chip.add_child(label)
		command_chips.add_child(chip)


func _command_label(kind: String, repeat: int) -> String:
	var base := "Vorwärts"
	if kind == "left":
		base = "↺ Links"
	elif kind == "right":
		base = "↻ Rechts"
	if repeat > 1:
		return "%s ×%d" % [base, repeat]
	return base


func _add_command(kind: String) -> void:
	if _input_locked or not _session_active:
		return
	var limit := int(_task.get("max_commands", 8))
	if _commands.size() >= MAX_PROGRAM_COMMANDS:
		SFXManager.play_error()
		queue_hint.text = "Mehr Befehle passen nicht in die Leiste."
		return
	if _commands.size() >= limit:
		SFXManager.play_error()
		if limit == 1:
			queue_hint.text = "Du hast nur einen Befehl. Nutze eine Schleife!"
		else:
			queue_hint.text = "Du hast nur %d Befehle. Nutze eine Schleife!" % limit
		return
	_commands.append({"kind": kind, "repeat": _repeat_pending})
	_repeat_pending = 1
	SFXManager.play_click()
	_rebuild_command_chips()
	_update_loop_button()
	var remaining := maxi(0, limit - _commands.size())
	queue_hint.text = "Noch ein Befehl übrig." if remaining == 1 else "Noch %d Befehle übrig." % remaining


func _on_add_forward() -> void:
	_add_command("forward")


func _on_add_left() -> void:
	_add_command("left")


func _on_add_right() -> void:
	_add_command("right")


func _on_loop_pressed() -> void:
	if _input_locked:
		return
	var index := REPEAT_CYCLES.find(_repeat_pending)
	_repeat_pending = int(REPEAT_CYCLES[(index + 1) % REPEAT_CYCLES.size()])
	SFXManager.play_click()
	_update_loop_button()
	if _repeat_pending > 1:
		queue_hint.text = "Schleife ×%d gilt für den nächsten Befehl." % _repeat_pending
	else:
		queue_hint.text = "Schleife aus. Jeder Befehl zählt einmal."


func _update_loop_button() -> void:
	if _repeat_pending > 1:
		loop_button.text = "Schleife ×%d" % _repeat_pending
		FillTheme.apply_button_skin(loop_button, FillTheme.YELLOW, FillTheme.TEAL_DEEP, 18)
		FillTheme.style_button_text(loop_button, 19, FillTheme.TEAL_DEEP)
	else:
		loop_button.text = "Schleife: aus"
		FillTheme.apply_button_skin(loop_button, FillTheme.WHITE, FillTheme.INK, 18)
		FillTheme.style_button_text(loop_button, 19, FillTheme.INK)


func _on_undo_pressed() -> void:
	if _input_locked:
		return
	if str(_task.get("mode", "move")) == "parsons":
		_restore_parsons()
		return
	if _commands.is_empty():
		return
	SFXManager.play_click()
	_commands.pop_back()
	_rebuild_command_chips()
	queue_hint.text = "Letzter Befehl gelöscht."


func _on_clear_pressed() -> void:
	if _input_locked:
		return
	if str(_task.get("mode", "move")) == "parsons":
		_restore_parsons()
		return
	if _commands.is_empty():
		return
	SFXManager.play_click()
	_commands.clear()
	_rebuild_command_chips()
	queue_hint.text = "Programm geleert."


func _on_run_pressed() -> void:
	_run_program()


func _run_program() -> void:
	if _input_locked or _running or not _session_active:
		return
	if _commands.is_empty():
		SFXManager.play_error()
		queue_hint.text = "Baue zuerst ein Programm."
		return
	var limit := int(_task.get("max_commands", 8))
	if _commands.size() > limit:
		SFXManager.play_error()
		queue_hint.text = "Zu viele Befehle! Nutze eine Schleife."
		return
	_running = true
	_input_locked = true
	back_button.disabled = true
	_set_commands_enabled(false)
	SFXManager.play_click()
	var cell := _start_cell
	var facing := _start_facing
	var crashed := false
	for command in _commands:
		if not _session_active or not is_inside_tree():
			return
		var kind := str(command.get("kind", "forward"))
		var repeat := clampi(int(command.get("repeat", 1)), 1, 4)
		for _step in repeat:
			match kind:
				"forward":
					var direction: Vector2i = FACING_VECTORS[facing]
					var next := cell + direction
					if not _is_walkable(next):
						crashed = true
						break
					cell = next
				"left":
					facing = posmod(facing - 1, 4)
				"right":
					facing = posmod(facing + 1, 4)
			_player_cell = cell
			_player_facing = facing
			if kind == "forward" and _remaining_collectibles.has(cell):
				_remaining_collectibles.erase(cell)
				SFXManager.play("point", -4.0)
				if _remaining_collectibles.is_empty():
					queue_hint.text = "Alle Sterne gesammelt! Jetzt zum Ziel."
				else:
					var remaining_stars := _remaining_collectibles.size()
					queue_hint.text = "Noch einen Stern sammeln." if remaining_stars == 1 else "Noch %d Sterne sammeln." % remaining_stars
			_paint_grid()
			SFXManager.play("click", -14.0)
			await get_tree().create_timer(0.2).timeout
			if not _session_active or not is_inside_tree():
				return
		if crashed:
			break
	_running = false
	var outcome := "Nicht am Ziel"
	if crashed:
		outcome = "Wand"
		queue_hint.text = "Fill ist gegen eine Wand gestoßen."
	elif cell == _goal and _remaining_collectibles.is_empty():
		outcome = "Ziel"
		queue_hint.text = "Super! Fill ist am Ziel."
	elif cell == _goal:
		queue_hint.text = "Fill ist am Ziel, aber nicht alle Sterne sind gesammelt."
	else:
		queue_hint.text = "Fill ist noch nicht am Ziel."
	_last_outcome = outcome
	var mode := str(_task.get("mode", "move"))
	if mode == "predict":
		var predicted_correct := not _prediction.is_empty() and _prediction == outcome
		_finish_attempt(predicted_correct)
	else:
		_finish_attempt(outcome == "Ziel")


func _finish_attempt(correct: bool) -> void:
	if not _session_active:
		return
	if correct:
		queue_hint.text = "Super gemacht!"
	else:
		queue_hint.text = "Fast! Schau dir den Weg noch einmal an."
	_input_locked = true
	_set_commands_enabled(false)
	if correct:
		_correct += 1
		AnalyticsManager.record_answer(SUBJECT_ID, true)
		SFXManager.play_success()
		feedback_badge.texture = CHECK_ICON
		fill_image.texture = FILL_CHEER
	else:
		_mistakes += 1
		AnalyticsManager.record_answer(SUBJECT_ID, false)
		SFXManager.play_error()
		feedback_badge.texture = CROSS_ICON
		fill_image.texture = FILL_SAD
	progress_tracker.mark(_index, correct)
	feedback_layer.visible = true
	feedback_badge.visible = true
	feedback_badge.pivot_offset = feedback_badge.size * 0.5
	feedback_badge.scale = Vector2(0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(feedback_badge, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.0).timeout
	if not _session_active or not is_inside_tree():
		return
	feedback_layer.visible = false
	if _index + 1 >= _tasks.size():
		_finish_section()
		return
	_load_task(_index + 1)


func _finish_section() -> void:
	_session_active = false
	_running = false
	_input_locked = true
	_set_commands_enabled(false)
	back_button.disabled = false
	AnalyticsManager.end_session(SUBJECT_ID)
	var threshold := mini(SUCCESS_THRESHOLD, int(ceil(float(_tasks.size()) * SUCCESS_RATIO)))
	var success := _correct >= threshold
	if success:
		AnalyticsManager.record_section_completed(SUBJECT_ID)
		RewardManager.record_section_completed(SUBJECT_ID, str(_task.get("section_id", "")), str(_task.get("section_title", "")))
		SaveManager.advance_section(SUBJECT_ID, _grade)
		CoinManager.add_coins(1)
	result_fill.texture = FILL_CHEER if success else FILL_SAD
	result_title.text = "Super gemacht!" if success else "Das war knapp!"
	result_stats.text = "%d von %d richtig" % [_correct, _tasks.size()]
	result_message.text = "Du hast eine Münze verdient!" if success else "Nicht aufgeben – beim nächsten Mal klappt es!"
	restart_button.visible = true
	restart_button.text = "Neue Aufgaben" if success else "Nochmal versuchen"
	var accent := FillTheme.SUCCESS if success else FillTheme.YELLOW
	var text_color := FillTheme.WHITE if success else FillTheme.TEAL_DEEP
	FillTheme.apply_button_skin(restart_button, accent, text_color, 22)
	FillTheme.style_button_text(restart_button, 21, text_color)
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	TTSManager.stop()
	result_overlay.visible = true
	result_overlay.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(result_overlay, "modulate:a", 1.0, 0.18)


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
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0


func _set_commands_enabled(enabled: bool) -> void:
	for button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button, run_button]:
		(button as Button).disabled = not enabled
	for button in _parsons_buttons:
		if is_instance_valid(button):
			button.disabled = not enabled
	for button in _prediction_buttons:
		if is_instance_valid(button):
			button.disabled = not enabled
	for button in _grid_buttons:
		if is_instance_valid(button):
			button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not enabled:
		return
	var mode := str(_task.get("mode", "move"))
	if mode == "parsons":
		for button in [forward_button, left_button, right_button, loop_button]:
			(button as Button).disabled = true
		undo_button.disabled = false
		clear_button.disabled = false
		run_button.disabled = false
	elif mode == "predict":
		for button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button]:
			(button as Button).disabled = true
		run_button.disabled = _prediction.is_empty()
	elif mode == "trace_path":
		for button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button, run_button]:
			(button as Button).disabled = true
		for button in _grid_buttons:
			if is_instance_valid(button):
				button.mouse_filter = Control.MOUSE_FILTER_STOP


func _is_walkable(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= GRID_SIZE or cell.y >= GRID_SIZE:
		return false
	return not _walls.has(cell)


func _facing_index(facing_name: String) -> int:
	var index := FACING_NAMES.find(facing_name)
	return index if index >= 0 else 0


func _hint_text() -> String:
	var hint := str(_task.get("hint", "")).strip_edges()
	if not hint.is_empty():
		return hint
	match str(_task.get("mode", "move")):
		"collect":
			return "Sammle erst alle Sterne und gehe dann zum Ziel."
		"debug":
			return "Prüfe jeden Befehl. Manchmal fehlt ein Schritt."
		"loop":
			return "Die Schleife wiederholt den nächsten Befehl."
		"parsons":
			return "Tippe die Befehle in der richtigen Reihenfolge an."
		"predict":
			return "Lies das Programm und wähle, was passieren wird."
		"trace_path":
			return "Tippe den Weg Feld für Feld an."
		_:
			return "Drehe Fill in die richtige Richtung und gehe Schritt für Schritt."


func _initial_queue_hint() -> String:
	match str(_task.get("mode", "move")):
		"collect":
			return "Sammle %d Sterne und erreiche das Ziel." % _remaining_collectibles.size()
		"debug":
			return "Das Programm hat einen Fehler. Repariere es und starte dann."
		"loop":
			return "Erreiche das Ziel mit wenigen Befehlen. Nutze die Schleife."
		"parsons":
			return "Baue das Programm aus den vorgegebenen Teilen."
		"predict":
			var parts: Array[String] = []
			for command in _commands:
				parts.append(_command_label(str(command.get("kind", "forward")), int(command.get("repeat", 1))))
			return "Programm: %s. Was passiert?" % ", ".join(parts)
		"trace_path":
			return "Tippe den Weg vom Start bis zum Ziel."
		_:
			return "Baue dein Programm und drücke auf Start."


func _speech_text() -> String:
	var spoken := str(_task.get("spoken", "")).strip_edges()
	if spoken.is_empty():
		spoken = str(_task.get("prompt", ""))
	var level := int(_task.get("level", 1))
	return "Stufe %d. %s" % [level, spoken]


func _on_speak_task() -> void:
	var text := _speech_text()
	if not text.is_empty():
		TTSManager.speak(text, "de")


func _on_speak_hint() -> void:
	var hint := _hint_text()
	if not hint.is_empty():
		TTSManager.speak("Tipp. " + hint, "de")


func _on_restart_pressed() -> void:
	SFXManager.play_click()
	_start_section()


func _on_back_pressed() -> void:
	if _running:
		return
	if _session_active:
		_show_exit_confirm()
		return
	SFXManager.play_click()
	_leave_lesson()


func _show_exit_confirm() -> void:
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
	panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#F7FBFC"), 24, 22, 16))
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
	FillTheme.style_label(message, 15, FillTheme.MUTED, false)
	box.add_child(message)
	var keep := Button.new()
	keep.text = "Weiterlernen"
	keep.custom_minimum_size = Vector2(0, 52)
	keep.focus_mode = Control.FOCUS_ALL
	keep.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(keep, FillTheme.TEAL_STRONG, FillTheme.WHITE, 18)
	FillTheme.style_button_text(keep, 18, FillTheme.WHITE)
	keep.pressed.connect(func() -> void: overlay.queue_free())
	box.add_child(keep)
	var leave := Button.new()
	leave.text = "Beenden"
	leave.custom_minimum_size = Vector2(0, 52)
	leave.focus_mode = Control.FOCUS_ALL
	leave.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(leave, FillTheme.ERROR, FillTheme.WHITE, 18)
	FillTheme.style_button_text(leave, 18, FillTheme.WHITE)
	leave.pressed.connect(func() -> void:
		overlay.queue_free()
		_leave_lesson()
	)
	box.add_child(leave)
	add_child(overlay)


func _on_menu_pressed() -> void:
	SFXManager.play_click()
	_leave_lesson()


func _leave_lesson() -> void:
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
		_session_active = false
	TTSManager.stop()
	get_tree().change_scene_to_file(MAIN_SCENE)


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	if coin_pill == null:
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
