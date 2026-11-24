extends Node

signal analytics_updated(subject_id: String)
signal learning_time_added(subject_id: String, seconds: int)

var _session_start_ms: Dictionary = {}


func record_answer(subject_id: String, correct: bool) -> void:
	if subject_id.is_empty():
		return
	var stats := SaveManager.get_subject_stats(subject_id)
	stats["total_questions"] = int(stats.get("total_questions", 0)) + 1
	if correct:
		stats["correct_answers"] = int(stats.get("correct_answers", 0)) + 1
	stats["last_played"] = int(Time.get_unix_time_from_system())
	SaveManager.set_subject_stats(subject_id, stats)
	RewardManager.record_answer(correct)
	analytics_updated.emit(subject_id)


func record_section_started(subject_id: String) -> void:
	if subject_id.is_empty():
		return
	var stats := SaveManager.get_subject_stats(subject_id)
	stats["sections_attempted"] = int(stats.get("sections_attempted", 0)) + 1
	stats["last_played"] = int(Time.get_unix_time_from_system())
	SaveManager.set_subject_stats(subject_id, stats)
	analytics_updated.emit(subject_id)


func record_section_completed(subject_id: String) -> void:
	if subject_id.is_empty():
		return
	var stats := SaveManager.get_subject_stats(subject_id)
	stats["sections_completed"] = int(stats.get("sections_completed", 0)) + 1
	stats["last_played"] = int(Time.get_unix_time_from_system())
	SaveManager.set_subject_stats(subject_id, stats)
	SaveManager.set_root("completed_sections", SaveManager.get_completed_sections() + 1, true)
	analytics_updated.emit(subject_id)


func start_session(subject_id: String) -> void:
	if subject_id.is_empty():
		return
	_session_start_ms[subject_id] = Time.get_ticks_msec()


func end_session(subject_id: String) -> void:
	if not _session_start_ms.has(subject_id):
		return
	var elapsed_ms := Time.get_ticks_msec() - int(_session_start_ms[subject_id])
	_session_start_ms.erase(subject_id)
	add_learning_time(subject_id, float(elapsed_ms) / 1000.0)


func add_learning_time(subject_id: String, seconds: float) -> void:
	if subject_id.is_empty() or seconds <= 0.0:
		return
	var stats := SaveManager.get_subject_stats(subject_id)
	var rounded := maxi(1, int(round(seconds)))
	stats["total_time_seconds"] = int(stats.get("total_time_seconds", 0)) + rounded
	SaveManager.set_subject_stats(subject_id, stats)
	RewardManager.record_time(float(rounded))
	learning_time_added.emit(subject_id, rounded)
	analytics_updated.emit(subject_id)


func get_stats(subject_id: String) -> Dictionary:
	return SaveManager.get_subject_stats(subject_id)


func get_accuracy(subject_id: String) -> float:
	var stats := get_stats(subject_id)
	var total := int(stats.get("total_questions", 0))
	if total <= 0:
		return 0.0
	return clampf(float(int(stats.get("correct_answers", 0))) / float(total), 0.0, 1.0)


func get_overall_accuracy() -> float:
	var analytics := SaveManager.get_section("subject_analytics")
	var total := 0
	var correct := 0
	for key in analytics.keys():
		var entry: Variant = analytics[key]
		if entry is Dictionary:
			total += int((entry as Dictionary).get("total_questions", 0))
			correct += int((entry as Dictionary).get("correct_answers", 0))
	if total <= 0:
		return 0.0
	return clampf(float(correct) / float(total), 0.0, 1.0)


func get_total_learning_time() -> int:
	var analytics := SaveManager.get_section("subject_analytics")
	var total_seconds := 0
	for key in analytics.keys():
		var entry: Variant = analytics[key]
		if entry is Dictionary:
			total_seconds += int((entry as Dictionary).get("total_time_seconds", 0))
	return total_seconds


func get_total_questions() -> int:
	var analytics := SaveManager.get_section("subject_analytics")
	var total := 0
	for key in analytics.keys():
		var entry: Variant = analytics[key]
		if entry is Dictionary:
			total += int((entry as Dictionary).get("total_questions", 0))
	return total


func get_all_subject_ids() -> Array[String]:
	var ids: Array[String] = []
	var analytics := SaveManager.get_section("subject_analytics")
	for key in analytics.keys():
		ids.append(str(key))
	ids.sort()
	return ids


func get_last_subject_id() -> String:
	var analytics := SaveManager.get_section("subject_analytics")
	var best_id := ""
	var best_time := -1
	for key in analytics.keys():
		var entry: Variant = analytics[key]
		if not (entry is Dictionary):
			continue
		var last_played := int((entry as Dictionary).get("last_played", 0))
		if last_played > best_time:
			best_time = last_played
			best_id = str(key)
	return best_id
