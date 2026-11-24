class_name LessonControllerBase
extends Control

const MAIN_SCENE := "res://main.tscn"
const SUCCESS_RATIO := 0.6

@onready var shell: LessonShell = $LessonShell

var _subject_id := ""
var _subject: Dictionary = {}
var _grade := 0
var _tasks: Array[Dictionary] = []
var _index := 0
var _correct := 0
var _mistakes := 0
var _accepting := false
var _session_active := false
var _retry_active := false


func _ready() -> void:
	_subject_id = _get_subject_id()
	_subject = SubjectRegistry.get_subject(_subject_id)
	if _subject.is_empty():
		push_error("LessonControllerBase: Unbekanntes Fach " + _subject_id)
		get_tree().change_scene_to_file(MAIN_SCENE)
		return
	shell.back_requested.connect(_on_back_requested)
	shell.answer_submitted.connect(_on_answer_submitted)
	shell.feedback_finished.connect(_on_feedback_finished)
	shell.feedback_choice.connect(_on_feedback_choice)
	shell.restart_requested.connect(_on_restart_requested)
	shell.menu_requested.connect(_on_menu_requested)
	shell.exit_confirmed.connect(_leave_lesson)
	_start_session()


func _get_subject_id() -> String:
	return ""


func _build_tasks(_grade_value: int) -> Array[Dictionary]:
	return []


func _start_session() -> void:
	if _session_active:
		AnalyticsManager.end_session(_subject_id)
	_session_active = false
	_accepting = false
	_grade = SaveManager.get_selected_grade()
	if not SubjectRegistry.is_grade_supported(_subject_id, _grade):
		_grade = SubjectRegistry.nearest_supported_grade(_subject_id, _grade)
	shell.setup(_subject)
	_tasks = _build_tasks(_grade)
	if _tasks.is_empty():
		shell.show_unavailable("Für diese Klassenstufe sind noch keine Aufgaben hinterlegt.")
		return
	_index = 0
	_correct = 0
	_mistakes = 0
	_retry_active = false
	_session_active = true
	AnalyticsManager.start_session(_subject_id)
	AnalyticsManager.record_section_started(_subject_id)
	shell.set_task(_tasks[0], 0, _tasks.size())
	_accepting = true


func _on_answer_submitted(answer: String) -> void:
	if not _accepting or not _session_active:
		return
	if _index < 0 or _index >= _tasks.size():
		return
	_accepting = false
	var task := _tasks[_index]
	if _retry_active:
		shell.show_feedback(_is_answer_correct(answer, task))
		return
	var correct := _is_answer_correct(answer, task)
	if correct:
		_correct += 1
	else:
		_mistakes += 1
	AnalyticsManager.record_answer(_subject_id, correct)
	ReviewManager.record_result(_subject_id, _grade, task, correct)
	shell.show_feedback(correct)


func _on_feedback_choice(action: String) -> void:
	if not _session_active:
		return
	if action == "retry":
		_retry_active = true
		_accepting = true
		shell.set_task(_tasks[_index], _index, _tasks.size())
		return
	_retry_active = false
	_advance()


func _on_feedback_finished() -> void:
	if not _session_active:
		return
	_retry_active = false
	_advance()


func _advance() -> void:
	_accepting = false
	_index += 1
	if _index >= _tasks.size():
		_finish_session()
		return
	shell.set_task(_tasks[_index], _index, _tasks.size())
	_accepting = true


func _finish_session() -> void:
	_session_active = false
	_accepting = false
	AnalyticsManager.end_session(_subject_id)
	var threshold := int(ceil(float(_tasks.size()) * SUCCESS_RATIO))
	var success := _correct >= threshold
	if success:
		AnalyticsManager.record_section_completed(_subject_id)
		if not _tasks.is_empty():
			RewardManager.record_section_completed(_subject_id, str(_tasks[0].get("section_id", "")), str(_tasks[0].get("section_title", "")))
		SaveManager.advance_section(_subject_id, _grade)
		CoinManager.add_coins(1)
	shell.show_result(_correct, _tasks.size(), success)
	if success:
		shell.play_reward_animation()


func _is_answer_correct(given: String, task: Dictionary) -> bool:
	var accepted: Array = [str(task.get("answer", ""))]
	var extra: Variant = task.get("answers", [])
	if extra is Array:
		accepted.append_array(extra as Array)
	var case_sensitive := bool(task.get("case_sensitive", false))
	if task.has("tolerance"):
		var tolerance := absf(float(task.get("tolerance", 0.0)))
		var given_number := given.strip_edges()
		if given_number.is_valid_float():
			for candidate in accepted:
				var expected_number := str(candidate).strip_edges()
				if expected_number.is_valid_float() and absf(given_number.to_float() - expected_number.to_float()) <= tolerance:
					return true
	for candidate in accepted:
		if _answers_match(given, str(candidate), case_sensitive):
			return true
	return false


func _answers_match(given: String, expected: String, case_sensitive: bool = false) -> bool:
	var normalized_given := _normalize_answer(given, case_sensitive)
	var normalized_expected := _normalize_answer(expected, case_sensitive)
	if normalized_given.is_valid_int() and normalized_expected.is_valid_int():
		return int(normalized_given) == int(normalized_expected)
	return normalized_given == normalized_expected


func _normalize_answer(value: String, case_sensitive: bool = false) -> String:
	var text := value.strip_edges()
	if not case_sensitive:
		text = text.to_lower()
	text = text.replace("ß", "ss").replace("ẞ", "SS")
	while text.contains("  "):
		text = text.replace("  ", " ")
	return text


func _on_restart_requested() -> void:
	_start_session()


func _on_back_requested() -> void:
	if _session_active:
		shell.show_exit_confirm()
		return
	_leave_lesson()


func _on_menu_requested() -> void:
	if _session_active:
		shell.show_exit_confirm()
		return
	_leave_lesson()


func _leave_lesson() -> void:
	if _session_active:
		AnalyticsManager.end_session(_subject_id)
		_session_active = false
	TTSManager.stop()
	get_tree().change_scene_to_file(MAIN_SCENE)
