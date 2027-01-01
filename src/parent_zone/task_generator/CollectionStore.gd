class_name CollectionStore
extends RefCounted

## Reine Sammlungs-Persistenzlogik des Eltern-Generators (ohne UI).


static func create_collection(subject_id: String, grade: int) -> Dictionary:
	return {
		"id": TaskLibrary.make_section_id(subject_id, grade),
		"title": "Neue Sammlung",
		"instruction": "",
		"type": "choice",
		"tasks": []
	}


static func load_collection(path: String) -> Dictionary:
	return TaskLibrary.get_collection(path)


static func first_section(payload: Dictionary) -> Dictionary:
	var sections: Variant = payload.get("sections", [])
	if not (sections is Array) or (sections as Array).is_empty():
		return {}
	return ((sections as Array)[0] as Dictionary).duplicate(true)


static func save_collection(collection: Dictionary, subject_id: String, grade: int, path: String, title_text: String, instruction_text: String, created_at: String) -> Dictionary:
	var tasks: Variant = collection.get("tasks", [])
	if not (tasks is Array) or (tasks as Array).is_empty():
		return {"ok": false, "message": "Bitte zuerst mindestens eine Aufgabe anlegen."}
	collection["title"] = title_text.strip_edges()
	if str(collection["title"]).is_empty():
		collection["title"] = "Eigene Aufgaben"
	collection["instruction"] = instruction_text.strip_edges()
	collection["type"] = str(collection.get("type", "choice"))
	collection["_created_at"] = created_at
	return TaskLibrary.save_collection(subject_id, grade, collection, path)


static func delete_collection(path: String) -> bool:
	return TaskLibrary.delete_collection(path)


static func duplicate_task(collection: Dictionary, index: int) -> bool:
	var tasks: Variant = collection.get("tasks", [])
	if not (tasks is Array) or index < 0 or index >= (tasks as Array).size():
		return false
	var copy := ((tasks as Array)[index] as Dictionary).duplicate(true)
	copy["id"] = TaskLibrary.make_task_id(str(collection.get("id", "")), tasks as Array)
	(tasks as Array).append(copy)
	collection["tasks"] = tasks
	return true


static func build_launch_entry(payload: Dictionary, path: String, fallback_subject: String, fallback_grade: int) -> Dictionary:
	var sections_value: Variant = payload.get("sections", [])
	if not (sections_value is Array) or (sections_value as Array).is_empty():
		return {}
	var section: Dictionary = (sections_value as Array)[0] as Dictionary
	return {
		"source": "parent",
		"subject_id": str(payload.get("subject", fallback_subject)),
		"grade": int(payload.get("grade", fallback_grade)),
		"section_id": str(section.get("id", "")),
		"title": str(section.get("title", "Eigene Aufgaben")),
		"task_count": (section.get("tasks", []) as Array).size(),
		"created_at": str(payload.get("created_at", "")),
		"updated_at": str(payload.get("updated_at", "")),
		"path": path,
		"language": str(payload.get("language", "de")),
		"source_label": "Eltern",
		"pack_id": "",
		"pack_title": "",
		"pack_author": ""
	}
