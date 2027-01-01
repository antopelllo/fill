extends SceneTree

## Prüft, dass eine gespeicherte Eltern-Lektion direkt im Runner startet,
## ohne den normalen Lehrpfad zu verschieben.
##
## Aufruf:
##   FILL_LESSONS_DIR=/tmp/fill-lessons FILL_SAVE_DIR=/tmp/fill-save \
##     godot --headless --path . --script res://tools/check_lesson_launch.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var library: Node = root.get_node_or_null("/root/TaskLibrary")
	var launcher: Node = root.get_node_or_null("/root/LessonLaunchManager")
	var save_manager: Node = root.get_node_or_null("/root/SaveManager")
	if library == null or launcher == null or save_manager == null:
		printerr("check_lesson_launch: Autoloads fehlen.")
		quit(1)
		return
	save_manager.call("set_reduced_motion", true)
	library.call("set_enabled", true)
	var result: Dictionary = library.call("save_collection", "fill_deutsch", 2, {
		"id": "launch_de_s01",
		"title": "Direktstart-Test",
		"type": "mixed",
		"tasks": [{
			"id": "launch_de_t01",
			"type": "choice",
			"prompt": "Startet die Lektion?",
			"choices": ["Ja", "Nein"],
			"answer": "Ja"
		}]
	})
	if not bool(result.get("ok", false)):
		printerr("check_lesson_launch: Sammlung konnte nicht gespeichert werden.")
		quit(1)
		return
	var path := str(result.get("path", ""))
	var payload: Dictionary = library.call("get_collection", path)
	var sections: Array = payload.get("sections", [])
	var section: Dictionary = sections[0] if not sections.is_empty() else {}
	var entry := {
		"source": "parent",
		"subject_id": "fill_deutsch",
		"grade": 2,
		"section_id": str(section.get("id", "")),
		"title": str(section.get("title", "")),
		"task_count": 1,
		"created_at": str(payload.get("created_at", "")),
		"updated_at": str(payload.get("updated_at", "")),
		"path": path,
		"language": "de"
	}
	if not bool(launcher.call("start_lesson", entry)):
		printerr("check_lesson_launch: start_lesson ist fehlgeschlagen.")
		library.call("delete_collection", path)
		quit(1)
		return
	for i in 12:
		await process_frame
	var scene := current_scene
	if scene == null or scene.scene_file_path != "res://src/subjects/fill_deutsch/DeutschRunner.tscn":
		printerr("check_lesson_launch: DeutschRunner wurde nicht geöffnet (%s)." % (scene.scene_file_path if scene != null else "null"))
		library.call("delete_collection", path)
		quit(1)
		return
	var launch: Dictionary = scene.get("_launch")
	var tasks: Array = scene.get("_tasks")
	if str(launch.get("mode", "")) != "custom":
		printerr("check_lesson_launch: Custom-Launch wurde nicht übernommen.")
		library.call("delete_collection", path)
		quit(1)
		return
	if tasks.size() != 1 or str(tasks[0].get("id", "")) != "launch_de_t01":
		printerr("check_lesson_launch: Falsche Aufgaben im Custom-Launch.")
		library.call("delete_collection", path)
		quit(1)
		return
	library.call("delete_collection", path)
	print("check_lesson_launch: OK (Direktstart über section_id)")
	quit(0)
