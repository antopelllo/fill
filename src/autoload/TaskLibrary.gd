extends Node

## Verwaltet vom Elternbereich erzeugte Aufgaben-Sammlungen.
## Jede Sammlung ist eine eigene JSON-Datei unter user://generated_lessons/...
## und wird nur eingebunden, wenn der Aufgaben-Generator in den
## Elterneinstellungen aktiviert ist.

signal changed

const STORAGE_ROOT := "user://generated_lessons"
const FORMAT_VERSION := 1

var _root := STORAGE_ROOT

const SUBJECT_PREFIXES := {
	"fill_deutsch": "deutsch",
	"fill_english": "english",
	"fill_sachunterricht": "sachunterricht",
	"fill_medienkompetenz": "medien",
	"fill_math": "math",
	"fill_code": "code"
}

const SUPPORTED_SUBJECTS := [
	"fill_deutsch",
	"fill_english",
	"fill_sachunterricht",
	"fill_medienkompetenz",
	"fill_math",
	"fill_code"
]


func _ready() -> void:
	_apply_test_dir()
	SaveManager.data_loaded.connect(_on_save_data_loaded)
	_ensure_storage_root()


func _apply_test_dir() -> void:
	# Test-Seam für tools/check_my_lessons.gd.
	var test_dir := OS.get_environment("FILL_LESSONS_DIR")
	if test_dir.is_empty():
		return
	_root = test_dir
	DirAccess.make_dir_recursive_absolute(_root)


func _on_save_data_loaded() -> void:
	changed.emit()


func is_enabled() -> bool:
	return SaveManager.is_task_generator_enabled()


func set_enabled(enabled: bool) -> void:
	if SaveManager.is_task_generator_enabled() == enabled:
		return
	SaveManager.set_task_generator_enabled(enabled)
	changed.emit()


func is_supported_subject(subject_id: String) -> bool:
	return SUPPORTED_SUBJECTS.has(subject_id)


func supported_subjects() -> Array[String]:
	var subjects: Array[String] = []
	for subject_id in SUPPORTED_SUBJECTS:
		subjects.append(str(subject_id))
	return subjects


func get_grade_dir(subject_id: String, grade: int) -> String:
	return "%s/%s/k%d" % [_root, subject_id, clampi(grade, 0, 4)]


func get_storage_root() -> String:
	return _root


func get_sections(subject_id: String, grade: int) -> Array[Dictionary]:
	var sections: Array[Dictionary] = []
	if not is_enabled() or not is_supported_subject(subject_id):
		return sections
	var dir_path := get_grade_dir(subject_id, grade)
	if not DirAccess.dir_exists_absolute(dir_path):
		return sections
	var files := DirAccess.get_files_at(dir_path)
	for raw_file in files:
		var file_name := str(raw_file)
		if not file_name.ends_with(".json"):
			continue
		var path := dir_path.path_join(file_name)
		var payload := _read_json(path)
		if payload.is_empty():
			continue
		var language := str(payload.get("language", _default_language(subject_id)))
		var raw_sections: Variant = payload.get("sections", [])
		if not (raw_sections is Array):
			continue
		for raw_section in raw_sections:
			if not (raw_section is Dictionary):
				continue
			var section := (raw_section as Dictionary).duplicate(true)
			var raw_tasks: Variant = section.get("tasks", [])
			if not (raw_tasks is Array):
				continue
			var clean_tasks: Array = []
			for raw_task in raw_tasks:
				if not (raw_task is Dictionary):
					continue
				var task := raw_task as Dictionary
				var task_type := str(task.get("type", section.get("type", "choice"))).to_lower()
				if subject_id == "fill_code":
					if task_type != "code":
						continue
				elif task_type == "code":
					continue
				clean_tasks.append(task.duplicate(true))
			if clean_tasks.is_empty():
				continue
			section["tasks"] = clean_tasks
			section["_generated_path"] = path
			section["_generated_task_count"] = clean_tasks.size()
			section["_generated_language"] = language
			section["_generated_subject"] = subject_id
			section["_generated_grade"] = clampi(grade, 0, 4)
			sections.append(section)
	sections.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var title_a := str(a.get("title", "")).to_lower()
		var title_b := str(b.get("title", "")).to_lower()
		if title_a == title_b:
			return str(a.get("id", "")) < str(b.get("id", ""))
		return title_a < title_b
	)
	return sections


func get_section_count(subject_id: String, grade: int) -> int:
	return get_sections(subject_id, grade).size()


func get_collection(path: String) -> Dictionary:
	if not is_generated_path(path):
		return {}
	var payload := _read_json(path)
	if payload.is_empty():
		return {}
	payload["_generated_path"] = path
	return payload


func get_collections(subject_id: String, grade: int) -> Array[Dictionary]:
	var collections: Array[Dictionary] = []
	if not is_supported_subject(subject_id):
		return collections
	var dir_path := get_grade_dir(subject_id, grade)
	if not DirAccess.dir_exists_absolute(dir_path):
		return collections
	for raw_file in DirAccess.get_files_at(dir_path):
		var file_name := str(raw_file)
		if not file_name.ends_with(".json"):
			continue
		var path := dir_path.path_join(file_name)
		var payload := _read_json(path)
		if payload.is_empty():
			continue
		payload["_generated_path"] = path
		collections.append(payload)
	collections.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sections_a: Variant = a.get("sections", [])
		var sections_b: Variant = b.get("sections", [])
		var title_a := _collection_title(sections_a)
		var title_b := _collection_title(sections_b)
		return title_a.to_lower() < title_b.to_lower()
	)
	return collections


func get_all_collections() -> Array[Dictionary]:
	var collections: Array[Dictionary] = []
	for subject_id in SUPPORTED_SUBJECTS:
		for grade in range(5):
			collections.append_array(get_collections(str(subject_id), grade))
	return collections


func get_section_by_id(subject_id: String, grade: int, section_id: String) -> Dictionary:
	var payload := get_collection(get_grade_dir(subject_id, grade).path_join("%s.json" % section_id))
	if payload.is_empty():
		return {}
	var sections_value: Variant = payload.get("sections", [])
	if sections_value is Array:
		for raw_section in (sections_value as Array):
			if raw_section is Dictionary and str((raw_section as Dictionary).get("id", "")) == section_id:
				return (raw_section as Dictionary).duplicate(true)
	return {}


func make_section_id(subject_id: String, grade: int) -> String:
	var prefix := str(SUBJECT_PREFIXES.get(subject_id, "task"))
	var stamp := int(Time.get_unix_time_from_system())
	var base := "gen_%s_k%d_%d" % [prefix, clampi(grade, 0, 4), stamp]
	var candidate := base
	var counter := 1
	while _section_id_exists(subject_id, grade, candidate):
		candidate = "%s_%d" % [base, counter]
		counter += 1
	return candidate


func make_task_id(section_id: String, existing_tasks: Array) -> String:
	var prefix := section_id if not section_id.is_empty() else "gen_task"
	var highest := 0
	for raw_task in existing_tasks:
		if not (raw_task is Dictionary):
			continue
		var task_id := str((raw_task as Dictionary).get("id", ""))
		var marker := task_id.find("_t")
		if marker < 0:
			continue
		var number_text := task_id.substr(marker + 2)
		if number_text.is_valid_int():
			highest = maxi(highest, int(number_text))
	return "%s_t%02d" % [prefix, highest + 1]


func save_collection(subject_id: String, grade: int, section: Dictionary, existing_path: String = "") -> Dictionary:
	if not is_supported_subject(subject_id):
		return {"ok": false, "message": "Dieses Fach unterstützt keine eigenen Aufgaben."}
	var safe_grade := clampi(grade, 0, 4)
	var cleaned := _clean_section(section)
	if cleaned.is_empty():
		return {"ok": false, "message": "Bitte zuerst eine Aufgabe anlegen."}
	if str(cleaned.get("id", "")).is_empty():
		cleaned["id"] = make_section_id(subject_id, safe_grade)
	var file_name := "%s.json" % str(cleaned.get("id", "")).validate_filename()
	var path := get_grade_dir(subject_id, safe_grade).path_join(file_name)
	var created_at := str(section.get("_created_at", "")).strip_edges()
	if created_at.is_empty():
		created_at = Time.get_datetime_string_from_system(true)
	var payload := {
		"generated": true,
		"generator_version": FORMAT_VERSION,
		"subject": subject_id,
		"grade": safe_grade,
		"language": _default_language(subject_id),
		"created_at": created_at,
		"updated_at": Time.get_datetime_string_from_system(true),
		"sections": [cleaned]
	}
	if not _write_json(path, payload):
		return {"ok": false, "message": "Die JSON-Datei konnte nicht gespeichert werden."}
	if not existing_path.is_empty() and existing_path != path and FileAccess.file_exists(existing_path) and is_generated_path(existing_path):
		DirAccess.remove_absolute(existing_path)
	changed.emit()
	return {"ok": true, "path": path, "message": "Sammlung gespeichert."}


func delete_collection(path: String) -> bool:
	if not is_generated_path(path) or not FileAccess.file_exists(path):
		return false
	var remove_error := DirAccess.remove_absolute(path)
	if remove_error != OK:
		return false
	_prune_empty_dirs(path.get_base_dir())
	changed.emit()
	return true


func delete_task(path: String, task_id: String) -> Dictionary:
	if not is_generated_path(path) or not FileAccess.file_exists(path):
		return {"ok": false, "message": "Sammlung nicht gefunden."}
	var payload := _read_json(path)
	if payload.is_empty():
		return {"ok": false, "message": "Sammlung ist beschädigt."}
	var sections: Variant = payload.get("sections", [])
	if not (sections is Array) or (sections as Array).is_empty():
		return {"ok": false, "message": "Sammlung enthält keinen Abschnitt."}
	var section: Dictionary = (sections as Array)[0] as Dictionary
	var tasks: Variant = section.get("tasks", [])
	if not (tasks is Array):
		return {"ok": false, "message": "Aufgabenliste fehlt."}
	var kept: Array = []
	var removed := false
	for raw_task in tasks:
		if raw_task is Dictionary and str((raw_task as Dictionary).get("id", "")) == task_id:
			removed = true
			continue
		kept.append(raw_task)
	if not removed:
		return {"ok": false, "message": "Aufgabe nicht gefunden."}
	if kept.is_empty():
		delete_collection(path)
		return {"ok": true, "message": "Letzte Aufgabe gelöscht – die Sammlung wurde entfernt.", "deleted_collection": true}
	section["tasks"] = kept
	payload["sections"] = [section]
	payload["updated_at"] = Time.get_datetime_string_from_system(true)
	payload.erase("_generated_path")
	if not _write_json(path, payload):
		return {"ok": false, "message": "Die Änderung konnte nicht gespeichert werden."}
	changed.emit()
	return {"ok": true, "message": "Aufgabe gelöscht.", "deleted_collection": false}


func is_generated_path(path: String) -> bool:
	return path.begins_with(_root + "/")


func _clean_section(section: Dictionary) -> Dictionary:
	var cleaned := section.duplicate(true)
	cleaned.erase("_generated_path")
	cleaned.erase("_generated_task_count")
	cleaned.erase("_generated_language")
	cleaned.erase("_generated_subject")
	cleaned.erase("_generated_grade")
	cleaned.erase("_created_at")
	cleaned["title"] = str(cleaned.get("title", "")).strip_edges()
	if cleaned["title"].is_empty():
		cleaned["title"] = "Eigene Aufgaben"
	cleaned["id"] = str(cleaned.get("id", "")).strip_edges()
	var tasks: Variant = cleaned.get("tasks", [])
	if not (tasks is Array) or (tasks as Array).is_empty():
		return {}
	var kept: Array = []
	for raw_task in tasks:
		if not (raw_task is Dictionary):
			continue
		var task := (raw_task as Dictionary).duplicate(true)
		if not task.has("id") or str(task.get("id", "")).is_empty():
			task["id"] = make_task_id(cleaned["id"], kept)
		if not task.has("type"):
			task["type"] = "choice"
		if not task.has("prompt") or str(task.get("prompt", "")).strip_edges().is_empty():
			continue
		kept.append(task)
	if kept.is_empty():
		return {}
	cleaned["tasks"] = kept
	if not cleaned.has("instruction"):
		cleaned["instruction"] = str(cleaned.get("title", ""))
	return cleaned


func _default_language(subject_id: String) -> String:
	return "en" if subject_id == "fill_english" else "de"


func _collection_title(sections_value: Variant) -> String:
	if sections_value is Array and not (sections_value as Array).is_empty():
		var first: Variant = (sections_value as Array)[0]
		if first is Dictionary:
			return str((first as Dictionary).get("title", ""))
	return ""


func _section_id_exists(subject_id: String, grade: int, section_id: String) -> bool:
	var path := get_grade_dir(subject_id, grade).path_join("%s.json" % section_id)
	return FileAccess.file_exists(path)


func _ensure_storage_root() -> void:
	if not DirAccess.dir_exists_absolute(_root):
		DirAccess.make_dir_recursive_absolute(_root)


func _prune_empty_dirs(dir_path: String) -> void:
	var current := dir_path
	while current.begins_with(_root + "/") and DirAccess.dir_exists_absolute(current):
		var entries := DirAccess.get_directories_at(current)
		var files := DirAccess.get_files_at(current)
		if not entries.is_empty() or not files.is_empty():
			return
		DirAccess.remove_absolute(current)
		current = current.get_base_dir()


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed as Dictionary
	push_warning("TaskLibrary: Ungültiges JSON in " + path)
	return {}


func _write_json(path: String, data: Dictionary) -> bool:
	var dir_path := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir_path):
		var dir_error := DirAccess.make_dir_recursive_absolute(dir_path)
		if dir_error != OK:
			push_error("TaskLibrary: Ordner kann nicht erstellt werden: " + dir_path)
			return false
	var tmp_path := path + ".tmp"
	var file := FileAccess.open(tmp_path, FileAccess.WRITE)
	if file == null:
		push_error("TaskLibrary: Datei kann nicht geschrieben werden: " + tmp_path)
		return false
	file.store_string(JSON.stringify(data, "\t", false))
	file.flush()
	file.close()
	var verify: Variant = JSON.parse_string(FileAccess.get_file_as_string(tmp_path))
	if not (verify is Dictionary):
		push_error("TaskLibrary: Geschriebene JSON-Datei ist ungültig.")
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
		return false
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
	var rename_error := DirAccess.rename_absolute(tmp_path, path)
	if rename_error != OK:
		var fallback := FileAccess.open(path, FileAccess.WRITE)
		if fallback == null:
			push_error("TaskLibrary: Speichern fehlgeschlagen (%s)." % error_string(rename_error))
			return false
		fallback.store_string(JSON.stringify(data, "\t", false))
		fallback.flush()
		fallback.close()
		if FileAccess.file_exists(tmp_path):
			DirAccess.remove_absolute(tmp_path)
	return true