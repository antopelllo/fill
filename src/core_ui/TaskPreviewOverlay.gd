class_name TaskPreviewOverlay
extends Control

signal closed

const LESSON_SHELL_SCENE := preload("res://src/core_ui/LessonShell.tscn")

var _subject: Dictionary = {}
var _task: Dictionary = {}
var _shell: LessonShell
var _started := false


func setup(subject: Dictionary, task: Dictionary) -> void:
	_subject = subject.duplicate(true)
	_task = task.duplicate(true)
	if is_node_ready():
		_start()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_close()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()


func _ready() -> void:
	theme = FillTheme.get_theme()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	if not _subject.is_empty() and not _task.is_empty():
		_start()


func _start() -> void:
	if _started or _subject.is_empty() or _task.is_empty():
		return
	_started = true
	var dim := ColorRect.new()
	dim.color = Color(0.04, 0.10, 0.12, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(dim)
	_shell = LESSON_SHELL_SCENE.instantiate() as LessonShell
	if _shell == null:
		_close()
		return
	add_child(_shell)
	_shell.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_shell.z_index = 1
	_shell.setup(_subject)
	_shell.set_task(_task, 0, 1)
	_shell.back_button.tooltip_text = "Zurück zum Bearbeiten"
	_shell.back_button.accessibility_name = "Zurück zum Bearbeiten"
	_shell.answer_submitted.connect(_on_answer_submitted)
	_shell.feedback_finished.connect(_on_feedback_finished)
	_shell.feedback_choice.connect(_on_feedback_choice)
	_shell.wimmel_completed.connect(_close)
	_shell.back_requested.connect(_close)
	_shell.restart_requested.connect(_restart)
	_shell.menu_requested.connect(_close)
	_shell.exit_confirmed.connect(_close)
	_add_badge()


func _add_badge() -> void:
	var badge := PanelContainer.new()
	badge.z_index = 2
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := FillTheme.rounded_style(Color(1.0, 0.97, 0.85, 0.94), 16, 14, 6)
	style.shadow_color = Color(0.04, 0.10, 0.08, 0.18)
	style.shadow_size = 6
	style.shadow_offset = Vector2(0, 3)
	badge.add_theme_stylebox_override("panel", style)
	badge.set_anchors_preset(Control.PRESET_CENTER_TOP)
	badge.offset_left = -110
	badge.offset_top = 10
	badge.offset_right = 110
	badge.offset_bottom = 44
	var label := Label.new()
	label.text = "Testmodus · zurück mit ←"
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_label(label, 13, FillTheme.TEAL_DEEP, true)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	badge.add_child(label)
	add_child(badge)


func _on_answer_submitted(answer: String) -> void:
	if _shell == null:
		return
	_shell.show_feedback(LessonAnswerCheck.is_correct(answer, _task))


func _on_feedback_finished() -> void:
	_close()


func _on_feedback_choice(action: String) -> void:
	if _shell == null:
		return
	if action == "retry":
		_shell.set_task(_task, 0, 1)
		return
	_close()


func _restart() -> void:
	if _shell != null:
		_shell.set_task(_task, 0, 1)


func _close() -> void:
	if not is_inside_tree():
		return
	TTSManager.stop()
	closed.emit()
	queue_free()
