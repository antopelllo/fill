extends Node

## Sammelt die selbst erstellten Lektionen aus Elternbereich und Creator,
## markiert die neueste Eltern-Lektion und startet eine Lektion direkt über
## ihre section_id. Der normale Lehrpfad wird dabei nicht verändert.

signal catalog_changed

const SOURCE_PARENT := "parent"
const SOURCE_CREATOR := "creator"
const MODE_CUSTOM := "custom"

var _pending_launch: Dictionary = {}
var _return_to_catalog := false


func _ready() -> void:
	TaskLibrary.changed.connect(_on_catalog_changed)
	ContentPacks.changed.connect(_on_catalog_changed)
	SaveManager.data_loaded.connect(_on_catalog_changed)


func _on_catalog_changed() -> void:
	catalog_changed.emit()


func get_catalog(include_disabled_parent := false) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var latest_key := get_latest_parent_key()
	if include_disabled_parent or TaskLibrary.is_enabled():
		for payload in TaskLibrary.get_all_collections():
			var path := str(payload.get("_generated_path", ""))
			var subject_id := str(payload.get("subject", ""))
			var grade := int(payload.get("grade", 0))
			var language := str(payload.get("language", _default_language(subject_id)))
			var created_at := str(payload.get("created_at", ""))
			var updated_at := str(payload.get("updated_at", ""))
			var sections_value: Variant = payload.get("sections", [])
			if not (sections_value is Array):
				continue
			for raw_section in (sections_value as Array):
				if not (raw_section is Dictionary):
					continue
				var section := raw_section as Dictionary
				var section_id := str(section.get("id", ""))
				if section_id.is_empty():
					continue
				var playable := _playable_tasks(section, subject_id)
				if playable.is_empty():
					continue
				var key := "parent:%s:%s" % [path, section_id]
				entries.append({
					"key": key,
					"source": SOURCE_PARENT,
					"source_label": "Eltern",
					"subject_id": subject_id,
					"grade": clampi(grade, 0, 4),
					"title": str(section.get("title", "Eigene Aufgaben")),
					"section_id": section_id,
					"task_count": playable.size(),
					"created_at": created_at,
					"updated_at": updated_at,
					"path": path,
					"language": language,
					"pack_id": "",
					"pack_title": "",
					"pack_author": "",
					"is_latest_parent": key == latest_key
				})
	for lesson in ContentPacks.get_all_lessons():
		var section: Dictionary = lesson.get("section", {}) as Dictionary
		var subject_id := str(lesson.get("subject_id", ""))
		var section_id := str(section.get("id", ""))
		if section_id.is_empty():
			continue
		var playable := _playable_tasks(section, subject_id)
		if playable.is_empty():
			continue
		var pack_id := str(lesson.get("pack_id", ""))
		var grade := int(lesson.get("grade", 0))
		entries.append({
			"key": "creator:%s:%s:%d:%s" % [pack_id, subject_id, grade, section_id],
			"source": SOURCE_CREATOR,
			"source_label": "Creator",
			"subject_id": subject_id,
			"grade": clampi(grade, 0, 4),
			"title": str(section.get("title", lesson.get("pack_title", "Creator-Lektion"))),
			"section_id": section_id,
			"task_count": playable.size(),
			"created_at": str(lesson.get("created_at", "")),
			"updated_at": "",
			"path": "",
			"language": str(lesson.get("language", _default_language(subject_id))),
			"pack_id": pack_id,
			"pack_title": str(lesson.get("pack_title", "")),
			"pack_author": str(lesson.get("pack_author", "")),
			"is_latest_parent": false
		})
	return entries


func get_counts(include_disabled_parent := false) -> Dictionary:
	var counts := {"all": 0, "parent": 0, "creator": 0}
	for entry in get_catalog(include_disabled_parent):
		counts["all"] = int(counts["all"]) + 1
		var source := str(entry.get("source", ""))
		if counts.has(source):
			counts[source] = int(counts[source]) + 1
	return counts


func has_lessons(include_disabled_parent := false) -> bool:
	return not get_catalog(include_disabled_parent).is_empty()


func get_latest_parent_key() -> String:
	var best_key := ""
	var best_created := ""
	var best_updated := ""
	for payload in TaskLibrary.get_all_collections():
		var path := str(payload.get("_generated_path", ""))
		var subject_id := str(payload.get("subject", ""))
		var created_at := str(payload.get("created_at", ""))
		var updated_at := str(payload.get("updated_at", ""))
		var sections_value: Variant = payload.get("sections", [])
		if not (sections_value is Array):
			continue
		for raw_section in (sections_value as Array):
			if not (raw_section is Dictionary):
				continue
			var section := raw_section as Dictionary
			var section_id := str(section.get("id", ""))
			if section_id.is_empty() or _playable_tasks(section, subject_id).is_empty():
				continue
			var key := "parent:%s:%s" % [path, section_id]
			var newer := created_at > best_created \
				or (created_at == best_created and updated_at > best_updated) \
				or (created_at == best_created and updated_at == best_updated and (best_key.is_empty() or key < best_key))
			if newer:
				best_key = key
				best_created = created_at
				best_updated = updated_at
	return best_key


func get_latest_parent_created_at() -> String:
	var key := get_latest_parent_key()
	if key.is_empty():
		return ""
	for entry in get_catalog(true):
		if str(entry.get("key", "")) == key:
			return str(entry.get("created_at", ""))
	return ""


func build_launch(entry: Dictionary) -> Dictionary:
	var subject_id := str(entry.get("subject_id", ""))
	var grade := clampi(int(entry.get("grade", 0)), 0, 4)
	var section_id := str(entry.get("section_id", ""))
	if subject_id.is_empty() or section_id.is_empty():
		return {}
	if not SubjectRegistry.has_subject(subject_id) or not SubjectRegistry.is_grade_supported(subject_id, grade):
		return {}
	return {
		"mode": MODE_CUSTOM,
		"source": str(entry.get("source", "")),
		"subject_id": subject_id,
		"grade": grade,
		"section_id": section_id,
		"path": str(entry.get("path", "")),
		"pack_id": str(entry.get("pack_id", "")),
		"language": str(entry.get("language", _default_language(subject_id)))
	}


func start_lesson(entry: Dictionary, return_to_catalog := true) -> bool:
	var launch := build_launch(entry)
	if launch.is_empty():
		return false
	if load_tasks(launch).is_empty():
		return false
	var scene_path := SubjectRegistry.get_scene_path(str(launch.get("subject_id", "")))
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return false
	SaveManager.set_selected_grade(int(launch.get("grade", 0)))
	_pending_launch = launch
	_return_to_catalog = return_to_catalog
	SceneTransition.change_scene(scene_path)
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


func is_custom_launch(launch: Dictionary) -> bool:
	return str(launch.get("mode", "")) == MODE_CUSTOM


func should_reopen_catalog() -> bool:
	var value := _return_to_catalog
	_return_to_catalog = false
	return value


func load_tasks(launch: Dictionary) -> Array[Dictionary]:
	var section := _find_section(launch)
	if section.is_empty():
		return []
	var subject_id := str(launch.get("subject_id", ""))
	var tasks_value: Variant = section.get("tasks", [])
	if not (tasks_value is Array):
		return []
	var filtered := section.duplicate(true)
	var kept: Array = []
	for raw_task in (tasks_value as Array):
		if not (raw_task is Dictionary):
			continue
		var task_type := str((raw_task as Dictionary).get("type", section.get("type", "choice"))).to_lower()
		if subject_id == "fill_code":
			if task_type != "code":
				continue
		elif task_type == "code":
			continue
		kept.append(raw_task)
	if kept.is_empty():
		return []
	filtered["tasks"] = kept
	if subject_id == "fill_code":
		return CodeLessonLoader.load_tasks_from_section(filtered)
	var language := str(filtered.get("_generated_language", filtered.get("_pack_language", launch.get("language", _default_language(subject_id)))))
	return LessonLoader.prepare_section_tasks(filtered, language)


func _find_section(launch: Dictionary) -> Dictionary:
	var source := str(launch.get("source", ""))
	var section_id := str(launch.get("section_id", ""))
	var subject_id := str(launch.get("subject_id", ""))
	var grade := clampi(int(launch.get("grade", 0)), 0, 4)
	if source == SOURCE_PARENT:
		var path := str(launch.get("path", ""))
		var payload := TaskLibrary.get_collection(path) if not path.is_empty() else {}
		if not payload.is_empty():
			var language := str(payload.get("language", _default_language(subject_id)))
			var sections_value: Variant = payload.get("sections", [])
			if sections_value is Array:
				for raw_section in (sections_value as Array):
					if not (raw_section is Dictionary):
						continue
					var section := (raw_section as Dictionary).duplicate(true)
					if str(section.get("id", "")) == section_id:
						section["_generated_language"] = language
						return section
		var fallback := TaskLibrary.get_section_by_id(subject_id, grade, section_id)
		if not fallback.is_empty():
			fallback["_generated_language"] = _default_language(subject_id)
			return fallback
	elif source == SOURCE_CREATOR:
		var pack_id := str(launch.get("pack_id", ""))
		var payload := ContentPacks.get_pack(pack_id) if not pack_id.is_empty() else {}
		if not payload.is_empty():
			var language := str(payload.get("language", _default_language(subject_id)))
			var sections_value: Variant = payload.get("sections", [])
			if sections_value is Array:
				for raw_entry in (sections_value as Array):
					if not (raw_entry is Dictionary):
						continue
					var entry := raw_entry as Dictionary
					if str(entry.get("subject", "")) != subject_id or int(entry.get("grade", -1)) != grade:
						continue
					var section_value: Variant = entry.get("section", {})
					if not (section_value is Dictionary):
						continue
					var section := (section_value as Dictionary).duplicate(true)
					if str(section.get("id", "")) == section_id:
						section["_pack_language"] = language
						return section
		var fallback := ContentPacks.get_section_by_id(subject_id, grade, section_id)
		if not fallback.is_empty():
			fallback["_pack_language"] = _default_language(subject_id)
			return fallback
	var fallback_parent := TaskLibrary.get_section_by_id(subject_id, grade, section_id)
	if not fallback_parent.is_empty():
		fallback_parent["_generated_language"] = _default_language(subject_id)
		return fallback_parent
	var fallback_creator := ContentPacks.get_section_by_id(subject_id, grade, section_id)
	if not fallback_creator.is_empty():
		fallback_creator["_pack_language"] = _default_language(subject_id)
		return fallback_creator
	return {}


func _playable_tasks(section: Dictionary, subject_id: String) -> Array:
	var tasks: Array = []
	var tasks_value: Variant = section.get("tasks", [])
	if not (tasks_value is Array):
		return tasks
	for raw_task in (tasks_value as Array):
		if not (raw_task is Dictionary):
			continue
		var task_type := str((raw_task as Dictionary).get("type", section.get("type", "choice"))).to_lower()
		if subject_id == "fill_code":
			if task_type == "code":
				tasks.append(raw_task)
		elif task_type != "code":
			tasks.append(raw_task)
	return tasks


func _default_language(subject_id: String) -> String:
	return "en" if subject_id == "fill_english" else "de"
