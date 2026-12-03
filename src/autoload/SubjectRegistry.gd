extends Node

signal subjects_changed

const MIN_GRADE := 0
const MAX_GRADE := 4

const DEFAULT_SUBJECTS := [
	{
		"id": "fill_math",
		"display_name": "FillMath",
		"tagline": "Rechnen mit Fill",
		"description": "Plus, Minus, Mal und Geteilt - passend zur Klassenstufe.",
		"color": "#1769E0",
		"scene": "res://src/subjects/fill_math/MathRunner.tscn",
		"active": true,
		"order": 1,
		"grades": [0, 1, 2, 3, 4],
		"input_mode": "numpad"
	},
	{
		"id": "fill_deutsch",
		"display_name": "FillDeutsch",
		"tagline": "Lesen und Schreiben",
		"description": "Diktate, Wortschatz und kleine Geschichten mit Fill.",
		"color": "#F28C00",
		"scene": "res://src/subjects/fill_deutsch/DeutschRunner.tscn",
		"active": true,
		"order": 2,
		"grades": [0, 1, 2, 3, 4],
		"input_mode": "keyboard"
	},
	{
		"id": "fill_english",
		"display_name": "FillEnglish",
		"tagline": "Erste englische Wörter",
		"description": "Tiere, Farben und Alltagswörter auf Englisch.",
		"color": "#E33B3B",
		"scene": "res://src/subjects/fill_english/EnglishRunner.tscn",
		"active": true,
		"order": 3,
		"grades": [1, 2, 3, 4],
		"input_mode": "choice"
	},
	{
		"id": "fill_code",
		"display_name": "FillCode",
		"tagline": "Spielerisch programmieren",
		"description": "Logik und kleine Programmierrätsel für junge Entdecker.",
		"color": "#8B3FE8",
		"scene": "res://src/subjects/fill_code/CodeRunner.tscn",
		"active": true,
		"order": 4,
		"grades": [0, 1, 2, 3, 4],
		"input_mode": "code"
	},
	{
		"id": "fill_sachunterricht",
		"display_name": "FillSach",
		"tagline": "Natur und Technik",
		"description": "Tiere, Wetter, Körper und einfache Experimente mit Fill.",
		"color": "#2E8B57",
		"scene": "res://src/subjects/fill_sachunterricht/SachunterrichtRunner.tscn",
		"active": true,
		"order": 5,
		"grades": [0, 1, 2, 3, 4],
		"input_mode": "choice"
	},
	{
		"id": "fill_medienkompetenz",
		"display_name": "FillMedien",
		"tagline": "Digital und sicher",
		"description": "Werbung, Privatsphäre, Quellen und ein sicherer Umgang mit Medien.",
		"color": "#1769A8",
		"scene": "res://src/subjects/fill_medienkompetenz/MedienkompetenzRunner.tscn",
		"active": true,
		"order": 6,
		"grades": [0, 1, 2, 3, 4],
		"input_mode": "choice"
	}
]

var _subjects: Dictionary = {}
var _section_cache: Dictionary = {}

const LESSON_PREFIXES := {
	"fill_deutsch": "deutsch",
	"fill_english": "english",
	"fill_code": "code",
	"fill_sachunterricht": "sachunterricht",
	"fill_medienkompetenz": "medien"
}


func _ready() -> void:
	for config in DEFAULT_SUBJECTS:
		register_subject(config as Dictionary)
	if is_instance_valid(TaskLibrary):
		TaskLibrary.changed.connect(_on_task_library_changed)
	if is_instance_valid(ContentPacks):
		ContentPacks.changed.connect(_on_task_library_changed)


func _on_task_library_changed() -> void:
	_section_cache.clear()


func invalidate_section_cache() -> void:
	_section_cache.clear()


func register_subject(config: Dictionary) -> bool:
	var subject_id := str(config.get("id", "")).strip_edges()
	if subject_id.is_empty():
		push_warning("SubjectRegistry: Fach ohne id wurde ignoriert.")
		return false
	var normalized := {
		"id": subject_id,
		"display_name": str(config.get("display_name", subject_id.capitalize())),
		"tagline": str(config.get("tagline", "")),
		"description": str(config.get("description", "")),
		"color": str(config.get("color", "#1769E0")),
		"scene": str(config.get("scene", "")),
		"active": bool(config.get("active", false)),
		"order": int(config.get("order", _subjects.size() + 1)),
		"grades": _normalize_grades(config.get("grades", [])),
		"input_mode": str(config.get("input_mode", "choice"))
	}
	_subjects[subject_id] = normalized
	subjects_changed.emit()
	return true


func unregister_subject(subject_id: String) -> void:
	if _subjects.has(subject_id):
		_subjects.erase(subject_id)
		subjects_changed.emit()


func has_subject(subject_id: String) -> bool:
	return _subjects.has(subject_id)


func get_subject(subject_id: String) -> Dictionary:
	var entry: Variant = _subjects.get(subject_id, {})
	if entry is Dictionary:
		return (entry as Dictionary).duplicate(true)
	return {}


func get_subjects() -> Array[Dictionary]:
	var subjects: Array[Dictionary] = []
	for subject_id in _subjects.keys():
		subjects.append((_subjects[subject_id] as Dictionary).duplicate(true))
	subjects.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("order", 999)) < int(b.get("order", 999))
	)
	return subjects


func get_active_subjects() -> Array[Dictionary]:
	var active_subjects: Array[Dictionary] = []
	for subject in get_subjects():
		if bool(subject.get("active", false)):
			active_subjects.append(subject)
	return active_subjects


func get_subject_ids() -> Array[String]:
	var ids: Array[String] = []
	for subject in get_subjects():
		ids.append(str(subject.get("id", "")))
	return ids


func is_active(subject_id: String) -> bool:
	var subject := get_subject(subject_id)
	return bool(subject.get("active", false))


func set_subject_active(subject_id: String, active: bool) -> void:
	if not _subjects.has(subject_id):
		return
	var entry: Dictionary = _subjects[subject_id]
	entry["active"] = active
	_subjects[subject_id] = entry
	subjects_changed.emit()


func get_scene_path(subject_id: String) -> String:
	var subject := get_subject(subject_id)
	return str(subject.get("scene", ""))


func has_scene(subject_id: String) -> bool:
	var path := get_scene_path(subject_id)
	return not path.is_empty() and ResourceLoader.exists(path)


func is_grade_supported(subject_id: String, grade: int) -> bool:
	var subject := get_subject(subject_id)
	if subject.is_empty():
		return false
	var grades: Variant = subject.get("grades", [])
	if not (grades is Array):
		return false
	return (grades as Array).has(clampi(grade, MIN_GRADE, MAX_GRADE))


func nearest_supported_grade(subject_id: String, grade: int) -> int:
	var subject := get_subject(subject_id)
	if subject.is_empty():
		return clampi(grade, MIN_GRADE, MAX_GRADE)
	var grades_value: Variant = subject.get("grades", [])
	if not (grades_value is Array) or (grades_value as Array).is_empty():
		return clampi(grade, MIN_GRADE, MAX_GRADE)
	var best := clampi(grade, MIN_GRADE, MAX_GRADE)
	var best_distance := 99
	for value in (grades_value as Array):
		var candidate := clampi(int(value), MIN_GRADE, MAX_GRADE)
		var distance := absi(candidate - grade)
		if distance < best_distance:
			best = candidate
			best_distance = distance
	return best


func get_section_count(subject_id: String, grade: int) -> int:
	return _sections_for(subject_id, grade).size()


func get_section_title(subject_id: String, grade: int, index: int) -> String:
	var sections := _sections_for(subject_id, grade)
	if sections.is_empty():
		return ""
	var safe_index := posmod(index, sections.size())
	var entry: Variant = sections[safe_index]
	if entry is Dictionary:
		var title := str((entry as Dictionary).get("title", "")).strip_edges()
		if not title.is_empty():
			return title
	return "Abschnitt %d" % (safe_index + 1)


func _sections_for(subject_id: String, grade: int) -> Array:
	var safe_grade := clampi(grade, MIN_GRADE, MAX_GRADE)
	var cache_key := "%s:%d" % [subject_id, safe_grade]
	if _section_cache.has(cache_key):
		var cached: Variant = _section_cache[cache_key]
		return cached as Array
	var sections: Array = []
	if subject_id == "fill_math":
		sections = MathGenerator.get_sections(safe_grade)
		if TaskLibrary.is_enabled():
			sections.append_array(TaskLibrary.get_sections(subject_id, safe_grade))
		if is_instance_valid(ContentPacks):
			sections.append_array(ContentPacks.get_sections(subject_id, safe_grade))
	else:
		var prefix := str(LESSON_PREFIXES.get(subject_id, ""))
		if not prefix.is_empty():
			var data := LessonLoader.load_subject(subject_id, safe_grade)
			var raw: Variant = data.get("sections", [])
			if raw is Array:
				for entry in raw:
					if entry is Dictionary:
						sections.append((entry as Dictionary).duplicate(true))
	_section_cache[cache_key] = sections
	return sections


func _normalize_grades(raw: Variant) -> Array[int]:
	var grades: Array[int] = []
	if raw is Array:
		for entry in raw:
			var grade := int(entry)
			if grade >= MIN_GRADE and grade <= MAX_GRADE and not grades.has(grade):
				grades.append(grade)
	if grades.is_empty():
		for grade in range(MIN_GRADE, MAX_GRADE + 1):
			grades.append(grade)
	return grades
