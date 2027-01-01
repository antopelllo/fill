extends SceneTree

## Prüft den Direktstart einer Creator-Code-Lektion im CodeRunner.
##
## Aufruf:
##   FILL_PACK_DIR=/tmp/fill-packs FILL_SAVE_DIR=/tmp/fill-save \
##     godot --headless --path . --script res://tools/check_lesson_launch_code.gd


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var packs: Node = root.get_node_or_null("/root/ContentPacks")
	var launcher: Node = root.get_node_or_null("/root/LessonLaunchManager")
	var save_manager: Node = root.get_node_or_null("/root/SaveManager")
	if packs == null or launcher == null or save_manager == null:
		printerr("check_lesson_launch_code: Autoloads fehlen.")
		quit(1)
		return
	save_manager.call("set_reduced_motion", true)
	save_manager.call("set_code_tutorials_enabled", false)
	var install: Dictionary = packs.call("install_from_text", JSON.stringify({
		"format": "fill.contentpack",
		"format_version": 1,
		"pack_id": "launch_code_pack",
		"title": "Code-Direktstart",
		"version": "1.0.0",
		"author": "Test",
		"language": "de",
		"min_app_version": "1.0.0",
		"sections": [{
			"subject": "fill_code",
			"grade": 1,
			"section": {
				"id": "launch_code_s01",
				"title": "Code-Direktstart",
				"type": "code",
				"tasks": [{
					"id": "launch_code_t01",
					"type": "code",
					"mode": "move",
					"level": 1,
					"prompt": "Bringe Fill zum Ziel.",
					"start": {"x": 0, "y": 0},
					"goal": {"x": 4, "y": 4}
				}]
			}
		}]
	}))
	if not bool(install.get("ok", false)):
		printerr("check_lesson_launch_code: Paket konnte nicht installiert werden.")
		quit(1)
		return
	var entry := {
		"source": "creator",
		"subject_id": "fill_code",
		"grade": 1,
		"section_id": "launch_code_s01",
		"title": "Code-Direktstart",
		"task_count": 1,
		"created_at": "",
		"path": "",
		"pack_id": "launch_code_pack",
		"language": "de"
	}
	if not bool(launcher.call("start_lesson", entry)):
		printerr("check_lesson_launch_code: start_lesson ist fehlgeschlagen.")
		packs.call("remove_pack", "launch_code_pack")
		quit(1)
		return
	for i in 12:
		await process_frame
	var scene := current_scene
	if scene == null or scene.scene_file_path != "res://src/subjects/fill_code/CodeRunner.tscn":
		printerr("check_lesson_launch_code: CodeRunner wurde nicht geöffnet.")
		packs.call("remove_pack", "launch_code_pack")
		quit(1)
		return
	var launch: Dictionary = scene.get("_launch")
	var tasks: Array = scene.get("_tasks")
	if str(launch.get("mode", "")) != "custom" or tasks.size() != 1:
		printerr("check_lesson_launch_code: Custom-Launch wurde nicht übernommen.")
		packs.call("remove_pack", "launch_code_pack")
		quit(1)
		return
	packs.call("remove_pack", "launch_code_pack")
	print("check_lesson_launch_code: OK (Code-Direktstart)")
	quit(0)
