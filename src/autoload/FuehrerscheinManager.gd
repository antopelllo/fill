extends Node

signal changed

const SCHEME_DIR := "res://data/fuehrerscheine"
const SCHEME_ORDER := ["medien", "code"]
const VIEW_SCENE := "res://src/core_ui/FuehrerscheinView.tscn"
const GRADE_LABELS := ["Vorschule", "Klasse 1", "Klasse 2", "Klasse 3", "Klasse 4"]
const DEFAULT_PASS_RATIO := 0.6

var active_scheme_id := "medien"

var _schemes: Dictionary = {}
var _pending_launch: Dictionary = {}


func _ready() -> void:
	reload_schemes()
	SaveManager.data_loaded.connect(_on_save_changed)
	SaveManager.data_reset.connect(_on_save_changed)


func _on_save_changed() -> void:
	changed.emit()


func reload_schemes() -> void:
	_schemes.clear()
	var file_names: Array[String] = ["medien.json", "code.json"]
	var dir := DirAccess.open(SCHEME_DIR)
	if dir != null:
		for file_name in dir.get_files():
			if file_name.ends_with(".json") and not file_names.has(file_name):
				file_names.append(file_name)
	else:
		push_warning("FuehrerscheinManager: Ordner nicht listbar, nutze feste Pfade: " + SCHEME_DIR)
	for file_name in file_names:
		var path := SCHEME_DIR.path_join(file_name)
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			push_warning("FuehrerscheinManager: Datei nicht lesbar: " + path)
			continue
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		file.close()
		if not (parsed is Dictionary):
			push_warning("FuehrerscheinManager: Ungültiges JSON: " + path)
			continue
		var scheme := _normalize_scheme(parsed as Dictionary)
		if scheme.is_empty():
			push_warning("FuehrerscheinManager: Schema unvollständig: " + path)
			continue
		_schemes[str(scheme.get("id", ""))] = scheme


func _normalize_scheme(raw: Dictionary) -> Dictionary:
	var scheme_id := str(raw.get("id", "")).strip_edges()
	var subject_id := str(raw.get("subject_id", "")).strip_edges()
	var levels_value: Variant = raw.get("levels", [])
	if scheme_id.is_empty() or subject_id.is_empty() or not (levels_value is Array):
		return {}
	var levels: Array[Dictionary] = []
	for raw_level in (levels_value as Array):
		if not (raw_level is Dictionary):
			continue
		var level := (raw_level as Dictionary).duplicate(true)
		var modules_value: Variant = level.get("modules", [])
		var modules: Array[Dictionary] = []
		if modules_value is Array:
			for raw_module in (modules_value as Array):
				if not (raw_module is Dictionary):
					continue
				var module := (raw_module as Dictionary).duplicate(true)
				if str(module.get("section_id", "")).is_empty():
					continue
				modules.append(module)
		level["modules"] = modules
		level["grade"] = clampi(int(level.get("grade", 0)), 0, 4)
		var exam_value: Variant = level.get("exam", {})
		var exam: Dictionary = {}
		if exam_value is Dictionary:
			exam = (exam_value as Dictionary).duplicate(true)
		exam["question_count"] = clampi(int(exam.get("question_count", 10)), 1, 30)
		exam["pass_ratio"] = clampf(float(exam.get("pass_ratio", DEFAULT_PASS_RATIO)), 0.1, 1.0)
		level["exam"] = exam
		levels.append(level)
	levels.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("grade", 0)) < int(b.get("grade", 0))
	)
	var theme_value: Variant = raw.get("theme", {})
	var theme: Dictionary = {}
	if theme_value is Dictionary:
		theme = (theme_value as Dictionary).duplicate(true)
	return {
		"id": scheme_id,
		"title": str(raw.get("title", scheme_id.capitalize())),
		"short_title": str(raw.get("short_title", raw.get("title", scheme_id))),
		"subject_id": subject_id,
		"color": str(raw.get("color", "#6C5CE7")),
		"icon": str(raw.get("icon", "")),
		"claim": str(raw.get("claim", "")),
		"certificate_note": str(raw.get("certificate_note", "Fill-Spaß-Zertifikat – kein offizieller Abschluss.")),
		"theme": theme,
		"levels": levels
	}


func get_scheme_ids() -> Array[String]:
	var ids: Array[String] = []
	for scheme_id in SCHEME_ORDER:
		if _schemes.has(scheme_id):
			ids.append(scheme_id)
	for scheme_id in _schemes.keys():
		if not ids.has(str(scheme_id)):
			ids.append(str(scheme_id))
	return ids


func get_scheme(scheme_id: String) -> Dictionary:
	var entry: Variant = _schemes.get(scheme_id, {})
	if entry is Dictionary:
		return (entry as Dictionary).duplicate(true)
	return {}


func has_scheme(scheme_id: String) -> bool:
	return _schemes.has(scheme_id)


func get_scheme_for_subject(subject_id: String) -> Dictionary:
	for scheme_id in _schemes.keys():
		var scheme: Dictionary = _schemes[scheme_id]
		if str(scheme.get("subject_id", "")) == subject_id:
			return scheme.duplicate(true)
	return {}


func get_level(scheme_id: String, grade: int) -> Dictionary:
	var scheme := get_scheme(scheme_id)
	if scheme.is_empty():
		return {}
	var safe_grade := clampi(grade, 0, 4)
	var levels_value: Variant = scheme.get("levels", [])
	if not (levels_value is Array):
		return {}
	var levels: Array = levels_value as Array
	for raw_level in levels:
		if raw_level is Dictionary and int((raw_level as Dictionary).get("grade", -1)) == safe_grade:
			return (raw_level as Dictionary).duplicate(true)
	return {}


func get_grade_label(grade: int) -> String:
	return GRADE_LABELS[clampi(grade, 0, 4)]


func get_level_grade(scheme_id: String, preferred_grade: int) -> int:
	var scheme := get_scheme(scheme_id)
	if scheme.is_empty():
		return clampi(preferred_grade, 0, 4)
	var levels_value: Variant = scheme.get("levels", [])
	if not (levels_value is Array) or (levels_value as Array).is_empty():
		return clampi(preferred_grade, 0, 4)
	var best := clampi(preferred_grade, 0, 4)
	var best_distance := 99
	for raw_level in (levels_value as Array):
		if not (raw_level is Dictionary):
			continue
		var candidate := clampi(int((raw_level as Dictionary).get("grade", 0)), 0, 4)
		var distance := absi(candidate - clampi(preferred_grade, 0, 4))
		if distance < best_distance:
			best = candidate
			best_distance = distance
	return best


func get_level_progress(scheme_id: String, grade: int) -> Dictionary:
	var scheme := get_scheme(scheme_id)
	var level := get_level(scheme_id, grade)
	if scheme.is_empty() or level.is_empty():
		return {
			"total": 0,
			"completed": 0,
			"percent": 0.0,
			"exam_passed": false,
			"exam_score": 0,
			"exam_total": 0,
			"certificate_issued": false,
			"complete": false,
			"next_index": -1
		}
	var modules_value: Variant = level.get("modules", [])
	var modules: Array = []
	if modules_value is Array:
		modules = modules_value as Array
	var completed := 0
	var next_index := -1
	for index in modules.size():
		if _is_module_completed(scheme, grade, level, index):
			completed += 1
		elif next_index < 0:
			next_index = index
	var exam := get_exam_result(scheme_id, grade)
	var exam_passed := bool(exam.get("passed", false))
	var certificate := get_certificate(scheme_id, grade)
	var total := modules.size()
	var complete := total > 0 and completed >= total and exam_passed
	return {
		"total": total,
		"completed": completed,
		"percent": 0.0 if total <= 0 else clampf(float(completed) / float(total), 0.0, 1.0),
		"exam_passed": exam_passed,
		"exam_score": int(exam.get("score", 0)),
		"exam_total": int(exam.get("total", 0)),
		"certificate_issued": not certificate.is_empty(),
		"complete": complete,
		"next_index": next_index
	}


func _is_module_completed(scheme: Dictionary, grade: int, level: Dictionary, module_index: int) -> bool:
	var modules_value: Variant = level.get("modules", [])
	if not (modules_value is Array):
		return false
	var modules: Array = modules_value as Array
	if module_index < 0 or module_index >= modules.size():
		return false
	var module: Dictionary = modules[module_index] as Dictionary
	var section_id := str(module.get("section_id", ""))
	if section_id.is_empty():
		return false
	var stickers_value: Variant = SaveManager.get_root("stickers", {})
	if stickers_value is Dictionary and (stickers_value as Dictionary).has(section_id):
		return true
	var subject_id := str(scheme.get("subject_id", ""))
	return module_index < SaveManager.get_section_index(subject_id, grade)


func is_module_completed(scheme_id: String, grade: int, module_index: int) -> bool:
	var scheme := get_scheme(scheme_id)
	var level := get_level(scheme_id, grade)
	if scheme.is_empty() or level.is_empty():
		return false
	return _is_module_completed(scheme, grade, level, module_index)


func get_module_index(scheme_id: String, grade: int, section_id: String) -> int:
	var level := get_level(scheme_id, grade)
	var modules_value: Variant = level.get("modules", [])
	if not (modules_value is Array):
		return -1
	var modules: Array = modules_value as Array
	for index in modules.size():
		if str((modules[index] as Dictionary).get("section_id", "")) == section_id:
			return index
	return -1


func get_next_module(scheme_id: String, grade: int) -> Dictionary:
	var level := get_level(scheme_id, grade)
	var modules_value: Variant = level.get("modules", [])
	if not (modules_value is Array):
		return {}
	var modules: Array = modules_value as Array
	for index in modules.size():
		if not is_module_completed(scheme_id, grade, index):
			var module: Dictionary = (modules[index] as Dictionary).duplicate(true)
			module["index"] = index
			return module
	return {}


func get_exam_result(scheme_id: String, grade: int) -> Dictionary:
	var all_value: Variant = SaveManager.get_root("fuehrerscheine", {})
	if not (all_value is Dictionary):
		return {}
	var all: Dictionary = all_value as Dictionary
	var scheme_value: Variant = all.get(scheme_id, {})
	if not (scheme_value is Dictionary):
		return {}
	var grade_value: Variant = (scheme_value as Dictionary).get(str(clampi(grade, 0, 4)), {})
	if grade_value is Dictionary:
		return (grade_value as Dictionary).duplicate(true)
	return {}


func record_exam_result(scheme_id: String, grade: int, correct: int, total: int) -> bool:
	var level := get_level(scheme_id, grade)
	if level.is_empty() or total <= 0:
		return false
	var exam_value: Variant = level.get("exam", {})
	var exam: Dictionary = {}
	if exam_value is Dictionary:
		exam = exam_value as Dictionary
	var ratio := clampf(float(exam.get("pass_ratio", DEFAULT_PASS_RATIO)), 0.1, 1.0)
	var needed := int(ceil(float(total) * ratio))
	var passed := correct >= needed
	var all_value: Variant = SaveManager.get_root("fuehrerscheine", {})
	var all: Dictionary = {}
	if all_value is Dictionary:
		all = all_value as Dictionary
	var scheme_value: Variant = all.get(scheme_id, {})
	var scheme_data: Dictionary = {}
	if scheme_value is Dictionary:
		scheme_data = scheme_value as Dictionary
	var grade_key := str(clampi(grade, 0, 4))
	var previous_value: Variant = scheme_data.get(grade_key, {})
	var previous: Dictionary = {}
	if previous_value is Dictionary:
		previous = previous_value as Dictionary
	var attempts := int(previous.get("attempts", 0)) + 1
	var best_score := maxi(int(previous.get("score", 0)), correct)
	var already_passed := bool(previous.get("passed", false))
	var entry := previous.duplicate(true)
	entry["passed"] = already_passed or passed
	entry["score"] = best_score
	entry["total"] = total
	entry["attempts"] = attempts
	entry["needed"] = needed
	entry["last_date"] = int(Time.get_unix_time_from_system())
	if passed and not already_passed:
		entry["passed_date"] = int(Time.get_unix_time_from_system())
	scheme_data[grade_key] = entry
	all[scheme_id] = scheme_data
	SaveManager.set_root("fuehrerscheine", all, true)
	if passed:
		try_issue_certificate(scheme_id, grade)
	changed.emit()
	return passed


func try_issue_certificate(scheme_id: String, grade: int) -> bool:
	if has_certificate(scheme_id, grade):
		return true
	var scheme := get_scheme(scheme_id)
	var level := get_level(scheme_id, grade)
	if scheme.is_empty() or level.is_empty():
		return false
	var modules_value: Variant = level.get("modules", [])
	var modules: Array = []
	if modules_value is Array:
		modules = modules_value as Array
	if modules.is_empty():
		return false
	for index in modules.size():
		if not _is_module_completed(scheme, grade, level, index):
			return false
	var exam := get_exam_result(scheme_id, grade)
	if not bool(exam.get("passed", false)):
		return false
	var all_value: Variant = SaveManager.get_root("certificates", {})
	var all: Dictionary = {}
	if all_value is Dictionary:
		all = all_value as Dictionary
	var scheme_value: Variant = all.get(scheme_id, {})
	var scheme_data: Dictionary = {}
	if scheme_value is Dictionary:
		scheme_data = scheme_value as Dictionary
	if scheme_data.has(str(clampi(grade, 0, 4))):
		return true
	scheme_data[str(clampi(grade, 0, 4))] = {
		"issued": int(Time.get_unix_time_from_system()),
		"name": SaveManager.get_profile_name(),
		"title": str(level.get("title", scheme.get("title", "Führerschein"))),
		"grade": clampi(grade, 0, 4)
	}
	all[scheme_id] = scheme_data
	SaveManager.set_root("certificates", all, true)
	changed.emit()
	return true


func has_certificate(scheme_id: String, grade: int) -> bool:
	return not get_certificate(scheme_id, grade).is_empty()


func get_certificate(scheme_id: String, grade: int) -> Dictionary:
	var all_value: Variant = SaveManager.get_root("certificates", {})
	if not (all_value is Dictionary):
		return {}
	var all: Dictionary = all_value as Dictionary
	var scheme_value: Variant = all.get(scheme_id, {})
	if not (scheme_value is Dictionary):
		return {}
	var entry: Variant = (scheme_value as Dictionary).get(str(clampi(grade, 0, 4)), {})
	if entry is Dictionary:
		return (entry as Dictionary).duplicate(true)
	return {}


func get_certificate_count() -> int:
	var total := 0
	for scheme_id in get_scheme_ids():
		for grade in range(5):
			if has_certificate(scheme_id, grade):
				total += 1
	return total


func get_total_progress() -> Dictionary:
	var modules_done := 0
	var modules_total := 0
	var exams_done := 0
	var certificates := 0
	for scheme_id in get_scheme_ids():
		for grade in range(5):
			var progress := get_level_progress(scheme_id, grade)
			modules_done += int(progress.get("completed", 0))
			modules_total += int(progress.get("total", 0))
			if bool(progress.get("exam_passed", false)):
				exams_done += 1
			if bool(progress.get("certificate_issued", false)):
				certificates += 1
	return {
		"modules_done": modules_done,
		"modules_total": modules_total,
		"exams_done": exams_done,
		"certificates": certificates
	}


func start_module(scheme_id: String, grade: int, section_id: String) -> bool:
	var scheme := get_scheme(scheme_id)
	if scheme.is_empty():
		return false
	var safe_grade := clampi(grade, 0, 4)
	var subject_id := str(scheme.get("subject_id", ""))
	var scene_path := SubjectRegistry.get_scene_path(subject_id)
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return false
	active_scheme_id = scheme_id
	SaveManager.set_selected_grade(safe_grade)
	_pending_launch = {
		"scheme_id": scheme_id,
		"subject_id": subject_id,
		"grade": safe_grade,
		"mode": "module",
		"section_id": section_id,
		"section_index": get_module_index(scheme_id, safe_grade, section_id)
	}
	get_tree().change_scene_to_file(scene_path)
	return true


func start_exam(scheme_id: String, grade: int) -> bool:
	var scheme := get_scheme(scheme_id)
	if scheme.is_empty():
		return false
	var safe_grade := clampi(grade, 0, 4)
	var subject_id := str(scheme.get("subject_id", ""))
	var scene_path := SubjectRegistry.get_scene_path(subject_id)
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return false
	active_scheme_id = scheme_id
	SaveManager.set_selected_grade(safe_grade)
	_pending_launch = {
		"scheme_id": scheme_id,
		"subject_id": subject_id,
		"grade": safe_grade,
		"mode": "exam",
		"section_id": "",
		"section_index": -1
	}
	get_tree().change_scene_to_file(scene_path)
	return true


func consume_launch(subject_id: String, grade: int) -> Dictionary:
	if _pending_launch.is_empty():
		return {}
	if str(_pending_launch.get("subject_id", "")) != subject_id:
		return {}
	if int(_pending_launch.get("grade", -1)) != clampi(grade, 0, 4):
		return {}
	var launch := _pending_launch.duplicate(true)
	_pending_launch.clear()
	return launch


func peek_launch() -> Dictionary:
	return _pending_launch.duplicate(true)


func clear_launch() -> void:
	_pending_launch.clear()


func finish_launch(launch: Dictionary, correct: int, total: int) -> bool:
	if str(launch.get("mode", "")) != "exam":
		return false
	return record_exam_result(str(launch.get("scheme_id", "")), int(launch.get("grade", 0)), correct, total)


func is_exam_launch(launch: Dictionary) -> bool:
	return str(launch.get("mode", "")) == "exam"


func is_module_launch(launch: Dictionary) -> bool:
	return str(launch.get("mode", "")) == "module"


func get_exam_question_count(scheme_id: String, grade: int) -> int:
	var level := get_level(scheme_id, grade)
	var exam_value: Variant = level.get("exam", {})
	if exam_value is Dictionary:
		return clampi(int((exam_value as Dictionary).get("question_count", 10)), 1, 30)
	return 10


func get_level_module_ids(scheme_id: String, grade: int) -> Array[String]:
	var ids: Array[String] = []
	var level := get_level(scheme_id, grade)
	var modules_value: Variant = level.get("modules", [])
	if modules_value is Array:
		for module in (modules_value as Array):
			if module is Dictionary:
				var section_id := str((module as Dictionary).get("section_id", ""))
				if not section_id.is_empty():
					ids.append(section_id)
	return ids


func get_view_scene_path() -> String:
	return VIEW_SCENE
