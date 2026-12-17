extends Node

signal review_changed

const DAY_SECONDS := 86400
const INTERVALS := [1, 3, 7, 14, 30]
const SUPPORTED_TYPES := {
	"choice": true, "drag": true, "audio": true, "dictation": true,
	"keyboard": true, "numpad": true, "visual_numpad": true,
	"visual_choice": true, "color_choice": true, "order": true, "drag_count": true,
	"match_pairs": true, "memory": true, "sort_bins": true, "size_tap": true, "scene_tap": true,
	"story": true, "spot_error": true, "teach_fill": true,
	"number_line": true, "balance": true, "bar_model": true,
	"clock_set": true, "money_pay": true, "trace": true, "tap_rhythm": true,
	"experiment": true, "scenario": true, "source_check": true,
	"learn_quiz": true, "place_parts": true, "puzzle": true
}

var _index: Dictionary = {}
var _index_ready := false


func _ready() -> void:
	SaveManager.data_reset.connect(_on_data_reset)
	if is_instance_valid(TaskLibrary):
		TaskLibrary.changed.connect(invalidate_index)
	if is_instance_valid(ContentPacks):
		ContentPacks.changed.connect(invalidate_index)


func invalidate_index() -> void:
	_index.clear()
	_index_ready = false


func _on_data_reset() -> void:
	invalidate_index()
	review_changed.emit()


func _now() -> int:
	return int(Time.get_unix_time_from_system())


func get_due_count() -> int:
	var queue: Dictionary = SaveManager.get_root("review_queue", {})
	var now := _now()
	var count := 0
	for key in queue:
		var entry: Variant = queue[key]
		if entry is Dictionary and int((entry as Dictionary).get("due", 0)) <= now:
			count += 1
	return count


func get_due_tasks(max_count: int = 8) -> Array[Dictionary]:
	_ensure_index()
	var queue: Dictionary = SaveManager.get_root("review_queue", {})
	var now := _now()
	var due_keys: Array[String] = []
	for key in queue:
		var entry: Variant = queue[key]
		if entry is Dictionary and int((entry as Dictionary).get("due", 0)) <= now:
			due_keys.append(str(key))
	due_keys.sort()
	var tasks: Array[Dictionary] = []
	for key in due_keys:
		var indexed: Variant = _index.get(key, null)
		if not (indexed is Dictionary):
			continue
		var task := (indexed as Dictionary).get("task", {}) as Dictionary
		if task.is_empty():
			continue
		var copy := task.duplicate(true)
		copy["review_id"] = key
		copy["review_subject"] = str((indexed as Dictionary).get("subject", ""))
		tasks.append(copy)
		if tasks.size() >= max_count:
			break
	return tasks


func record_result(subject_id: String, grade: int, task: Dictionary, correct: bool) -> void:
	var task_id := str(task.get("id", "")).strip_edges()
	if task_id.is_empty():
		return
	var type := str(task.get("type", "choice")).to_lower()
	if not SUPPORTED_TYPES.has(type):
		return
	var queue: Dictionary = SaveManager.get_root("review_queue", {})
	var now := _now()
	if not correct:
		var previous: Dictionary = queue.get(task_id, {}) if queue.get(task_id, {}) is Dictionary else {}
		queue[task_id] = {
			"subject": subject_id,
			"grade": clampi(grade, 0, 4),
			"due": now + DAY_SECONDS,
			"interval": 1,
			"lapses": int(previous.get("lapses", 0)) + 1,
			"prompt": str(task.get("prompt", previous.get("prompt", ""))),
			"section_id": str(task.get("section_id", previous.get("section_id", ""))),
			"section_title": str(task.get("section_title", previous.get("section_title", ""))),
			"type": str(task.get("type", "")),
			"wrong_at": now
		}
		SaveManager.set_root("review_queue", queue)
		review_changed.emit()
		return
	if not queue.has(task_id):
		return
	var entry: Dictionary = queue[task_id]
	var interval := int(entry.get("interval", 1))
	var next_index := INTERVALS.find(interval)
	if next_index < 0:
		next_index = 0
	else:
		next_index = mini(next_index + 1, INTERVALS.size() - 1)
	var next_interval := int(INTERVALS[next_index])
	entry["interval"] = next_interval
	entry["due"] = now + next_interval * DAY_SECONDS
	queue[task_id] = entry
	SaveManager.set_root("review_queue", queue)
	review_changed.emit()


func mark_reviewed(task_id: String, correct: bool) -> void:
	var queue: Dictionary = SaveManager.get_root("review_queue", {})
	if not queue.has(task_id):
		return
	var entry: Dictionary = queue[task_id]
	var now := _now()
	if not correct:
		entry["interval"] = 1
		entry["due"] = now + DAY_SECONDS
		entry["lapses"] = int(entry.get("lapses", 0)) + 1
	else:
		var interval := int(entry.get("interval", 1))
		var next_index := INTERVALS.find(interval)
		next_index = 0 if next_index < 0 else mini(next_index + 1, INTERVALS.size() - 1)
		entry["interval"] = int(INTERVALS[next_index])
		entry["due"] = now + int(entry["interval"]) * DAY_SECONDS
	queue[task_id] = entry
	SaveManager.set_root("review_queue", queue)
	review_changed.emit()


func get_queue_size() -> int:
	return (SaveManager.get_root("review_queue", {}) as Dictionary).size()


func get_pending_entries(only_due: bool = false, max_count: int = 200) -> Array[Dictionary]:
	_ensure_index()
	var queue: Dictionary = SaveManager.get_root("review_queue", {})
	var now := _now()
	var entries: Array[Dictionary] = []
	for key in queue.keys():
		var entry_value: Variant = queue[key]
		if not (entry_value is Dictionary):
			continue
		var entry := entry_value as Dictionary
		var due := int(entry.get("due", 0))
		if only_due and due > now:
			continue
		var task_id := str(key)
		var indexed: Variant = _index.get(task_id, {})
		var task: Dictionary = {}
		var indexed_subject := str(entry.get("subject", ""))
		var indexed_section_id := str(entry.get("section_id", ""))
		var indexed_section_title := str(entry.get("section_title", ""))
		var indexed_grade := int(entry.get("grade", -1))
		if indexed is Dictionary:
			var index_dict := indexed as Dictionary
			var task_value: Variant = index_dict.get("task", {})
			if task_value is Dictionary:
				task = task_value as Dictionary
			if indexed_subject.is_empty():
				indexed_subject = str(index_dict.get("subject", ""))
			if indexed_section_id.is_empty():
				indexed_section_id = str(index_dict.get("section_id", ""))
			if indexed_section_title.is_empty():
				indexed_section_title = str(index_dict.get("section_title", ""))
			if indexed_grade < 0:
				indexed_grade = int(index_dict.get("grade", -1))
		var prompt := str(entry.get("prompt", "")).strip_edges()
		if prompt.is_empty():
			prompt = str(task.get("prompt", "")).strip_edges()
		entries.append({
			"task_id": task_id,
			"subject": indexed_subject,
			"grade": indexed_grade,
			"prompt": prompt,
			"section_id": indexed_section_id,
			"section_title": indexed_section_title,
			"type": str(entry.get("type", task.get("type", ""))),
			"due": due,
			"interval": int(entry.get("interval", 1)),
			"lapses": maxi(1, int(entry.get("lapses", 1))),
			"wrong_at": int(entry.get("wrong_at", 0))
		})
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("due", 0)) != int(b.get("due", 0)):
			return int(a.get("due", 0)) < int(b.get("due", 0))
		if int(a.get("lapses", 0)) != int(b.get("lapses", 0)):
			return int(a.get("lapses", 0)) > int(b.get("lapses", 0))
		return str(a.get("task_id", "")) < str(b.get("task_id", ""))
	)
	if entries.size() > max_count:
		entries.resize(max_count)
	return entries


func get_weakest_entries(max_count: int = 200) -> Array[Dictionary]:
	var entries := get_pending_entries(false, max_count)
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a.get("lapses", 0)) != int(b.get("lapses", 0)):
			return int(a.get("lapses", 0)) > int(b.get("lapses", 0))
		return int(a.get("due", 0)) < int(b.get("due", 0))
	)
	return entries


func get_pending_count(subject_id: String = "", only_due: bool = false) -> int:
	if subject_id.is_empty() and not only_due:
		return get_queue_size()
	var count := 0
	for entry in get_pending_entries(only_due, 10000):
		if subject_id.is_empty() or str(entry.get("subject", "")) == subject_id:
			count += 1
	return count


func _ensure_index() -> void:
	if _index_ready:
		return
	_index.clear()
	var files := [
		["fill_deutsch", "deutsch_k0"], ["fill_deutsch", "deutsch_k1"],
		["fill_deutsch", "deutsch_k2"], ["fill_deutsch", "deutsch_k3"],
		["fill_deutsch", "deutsch_k4"], ["fill_english", "english_k1"],
		["fill_english", "english_k2"], ["fill_english", "english_k3"],
		["fill_english", "english_k4"],
		["fill_sachunterricht", "sachunterricht_k0"], ["fill_sachunterricht", "sachunterricht_k1"],
		["fill_sachunterricht", "sachunterricht_k2"], ["fill_sachunterricht", "sachunterricht_k3"],
		["fill_sachunterricht", "sachunterricht_k4"],
		["fill_medienkompetenz", "medien_k0"], ["fill_medienkompetenz", "medien_k1"],
		["fill_medienkompetenz", "medien_k2"], ["fill_medienkompetenz", "medien_k3"],
		["fill_medienkompetenz", "medien_k4"]
	]
	for entry in files:
		var subject_id := str(entry[0])
		var path := "res://data/lessons/%s.json" % str(entry[1])
		if not FileAccess.file_exists(path):
			continue
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if not (data is Dictionary):
			continue
		var language := str((data as Dictionary).get("language", "de"))
		var sections: Variant = (data as Dictionary).get("sections", [])
		if not (sections is Array):
			continue
		var grade_from_file := str(entry[1]).right(1).to_int()
		for section_value in sections:
			if not (section_value is Dictionary):
				continue
			_index_section(subject_id, section_value as Dictionary, language, grade_from_file)
	if TaskLibrary.is_enabled():
		for subject_id in TaskLibrary.SUPPORTED_SUBJECTS:
			for grade in range(5):
				for section_value in TaskLibrary.get_sections(str(subject_id), grade):
					_index_section(str(subject_id), section_value, str(section_value.get("_generated_language", "de")), grade)
	if is_instance_valid(ContentPacks):
		for subject_id in ContentPacks.SUPPORTED_SUBJECTS:
			for grade in range(5):
				for section_value in ContentPacks.get_sections(str(subject_id), grade):
					_index_section(str(subject_id), section_value, str(section_value.get("_pack_language", "de")), grade)
	_index_ready = true


func _index_section(subject_id: String, section: Dictionary, language: String, grade: int = -1) -> void:
	var section_type := str(section.get("type", "choice"))
	var section_id := str(section.get("id", ""))
	var section_title := str(section.get("title", ""))
	var section_case := bool(section.get("case_sensitive", false))
	var tasks: Variant = section.get("tasks", [])
	if not (tasks is Array):
		return
	for task_value in tasks:
		if not (task_value is Dictionary):
			continue
		var task: Dictionary = (task_value as Dictionary).duplicate(true)
		var task_id := str(task.get("id", ""))
		if task_id.is_empty():
			continue
		var type := str(task.get("type", section_type)).to_lower()
		if not SUPPORTED_TYPES.has(type):
			continue
		task["language"] = language
		task["type"] = type
		task["prompt"] = str(task.get("prompt", ""))
		task["answer"] = str(task.get("answer", ""))
		task["spoken"] = str(task.get("spoken", ""))
		if not task.has("case_sensitive"):
			task["case_sensitive"] = section_case
		_index[task_id] = {
			"task": task,
			"subject": subject_id,
			"section_id": section_id,
			"section_title": section_title,
			"grade": grade
		}
