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
const STICKER_UNLOCK_SCENE := preload("res://src/core_ui/StickerUnlockView.tscn")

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
var _session_stickers: Array[Dictionary] = []
var _sticker_unlock_view: Control
var _launch: Dictionary = {}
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
var _grid_cell_size := 64.0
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
var _water: Dictionary = {}
var _ice: Dictionary = {}
var _jump_tiles: Dictionary = {}
var _initial_water: Dictionary = {}
var _initial_ice: Dictionary = {}
var _initial_jump_tiles: Dictionary = {}
var _initial_collectibles: Dictionary = {}
var _inventory := {"jump": 0, "ice": 0}
var _initial_inventory := {"jump": 0, "ice": 0}
var _selected_stone := ""
var _special_panel: VBoxContainer
var _special_header: Label
var _special_row: GridContainer
var _special_legend: Label
var _special_buttons: Dictionary = {}
var _special_counts: Dictionary = {}
var _special_icons: Dictionary = {}
var _special_titles: Dictionary = {}
var _special_descs: Dictionary = {}
var _reset_button: Button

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
	var selected_grade := SaveManager.get_selected_grade()
	if selected_grade == 0:
		_grid_cell_size = 76.0
		DisplayServer.window_set_title("Fill – Programmieren (Vorschule)")
	else:
		DisplayServer.window_set_title("Fill – Programmieren (Klasse %d)" % selected_grade)
	_style_ui()
	_build_grid()
	_build_specials_ui()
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
	RewardManager.sticker_unlocked.connect(_on_sticker_unlocked)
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
		cell.custom_minimum_size = Vector2(_grid_cell_size, _grid_cell_size)
		cell.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var content := Control.new()
		content.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content.clip_contents = false
		cell.add_child(content)
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		label.add_theme_font_override("font", FillTheme.bold_font())
		label.add_theme_font_size_override("font_size", maxi(30, int(_grid_cell_size * 0.45)))
		content.add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var button := Button.new()
		button.text = ""
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.disabled = true
		button.set_meta("cell_index", index)
		button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
		button.add_theme_stylebox_override("disabled", StyleBoxEmpty.new())
		var hover := FillTheme.rounded_style(Color(0.05, 0.55, 0.60, 0.10), 14, 0, 0)
		hover.border_color = Color(0.05, 0.55, 0.60, 0.30)
		hover.border_width_left = 2
		hover.border_width_right = 2
		hover.border_width_top = 2
		hover.border_width_bottom = 2
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", hover)
		button.add_theme_stylebox_override("focus", FillTheme.focus_style(14))
		button.pressed.connect(_on_grid_cell_pressed.bind(index))
		cell.add_child(button)
		grid_container.add_child(cell)
		_grid_cells.append(cell)
		_grid_labels.append(label)
		_grid_buttons.append(button)


func _build_specials_ui() -> void:
	_special_panel = VBoxContainer.new()
	_special_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_special_panel.add_theme_constant_override("separation", 4)
	_special_panel.visible = false
	_special_header = Label.new()
	_special_header.text = "Spezialsteine"
	FillTheme.style_label(_special_header, 13, FillTheme.MUTED, true)
	_special_panel.add_child(_special_header)
	_special_row = GridContainer.new()
	_special_row.columns = 2
	_special_row.add_theme_constant_override("h_separation", 8)
	_special_row.add_theme_constant_override("v_separation", 6)
	_special_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_special_panel.add_child(_special_row)
	_special_row.add_child(_make_special_card("jump", "⇧", "Sprungstein", "Springt über 1 Feld.", FillTheme.YELLOW))
	_special_row.add_child(_make_special_card("ice", "❄", "Eisstein", "Friert Wasser zu Eis.", Color("#BDEAF2")))
	_special_legend = Label.new()
	_special_legend.text = "Wasser blockiert. Eis lässt Fill rutschen."
	FillTheme.style_label(_special_legend, 11, FillTheme.MUTED, false)
	_special_panel.add_child(_special_legend)
	_reset_button = Button.new()
	_reset_button.text = "↺ Neu starten"
	_reset_button.tooltip_text = "Setzt diese Aufgabe und die Steine zurück."
	_reset_button.custom_minimum_size = Vector2(0, 44)
	_reset_button.focus_mode = Control.FOCUS_ALL
	_reset_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_reset_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 14)
	FillTheme.style_button_text(_reset_button, 14, FillTheme.TEAL_DEEP)
	_reset_button.pressed.connect(_on_reset_pressed)
	_special_panel.add_child(_reset_button)
	var side_column := fill_image.get_parent() as VBoxContainer
	if side_column != null:
		side_column.add_child(_special_panel)
		side_column.move_child(_special_panel, 3)
	var scroll := queue_card.get_node_or_null("VBox/Scroll") as ScrollContainer
	if scroll != null:
		scroll.custom_minimum_size = Vector2(0, 46)


func _make_special_card(kind: String, icon: String, title: String, description: String, color: Color) -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 68)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.tooltip_text = description
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 10.0
	row.offset_top = 6.0
	row.offset_right = -10.0
	row.offset_bottom = -6.0
	row.add_theme_constant_override("separation", 8)
	button.add_child(row)
	var icon_label := Label.new()
	icon_label.text = icon
	icon_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_label.add_theme_font_override("font", FillTheme.bold_font())
	icon_label.add_theme_font_size_override("font_size", 26)
	icon_label.add_theme_color_override("font_color", FillTheme.INK)
	row.add_child(icon_label)
	var text_box := VBoxContainer.new()
	text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_box.add_theme_constant_override("separation", 0)
	row.add_child(text_box)
	var title_label := Label.new()
	title_label.text = title
	title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(title_label, 14, FillTheme.INK, true)
	text_box.add_child(title_label)
	var desc_label := Label.new()
	desc_label.text = description
	desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	FillTheme.style_label(desc_label, 10, FillTheme.MUTED, false)
	text_box.add_child(desc_label)
	var count_label := Label.new()
	count_label.text = "0×"
	count_label.custom_minimum_size = Vector2(30, 0)
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_label(count_label, 14, FillTheme.INK, true)
	row.add_child(count_label)
	button.pressed.connect(_on_special_pressed.bind(kind))
	_special_buttons[kind] = button
	_special_counts[kind] = count_label
	_special_icons[kind] = icon_label
	_special_titles[kind] = title_label
	_special_descs[kind] = desc_label
	_style_special_card(kind, false)
	return button


func _style_special_card(kind: String, selected: bool) -> void:
	var button := _special_buttons.get(kind) as Button
	if button == null:
		return
	var base := FillTheme.YELLOW if kind == "jump" else Color("#BDEAF2")
	if selected:
		base = Color("#FFF3B0") if kind == "jump" else Color("#DFF7FF")
	var normal := FillTheme.rounded_style(base, 16, 12, 8)
	normal.border_color = FillTheme.TEAL_DEEP
	var border := 3 if selected else 0
	normal.border_width_left = border
	normal.border_width_right = border
	normal.border_width_top = border
	normal.border_width_bottom = border
	var hover := FillTheme.rounded_style(base.lightened(0.06), 16, 12, 8)
	hover.border_color = FillTheme.TEAL_STRONG
	hover.border_width_left = 2
	hover.border_width_right = 2
	hover.border_width_top = 2
	hover.border_width_bottom = 2
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", FillTheme.focus_style(16))


func _task_has_specials() -> bool:
	if not _water.is_empty() or not _ice.is_empty() or not _jump_tiles.is_empty():
		return true
	if not _initial_water.is_empty() or not _initial_ice.is_empty() or not _initial_jump_tiles.is_empty():
		return true
	return int(_inventory.get("jump", 0)) > 0 or int(_inventory.get("ice", 0)) > 0


func _has_special_actions() -> bool:
	return int(_inventory.get("jump", 0)) > 0 or int(_inventory.get("ice", 0)) > 0


func _reserved_count(kind: String) -> int:
	var reserved := 0
	for command in _commands:
		if str(command.get("kind", "")) == "place_" + kind:
			reserved += 1
	return reserved


func _special_remaining(kind: String) -> int:
	var available := int(_inventory.get(kind, 0))
	if str(_task.get("mode", "move")) == "tap_path":
		return available
	return maxi(0, available - _reserved_count(kind))


func _update_special_ui() -> void:
	if _special_row == null:
		return
	var has_specials := _task_has_specials()
	var tap_mode := str(_task.get("mode", "move")) == "tap_path"
	var has_actions := _has_special_actions()
	var action_kinds := 0
	for kind in ["jump", "ice"]:
		if int(_initial_inventory.get(kind, 0)) > 0:
			action_kinds += 1
	_special_panel.visible = has_specials and (has_actions or tap_mode)
	_special_row.visible = has_actions
	_special_row.columns = 1 if (tap_mode or action_kinds <= 1) else 2
	_special_header.visible = has_specials and tap_mode
	_special_legend.visible = has_specials and tap_mode
	_reset_button.visible = has_specials and tap_mode
	for kind in _special_buttons:
		var button := _special_buttons[kind] as Button
		var count_label := _special_counts[kind] as Label
		var icon_label := _special_icons[kind] as Label
		var title_label := _special_titles[kind] as Label
		var desc_label := _special_descs[kind] as Label
		var remaining := _special_remaining(kind)
		count_label.text = "%d×" % remaining
		button.visible = int(_initial_inventory.get(kind, 0)) > 0
		button.custom_minimum_size = Vector2(0, 64 if tap_mode else 48)
		icon_label.add_theme_font_size_override("font_size", 26 if tap_mode else 18)
		title_label.add_theme_font_size_override("font_size", 14 if tap_mode else 12)
		count_label.add_theme_font_size_override("font_size", 14 if tap_mode else 12)
		desc_label.visible = tap_mode
		_style_special_card(kind, tap_mode and _selected_stone == kind)


func _on_special_pressed(kind: String) -> void:
	if _input_locked or not _session_active:
		return
	if str(_task.get("mode", "move")) == "tap_path":
		if _special_remaining(kind) <= 0:
			return
		_selected_stone = "" if _selected_stone == kind else kind
		SFXManager.play_click()
		_update_special_ui()
		_refresh_special_buttons(true)
		_paint_grid()
		if _selected_stone == "ice":
			hint_label.text = "Tippe auf ein Wasserfeld direkt neben Fill."
		elif _selected_stone == "jump":
			hint_label.text = "Tippe auf ein freies Feld direkt neben Fill."
		else:
			hint_label.text = _hint_text()
		return
	_add_special_command(kind)


func _add_special_command(kind: String) -> void:
	if _input_locked or not _session_active:
		return
	if _special_remaining(kind) <= 0:
		SFXManager.play_error()
		queue_hint.text = "Kein %s mehr übrig." % ("Sprungstein" if kind == "jump" else "Eisstein")
		return
	var limit := int(_task.get("max_commands", 8))
	if _commands.size() >= mini(limit, MAX_PROGRAM_COMMANDS):
		SFXManager.play_error()
		queue_hint.text = "Mehr Befehle passen nicht in die Leiste."
		return
	_commands.append({"kind": "place_" + kind, "repeat": 1})
	_repeat_pending = 1
	_update_loop_button()
	SFXManager.play_click()
	_rebuild_command_chips()
	_update_special_ui()
	_refresh_special_buttons(true)
	queue_hint.text = "Sprungstein hinzugefügt." if kind == "jump" else "Eisstein hinzugefügt."


func _on_reset_pressed() -> void:
	if _input_locked or not _session_active:
		return
	SFXManager.play_click()
	_load_task(_index)


func _start_section() -> void:
	if _session_active:
		AnalyticsManager.end_session(SUBJECT_ID)
	_session_stickers.clear()
	_clear_sticker_unlock()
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
	if LessonLaunchManager.is_custom_launch(_launch):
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
	result_overlay.visible = false
	if _tasks.is_empty():
		_show_unavailable()
		return
	progress_tracker.setup(_tasks.size())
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
	_water.clear()
	_ice.clear()
	_jump_tiles.clear()
	var water_value: Variant = _task.get("water", [])
	if water_value is Array:
		for cell in water_value:
			if cell is Vector2i and not _walls.has(cell) and cell != _start_cell and cell != _goal:
				_water[cell] = true
	var ice_value: Variant = _task.get("ice", [])
	if ice_value is Array:
		for cell in ice_value:
			if cell is Vector2i and not _walls.has(cell) and cell != _start_cell and cell != _goal and not _water.has(cell):
				_ice[cell] = true
	var jump_value: Variant = _task.get("jump", [])
	if jump_value is Array:
		for cell in jump_value:
			if cell is Vector2i and not _walls.has(cell) and cell != _start_cell and cell != _goal and not _water.has(cell) and not _ice.has(cell):
				_jump_tiles[cell] = true
	_inventory = {"jump": 0, "ice": 0}
	var inventory_value: Variant = _task.get("inventory", {})
	if inventory_value is Dictionary:
		_inventory["jump"] = int((inventory_value as Dictionary).get("jump", 0))
		_inventory["ice"] = int((inventory_value as Dictionary).get("ice", 0))
	_initial_water = _water.duplicate()
	_initial_ice = _ice.duplicate()
	_initial_jump_tiles = _jump_tiles.duplicate()
	_initial_collectibles = _collectibles.duplicate()
	_initial_inventory = _inventory.duplicate()
	_selected_stone = ""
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
	var tap_mode := task_mode == "tap_path"
	var queue_title := queue_card.get_node_or_null("VBox/QueueTitle") as Label
	var queue_scroll := queue_card.get_node_or_null("VBox/Scroll") as ScrollContainer
	if queue_title != null:
		queue_title.text = "Weg" if task_mode == "trace_path" else ("Was passiert?" if task_mode == "predict" else ("Baue das Programm" if task_mode == "parsons" else "Dein Programm"))
	if queue_scroll != null:
		queue_scroll.visible = not tap_mode and task_mode != "trace_path"
	queue_hint.visible = not tap_mode
	queue_card.visible = not tap_mode
	for action_button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button, run_button]:
		(action_button as Button).visible = not tap_mode
	_update_special_ui()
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
	# Nach dem Layout erneut zeichnen: Erst dann kennt das Pfeil-Label seine
	# tatsächliche Größe und dreht sich exakt um die Feldmitte.
	call_deferred("_paint_grid")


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
	if _input_locked:
		return
	var mode := str(_task.get("mode", "move"))
	if mode == "tap_path":
		_on_tap_path_cell(index)
		return
	if mode != "trace_path":
		return
	if index < 0 or index >= GRID_SIZE * GRID_SIZE:
		return
	var cell := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
	if _trace_index >= _trace_path.size() or cell != _trace_path[_trace_index]:
		SFXManager.play_error()
		queue_hint.text = "Das ist nicht das nächste Feld."
		_finish_attempt(false)
		return
	var previous := _player_cell
	_trace_index += 1
	_trace_trail[cell] = true
	if cell != previous:
		_update_facing_for_delta(cell - previous)
		_player_cell = cell
	if _remaining_collectibles.has(cell):
		_remaining_collectibles.erase(cell)
		SFXManager.play("point", -4.0)
	SFXManager.play_click()
	_paint_grid()
	if _trace_index >= _trace_path.size():
		_finish_attempt(true)
	else:
		queue_hint.text = "Weiter zum nächsten Feld."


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
	var direction := Vector2i.ZERO
	if delta.x > 0:
		direction = Vector2i(1, 0)
	elif delta.x < 0:
		direction = Vector2i(-1, 0)
	elif delta.y > 0:
		direction = Vector2i(0, 1)
	else:
		direction = Vector2i(0, -1)
	var result := _compute_move(_player_cell, direction)
	if not bool(result.get("ok", false)):
		_show_blocked_hint(str(result.get("reason", "")))
		return
	_update_facing_for_delta(direction)
	var path: Array[Vector2i] = []
	var path_value: Variant = result.get("path", [])
	if path_value is Array:
		for step in (path_value as Array):
			if step is Vector2i:
				path.append(step)
	await _animate_tap_path(path, str(result.get("kind", "walk")))


func _try_place_stone(cell: Vector2i) -> void:
	if not _is_adjacent(cell, _player_cell):
		SFXManager.play_error()
		hint_label.text = "Tippe ein Feld direkt neben Fill an."
		_pulse_hint_label()
		return
	if _selected_stone == "ice":
		if not _water.has(cell) or _ice.has(cell):
			SFXManager.play_error()
			hint_label.text = "Der Eisstein braucht ein Wasserfeld."
			_pulse_hint_label()
			return
		if int(_inventory.get("ice", 0)) <= 0:
			return
		_water.erase(cell)
		_ice[cell] = true
		_inventory["ice"] = int(_inventory.get("ice", 0)) - 1
		_selected_stone = ""
		SFXManager.play("click", -6.0)
		_paint_grid()
		_update_special_ui()
		_refresh_special_buttons(true)
		hint_label.text = "Das Wasser ist jetzt Eis. Tippe darauf, um zu rutschen."
		return
	if _selected_stone == "jump":
		if not _is_placeable_jump(cell):
			SFXManager.play_error()
			hint_label.text = "Dort kann der Sprungstein nicht liegen."
			_pulse_hint_label()
			return
		if int(_inventory.get("jump", 0)) <= 0:
			return
		_jump_tiles[cell] = true
		_inventory["jump"] = int(_inventory.get("jump", 0)) - 1
		_selected_stone = ""
		SFXManager.play("click", -6.0)
		_paint_grid()
		_update_special_ui()
		_refresh_special_buttons(true)
		hint_label.text = "Der Sprungstein liegt. Tippe ihn an, um zu springen."


func _update_facing_for_delta(delta: Vector2i) -> void:
	if delta == Vector2i(1, 0):
		_player_facing = 0
	elif delta == Vector2i(0, 1):
		_player_facing = 1
	elif delta == Vector2i(-1, 0):
		_player_facing = 2
	elif delta == Vector2i(0, -1):
		_player_facing = 3


func _shortest_distance(from_cell: Vector2i, to_cell: Vector2i) -> int:
	var queue: Array[Vector2i] = [from_cell]
	var distances := {from_cell: 0}
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		if current == to_cell:
			return int(distances[current])
		for direction in FACING_VECTORS:
			var next: Vector2i = current + direction
			if not _is_walkable(next) or distances.has(next):
				continue
			distances[next] = int(distances[current]) + 1
			queue.append(next)
	return -1


func _paint_grid() -> void:
	var mode := str(_task.get("mode", "move"))
	var tap_mode := mode == "tap_path"
	var selected := _selected_stone
	for index in _grid_cells.size():
		var cell_pos := Vector2i(index % GRID_SIZE, int(index / GRID_SIZE))
		var style: StyleBoxFlat
		var text := ""
		var font_color := FillTheme.TEAL_DEEP
		var rotation := 0.0
		var border_color := FillTheme.TEAL_DEEP
		var border_width := 2
		var is_player := cell_pos == _player_cell
		var is_ice := _ice.has(cell_pos)
		var is_water := _water.has(cell_pos) and not is_ice
		var is_jump := _jump_tiles.has(cell_pos)
		if is_water:
			style = FillTheme.rounded_style(Color("#8FD3F4"), 14, 4, 4)
			text = "≈"
			font_color = Color("#0B5A75")
			border_color = Color("#2E9BC4")
		elif is_ice:
			style = FillTheme.rounded_style(Color("#C9F0FF"), 14, 4, 4)
			text = "❄"
			font_color = Color("#1B7FA8")
			border_color = Color("#58B9E0")
		elif is_jump:
			style = FillTheme.rounded_style(FillTheme.YELLOW, 14, 4, 4)
			text = "⇧"
			font_color = Color("#7A5200")
			border_color = FillTheme.ORANGE
		elif _walls.has(cell_pos):
			style = FillTheme.rounded_style(FillTheme.TEAL_DEEP, 14, 4, 4)
			text = "×"
			font_color = FillTheme.WHITE
		elif cell_pos == _goal:
			style = FillTheme.rounded_style(Color("#C8F5C9"), 14, 4, 4)
			text = "★" if tap_mode else "✓"
			font_color = Color("#2E7D32")
			border_color = Color("#2E7D32")
		elif _collectibles.has(cell_pos):
			style = FillTheme.rounded_style(Color("#FFF4C2"), 14, 4, 4)
			if _remaining_collectibles.has(cell_pos):
				text = "★"
				font_color = Color("#C99A00")
		else:
			style = FillTheme.rounded_style(Color("#F3F7F8") if tap_mode else FillTheme.WHITE, 14, 4, 4)
		if tap_mode and not is_player and not is_water and not is_ice and not is_jump and not _walls.has(cell_pos) and cell_pos != _goal and _is_adjacent(cell_pos, _player_cell) and _is_walkable(cell_pos):
			style = FillTheme.rounded_style(Color("#E6F8F8"), 14, 4, 4)
		if tap_mode and not is_player:
			if selected == "ice" and is_water and _is_adjacent(cell_pos, _player_cell):
				style = FillTheme.rounded_style(Color("#D6F2FF"), 14, 4, 4)
				text = "❄"
				font_color = Color("#1B7FA8")
				border_color = Color("#2E9BC4")
				border_width = 4
			elif selected == "jump" and _is_adjacent(cell_pos, _player_cell) and _is_placeable_jump(cell_pos):
				style = FillTheme.rounded_style(Color("#FFF3B0"), 14, 4, 4)
				if text.is_empty():
					text = "⇧"
				font_color = Color("#7A5200")
				border_color = FillTheme.ORANGE
				border_width = 4
		if _trace_trail.has(cell_pos):
			style = FillTheme.rounded_style(Color("#B2EBF2"), 14, 4, 4)
		if is_player:
			style = FillTheme.rounded_style(FillTheme.YELLOW, 14, 4, 4)
			text = "→"
			font_color = FillTheme.TEAL_DEEP
			border_color = FillTheme.TEAL_DEEP
			rotation = [0.0, PI * 0.5, PI, -PI * 0.5][_player_facing]
		style.border_color = border_color
		style.border_width_left = border_width
		style.border_width_right = border_width
		style.border_width_top = border_width
		style.border_width_bottom = border_width
		var panel := _grid_cells[index]
		var label := _grid_labels[index]
		panel.add_theme_stylebox_override("panel", style)
		label.text = text
		label.add_theme_color_override("font_color", font_color)
		label.pivot_offset = label.size * 0.5 if label.size.x > 1.0 else Vector2(_grid_cell_size * 0.5 - 4.0, _grid_cell_size * 0.5 - 4.0)
		label.rotation = rotation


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
		elif kind == "place_jump":
			background = FillTheme.YELLOW
		elif kind == "place_ice":
			background = Color("#D6F2FF")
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
	elif kind == "place_jump":
		base = "⇧ Sprungstein"
	elif kind == "place_ice":
		base = "❄ Eisstein"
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
	_update_special_ui()
	_refresh_special_buttons(true)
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
	_update_special_ui()
	_refresh_special_buttons(true)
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
	_water = _initial_water.duplicate()
	_ice = _initial_ice.duplicate()
	_jump_tiles = _initial_jump_tiles.duplicate()
	_remaining_collectibles = _initial_collectibles.duplicate()
	var run_inventory := _initial_inventory.duplicate()
	var cell := _start_cell
	var facing := _start_facing
	_player_cell = cell
	_player_facing = facing
	_paint_grid()
	var crashed := false
	var fail_message := ""
	for command in _commands:
		if not _session_active or not is_inside_tree():
			return
		var kind := str(command.get("kind", "forward"))
		var repeat := clampi(int(command.get("repeat", 1)), 1, 4)
		for _step in repeat:
			match kind:
				"place_jump":
					var jump_target: Vector2i = cell + FACING_VECTORS[facing]
					if int(run_inventory.get("jump", 0)) <= 0:
						crashed = true
						fail_message = "Kein Sprungstein mehr übrig."
						break
					if not _is_placeable_jump(jump_target):
						crashed = true
						fail_message = "Vor Fill kann kein Sprungstein liegen."
						break
					_jump_tiles[jump_target] = true
					run_inventory["jump"] = int(run_inventory.get("jump", 0)) - 1
					_paint_grid()
					SFXManager.play("click", -8.0)
					await get_tree().create_timer(0.22).timeout
				"place_ice":
					var ice_target: Vector2i = cell + FACING_VECTORS[facing]
					if int(run_inventory.get("ice", 0)) <= 0:
						crashed = true
						fail_message = "Kein Eisstein mehr übrig."
						break
					if not _water.has(ice_target) or _ice.has(ice_target):
						crashed = true
						fail_message = "Vor Fill ist kein Wasser zum Einfrieren."
						break
					_water.erase(ice_target)
					_ice[ice_target] = true
					run_inventory["ice"] = int(run_inventory.get("ice", 0)) - 1
					_paint_grid()
					SFXManager.play("click", -8.0)
					await get_tree().create_timer(0.22).timeout
				"forward":
					var result := _compute_move(cell, FACING_VECTORS[facing])
					if not bool(result.get("ok", false)):
						crashed = true
						var reason := str(result.get("reason", ""))
						if reason == "wasser":
							fail_message = "Wasser! Lege zuerst einen Eisstein ab."
						elif reason == "kein_landeplatz":
							fail_message = "Der Sprung braucht ein freies Landefeld."
						elif reason == "mauer":
							fail_message = "Fill ist gegen eine Mauer gestoßen."
						else:
							fail_message = "Da geht es nicht weiter."
						break
					var path_value: Variant = result.get("path", [])
					if path_value is Array:
						for path_cell in (path_value as Array):
							if path_cell is Vector2i:
								cell = path_cell
								_player_cell = cell
								_collect_at(cell)
								_paint_grid()
								SFXManager.play("click", -14.0)
								await get_tree().create_timer(0.16).timeout
								if not _session_active or not is_inside_tree():
									return
				"left":
					facing = posmod(facing - 1, 4)
				"right":
					facing = posmod(facing + 1, 4)
			if crashed:
				break
			_player_facing = facing
			if kind == "left" or kind == "right":
				_paint_grid()
				SFXManager.play("click", -16.0)
				await get_tree().create_timer(0.10).timeout
			if not _session_active or not is_inside_tree():
				return
		if crashed:
			break
	_running = false
	var outcome := "Nicht am Ziel"
	if crashed:
		outcome = "Wand"
		queue_hint.text = fail_message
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
		AnalyticsManager.record_answer(SUBJECT_ID, true, _grade)
		SFXManager.play_success()
		feedback_badge.texture = CHECK_ICON
		fill_image.texture = FILL_CHEER
	else:
		_mistakes += 1
		AnalyticsManager.record_answer(SUBJECT_ID, false, _grade)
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
	var is_exam := FuehrerscheinManager.is_exam_launch(_launch)
	var is_module := FuehrerscheinManager.is_module_launch(_launch)
	var is_custom := LessonLaunchManager.is_custom_launch(_launch)
	var threshold_ratio := SUCCESS_RATIO
	if is_exam:
		threshold_ratio = _exam_pass_ratio()
	var threshold := mini(SUCCESS_THRESHOLD, int(ceil(float(_tasks.size()) * threshold_ratio)))
	if is_exam:
		threshold = int(ceil(float(_tasks.size()) * threshold_ratio))
	var success := _correct >= threshold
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
	result_stats.text = "%d von %d richtig" % [_correct, _tasks.size()]
	if is_exam:
		var scheme_id := str(_launch.get("scheme_id", ""))
		if success:
			result_title.text = "Prüfung bestanden!"
			result_message.text = "Dein Stempel ist verdient." if not FuehrerscheinManager.has_certificate(scheme_id, _grade) else "Dein Zertifikat ist bereit!"
		else:
			result_title.text = "Fast geschafft!"
			result_message.text = "Schau dir die Module noch einmal an und probier es erneut."
		menu_button.text = "Zum Pfad"
	elif is_custom:
		result_title.text = "Eigene Lektion geschafft!" if success else "Das war knapp!"
		result_message.text = "Von Eltern oder aus dem Creator." if success else "Schau noch einmal genau hin und probier es erneut."
		menu_button.text = "Zu meinen Lektionen"
	else:
		result_message.text = "Du hast eine Münze verdient!" if success else "Nicht aufgeben – beim nächsten Mal klappt es!"
		if is_module:
			menu_button.text = "Zum Pfad"
	restart_button.visible = true
	restart_button.text = "Neue Aufgaben" if success and not is_exam else ("Prüfung wiederholen" if success else ("Nochmal prüfen" if is_exam else "Nochmal versuchen"))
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
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 19, FillTheme.INK)
	result_overlay.visible = true
	result_overlay.modulate.a = 1.0


func _refresh_special_buttons(enabled: bool) -> void:
	for kind in _special_buttons:
		var button := _special_buttons[kind] as Button
		if button != null:
			button.disabled = not enabled or _special_remaining(kind) <= 0
	if _reset_button != null:
		_reset_button.disabled = not enabled


func _set_commands_enabled(enabled: bool) -> void:
	_refresh_special_buttons(enabled)
	for button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button, run_button]:
		(button as Button).disabled = not enabled
	for button in _parsons_buttons:
		if is_instance_valid(button):
			button.disabled = not enabled
	for button in _prediction_buttons:
		if is_instance_valid(button):
			button.disabled = not enabled
	var mode := str(_task.get("mode", "move"))
	var grid_mode := mode == "trace_path" or mode == "tap_path"
	for button in _grid_buttons:
		if is_instance_valid(button):
			button.disabled = not (enabled and grid_mode)
			button.mouse_filter = Control.MOUSE_FILTER_STOP if (enabled and grid_mode) else Control.MOUSE_FILTER_IGNORE
	if not enabled:
		return
	if mode == "tap_path":
		for button in [forward_button, left_button, right_button, loop_button, undo_button, clear_button, run_button]:
			(button as Button).disabled = true
		return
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


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_SIZE and cell.y < GRID_SIZE


func _is_water_blocked(cell: Vector2i) -> bool:
	return _water.has(cell) and not _ice.has(cell)


func _is_walkable(cell: Vector2i) -> bool:
	if not _in_bounds(cell):
		return false
	return not _walls.has(cell) and not _is_water_blocked(cell)


func _is_placeable_jump(cell: Vector2i) -> bool:
	if not _is_walkable(cell) or cell == _player_cell or cell == _goal:
		return false
	if _ice.has(cell) or _jump_tiles.has(cell) or _collectibles.has(cell):
		return false
	return true


func _is_adjacent(first: Vector2i, second: Vector2i) -> bool:
	return absi(first.x - second.x) + absi(first.y - second.y) == 1


func _compute_move(from_cell: Vector2i, direction: Vector2i) -> Dictionary:
	var next_cell := from_cell + direction
	if not _in_bounds(next_cell):
		return {"ok": false, "reason": "rand", "path": [], "kind": "walk"}
	if _walls.has(next_cell):
		return {"ok": false, "reason": "mauer", "path": [], "kind": "walk"}
	if _is_water_blocked(next_cell):
		return {"ok": false, "reason": "wasser", "path": [], "kind": "walk"}
	if _jump_tiles.has(next_cell):
		var landing := next_cell + direction + direction
		if not _is_walkable(landing):
			return {"ok": false, "reason": "kein_landeplatz", "path": [], "kind": "jump"}
		return {"ok": true, "reason": "", "path": [next_cell, landing], "kind": "jump"}
	if _ice.has(next_cell):
		var path: Array[Vector2i] = [next_cell]
		var current := next_cell
		var guard := 0
		while _ice.has(current) and guard < 64:
			var further := current + direction
			if not _is_walkable(further):
				break
			current = further
			path.append(current)
			if current == _goal or not _ice.has(current):
				break
			guard += 1
		return {"ok": true, "reason": "", "path": path, "kind": "slide"}
	return {"ok": true, "reason": "", "path": [next_cell], "kind": "walk"}


func _collect_at(cell: Vector2i) -> void:
	if not _remaining_collectibles.has(cell):
		return
	_remaining_collectibles.erase(cell)
	SFXManager.play("point", -4.0)
	if _remaining_collectibles.is_empty():
		queue_hint.text = "Alle Sterne gesammelt! Jetzt zum Ziel."
	else:
		var remaining := _remaining_collectibles.size()
		queue_hint.text = "Noch einen Stern sammeln." if remaining == 1 else "Noch %d Sterne sammeln." % remaining


func _show_blocked_hint(reason: String) -> void:
	if reason == "wasser":
		if int(_inventory.get("ice", 0)) > 0:
			hint_label.text = "Wasser! Wähle den Eisstein und friere das Wasser ein."
		else:
			hint_label.text = "Wasser! Hier fehlt ein Eisstein."
	elif reason == "mauer":
		hint_label.text = "Da ist eine Mauer. Tippe ein anderes Feld an."
	elif reason == "kein_landeplatz":
		hint_label.text = "Der Sprung braucht ein freies Landefeld."
	else:
		hint_label.text = "Da geht es nicht weiter."
	SFXManager.play_error()
	_pulse_hint_label()


func _animate_tap_path(path: Array[Vector2i], kind: String) -> void:
	if path.is_empty():
		return
	_input_locked = true
	_set_commands_enabled(false)
	for cell in path:
		_player_cell = cell
		_collect_at(cell)
		_paint_grid()
		SFXManager.play("click", -14.0)
		var delay := 0.12
		if kind == "jump":
			delay = 0.17
		elif kind == "slide":
			delay = 0.11
		await get_tree().create_timer(delay).timeout
		if not _session_active or not is_inside_tree():
			return
	_input_locked = false
	_set_commands_enabled(true)
	if _player_cell == _goal and _remaining_collectibles.is_empty():
		hint_label.text = "Super! Fill ist am Ziel."
		await get_tree().create_timer(0.18).timeout
		if _session_active and is_inside_tree():
			_finish_attempt(true)
	elif _task_has_specials():
		hint_label.text = "Tippe das nächste Feld an."
	else:
		var distance := _shortest_distance(_player_cell, _goal)
		if distance == 1:
			hint_label.text = "Noch 1 Schritt bis zum Ziel."
		elif distance > 1:
			hint_label.text = "Noch %d Schritte bis zum Ziel." % distance
		else:
			hint_label.text = "Tippe ein Feld direkt neben Fill an."


func _facing_index(facing_name: String) -> int:
	var index := FACING_NAMES.find(facing_name)
	return index if index >= 0 else 0


func _hint_text() -> String:
	var hint := str(_task.get("hint", "")).strip_edges()
	if not hint.is_empty():
		return hint
	if _task_has_specials():
		if str(_task.get("mode", "move")) == "tap_path":
			return "Laufe zur Flussbank. Wähle unten den passenden Stein und tippe auf das Feld."
		return "Laufe zur Bank, lege den Stein ab und gehe dann vorwärts."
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
		"tap_path":
			return "Tippe ein Feld direkt neben Fill an. Fill springt einen Stein weiter und dreht sich in die Richtung."
		_:
			return "Drehe Fill in die richtige Richtung und gehe Schritt für Schritt."


func _initial_queue_hint() -> String:
	if _task_has_specials():
		if str(_task.get("mode", "move")) == "tap_path":
			return "Wähle unten einen Stein und tippe auf ein Feld direkt neben Fill."
		return "Lege zuerst den passenden Stein ab und starte dann das Programm."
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
		"tap_path":
			return "Tippe die Steine an, bis Fill am Ziel ist."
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
