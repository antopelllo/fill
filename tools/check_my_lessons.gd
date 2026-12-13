extends SceneTree

## Prüft den Katalog „Meine Lektionen“: Eltern-Sammlungen, Creator-Pakete,
## neueste Eltern-Lektion, Direktstart-Aufgaben und den Shine der neuesten Karte.
##
## Aufruf:
##   FILL_LESSONS_DIR=/tmp/fill-lessons FILL_PACK_DIR=/tmp/fill-packs \
##     FILL_SAVE_DIR=/tmp/fill-save godot --headless --path . \
##     --script res://tools/check_my_lessons.gd

var _errors: Array[String] = []
var _library: Node
var _packs: Node
var _launcher: Node


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	_library = root.get_node_or_null("/root/TaskLibrary")
	_packs = root.get_node_or_null("/root/ContentPacks")
	_launcher = root.get_node_or_null("/root/LessonLaunchManager")
	if _library == null or _packs == null or _launcher == null:
		_errors.append("TaskLibrary, ContentPacks oder LessonLaunchManager fehlt.")
		_finish()
		return
	_library.call("set_enabled", true)
	var older := _make_parent("fill_deutsch", 2, "de_parent_old", "Alte Lektion", "2026-12-10T10:00:00", [
		{"id": "old_t01", "type": "choice", "prompt": "Alt?", "choices": ["Ja", "Nein"], "answer": "Ja"}
	])
	var newer := _make_parent("fill_deutsch", 2, "de_parent_new", "Neue Lektion", "2026-12-10T11:00:00", [
		{"id": "new_t01", "type": "choice", "prompt": "Neu?", "choices": ["Ja", "Nein"], "answer": "Ja"},
		{"id": "new_t02", "type": "choice", "prompt": "Noch neu?", "choices": ["Ja", "Nein"], "answer": "Ja"}
	])
	var pack_result: Dictionary = _packs.call("install_from_text", JSON.stringify(_make_pack()))
	if not bool(pack_result.get("ok", false)):
		_errors.append("Creator-Paket ließ sich nicht installieren: %s" % str(pack_result.get("message", "")))
	var catalog: Array = _launcher.call("get_catalog", true)
	if catalog.size() != 4:
		_errors.append("Katalog enthält %d statt 4 Lektionen." % catalog.size())
	var latest_count := 0
	var latest_key := ""
	for entry in catalog:
		if bool(entry.get("is_latest_parent", false)):
			latest_count += 1
			latest_key = str(entry.get("key", ""))
	if latest_count != 1:
		_errors.append("Es gibt %d statt genau eine neueste Eltern-Lektion." % latest_count)
	elif not latest_key.contains("de_parent_new"):
		_errors.append("Die neueste Eltern-Lektion ist nicht die neue Sammlung: %s" % latest_key)
	if not _entry_has_tasks(catalog, "fill_deutsch", "de_parent_new", 2):
		_errors.append("Eltern-Lektion lädt nicht beide Aufgaben.")
	if not _entry_has_tasks(catalog, "fill_math", "creator_math_s01", 1):
		_errors.append("Creator-Mathe-Lektion lädt nicht.")
	if not _entry_has_tasks(catalog, "fill_code", "creator_code_s01", 1):
		_errors.append("Creator-Code-Lektion lädt nicht.")

	var scene := load("res://src/core_ui/MyLessonsView.tscn") as PackedScene
	if scene == null:
		_errors.append("MyLessonsView.tscn lädt nicht.")
	else:
		var view := scene.instantiate() as Node
		root.add_child(view)
		await process_frame
		await process_frame
		view.call("setup", {"include_disabled_parent": true})
		await process_frame
		await process_frame
		var shine_materials: Array = view.get("_shine_materials")
		if shine_materials.size() != 1:
			_errors.append("Die neueste Eltern-Karte hat %d statt einen Shine." % shine_materials.size())
		else:
			await create_timer(1.6).timeout
			var material := shine_materials[0] as ShaderMaterial
			var position := float(material.get_shader_parameter("shine_position"))
			if is_equal_approx(position, -0.4):
				_errors.append("Der Shine der neuesten Eltern-Karte wurde nicht gestartet.")
		view.queue_free()
		await process_frame

	_library.call("delete_collection", older)
	_library.call("delete_collection", newer)
	_packs.call("remove_pack", "test_creator_pack")
	_library.call("set_enabled", false)
	_finish()


func _make_parent(subject_id: String, grade: int, section_id: String, title: String, created_at: String, tasks: Array) -> String:
	var section := {
		"id": section_id,
		"title": title,
		"type": "mixed",
		"tasks": tasks,
		"_created_at": created_at
	}
	var result: Dictionary = _library.call("save_collection", subject_id, grade, section)
	if not bool(result.get("ok", false)):
		_errors.append("Eltern-Sammlung %s konnte nicht gespeichert werden: %s" % [section_id, str(result.get("message", ""))])
		return ""
	return str(result.get("path", ""))


func _make_pack() -> Dictionary:
	return {
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "test_creator_pack",
		"title": "Test Creator",
		"version": "1.0.0",
		"author": "Creator",
		"language": "de",
		"created_at": "2026-12-10T12:00:00",
		"min_app_version": "1.0.0",
		"sections": [
			{
				"subject": "fill_math",
				"grade": 1,
				"section": {
					"id": "creator_math_s01",
					"title": "Creator Mathe",
					"type": "mixed",
					"tasks": [{"id": "cm_t01", "type": "numpad", "prompt": "2 + 2?", "answer": "4"}]
				}
			},
			{
				"subject": "fill_code",
				"grade": 1,
				"section": {
					"id": "creator_code_s01",
					"title": "Creator Code",
					"type": "code",
					"tasks": [{
						"id": "cc_t01",
						"type": "code",
						"mode": "move",
						"level": 1,
						"prompt": "Bringe Fill zum Ziel.",
						"start": {"x": 0, "y": 0},
						"goal": {"x": 4, "y": 4}
					}]
				}
			}
		]
	}


func _entry_has_tasks(catalog: Array[Dictionary], subject_id: String, section_id: String, expected: int) -> bool:
	for entry in catalog:
		if str(entry.get("subject_id", "")) != subject_id or str(entry.get("section_id", "")) != section_id:
			continue
		var launch: Dictionary = _launcher.call("build_launch", entry)
		var tasks: Array = _launcher.call("load_tasks", launch)
		return tasks.size() == expected
	return false


func _finish() -> void:
	if _errors.is_empty():
		print("check_my_lessons: OK (Katalog, neueste Eltern-Lektion, Creator-Pakete und Shine geprüft)")
		quit(0)
		return
	for message in _errors:
		printerr("check_my_lessons: " + message)
	quit(1)
