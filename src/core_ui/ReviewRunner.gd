class_name ReviewRunner
extends Control

signal back_requested

const TASKS_PER_REVIEW := 8
const SUCCESS_RATIO := 0.6

@onready var shell: LessonShell = $LessonShell

var _tasks: Array[Dictionary] = []
var _index := 0
var _correct := 0
var _active := false
var _retry_active := false


func _ready() -> void:
	theme = FillTheme.get_theme()
	shell.back_requested.connect(_on_exit_requested)
	shell.menu_requested.connect(_on_exit_requested)
	shell.exit_confirmed.connect(_leave)
	shell.restart_requested.connect(_start)
	shell.answer_submitted.connect(_on_answer_submitted)
	shell.feedback_finished.connect(_on_feedback_finished)
	shell.feedback_choice.connect(_on_feedback_choice)
	_start()


func _start() -> void:
	_active = false
	_tasks = ReviewManager.get_due_tasks(TASKS_PER_REVIEW)
	shell.setup({"display_name": "Wiederholen", "id": "fill_deutsch", "review": true})
	if _tasks.is_empty():
		shell.show_unavailable("Gerade ist keine Wiederholung fällig.")
		return
	shell.progress_tracker.setup(_tasks.size())
	_index = 0
	_correct = 0
	_retry_active = false
	_active = true
	shell.set_task(_tasks[0], 0, _tasks.size())


func _on_exit_requested() -> void:
	if _active:
		shell.show_exit_confirm()
		return
	_leave()


func _on_answer_submitted(answer: String) -> void:
	if not _active or _index < 0 or _index >= _tasks.size():
		return
	var task: Dictionary = _tasks[_index]
	if _retry_active:
		shell.show_feedback(_is_answer_correct(answer, task))
		return
	var correct := _is_answer_correct(answer, task)
	if correct:
		_correct += 1
	RewardManager.record_answer(correct)
	var review_subject := str(task.get("review_subject", ""))
	if not review_subject.is_empty():
		AnalyticsManager.record_answer(review_subject, correct, int(task.get("grade", -1)))
	ReviewManager.mark_reviewed(str(task.get("review_id", "")), correct)
	shell.show_feedback(correct)


func _on_feedback_choice(action: String) -> void:
	if not _active:
		return
	if action == "retry":
		_retry_active = true
		shell.set_task(_tasks[_index], _index, _tasks.size())
		return
	_retry_active = false
	_advance()


func _on_feedback_finished() -> void:
	if not _active:
		return
	_retry_active = false
	_advance()


func _advance() -> void:
	_index += 1
	if _index >= _tasks.size():
		_finish()
		return
	shell.set_task(_tasks[_index], _index, _tasks.size())


func _finish() -> void:
	_active = false
	var threshold := int(ceil(float(_tasks.size()) * SUCCESS_RATIO))
	var success := _correct >= threshold
	if success:
		CoinManager.add_coins(1)
	shell.show_result(_correct, _tasks.size(), success)
	if success:
		shell.play_reward_animation()


func _is_answer_correct(given: String, task: Dictionary) -> bool:
	return LessonAnswerCheck.is_correct(given, task)


func _leave() -> void:
	TTSManager.stop()
	back_requested.emit()
