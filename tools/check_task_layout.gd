extends SceneTree

## Prüft für jeden statischen Aufgabentyp die aufwändigste Aufgabe darauf,
## dass sie ohne Scrollen in die Aufgabenkarte passt (1280×720).
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-layout godot --headless --path . \
##     --script res://tools/check_task_layout.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var best: Dictionary = {}
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		for section in data.get("sections", []):
			for task in section.get("tasks", []):
				var type := str(task.get("type", ""))
				if type.is_empty():
					continue
				var score := str(task.get("passage", "")).length() + str(task.get("prompt", "")).length()
				score += len(task.get("choices", [])) * 20
				score += len(task.get("tiles", [])) * 20
				score += len(task.get("items", [])) * 20
				score += len(task.get("steps", [])) * 40
				score += len(task.get("criteria", [])) * 20
				score += len(task.get("pairs", [])) * 20
				score += len(task.get("cards", [])) * 20
				if type not in best or score > int(best[type].get("_score", 0)):
					var copy: Dictionary = task.duplicate(true)
					copy["_score"] = score
					best[type] = copy
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_task_layout: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	var failures: Array[String] = []
	for type in best:
		var task: Dictionary = best[type]
		shell.call("set_task", task, 0, 10)
		for frame in 8:
			await process_frame
		var scroll := shell.get("input_scroll") as ScrollContainer
		var host := shell.get("input_host") as VBoxContainer
		if scroll == null or host == null:
			continue
		var content := host.get_combined_minimum_size().y
		if scroll.get_v_scroll_bar().visible or content > scroll.size.y + 1.0:
			failures.append("%s %s: content=%.1f, view=%.1f" % [
				type, str(task.get("id", "?")), content, scroll.size.y
			])
	if failures.is_empty():
		print("check_task_layout: OK (%d Typen ohne Scrollen)" % best.size())
		quit(0)
		return
	for failure in failures:
		printerr("check_task_layout: " + failure)
	quit(1)
