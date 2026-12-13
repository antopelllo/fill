extends SceneTree

## Stellt sicher, dass keine Sortieraufgabe in der Aufgabenkarte scrollt.
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-sort-layout godot --headless --path . \
##     --script res://tools/check_sort_bins_layout.gd

func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_sort_bins_layout: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	var failures: Array[String] = []
	var checked := 0
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		for section in data.get("sections", []):
			for task in section.get("tasks", []):
				if str(task.get("type", "")) != "sort_bins":
					continue
				checked += 1
				shell.call("set_task", task, 0, 10)
				for frame in 6:
					await process_frame
				var scroll := shell.get("input_scroll") as ScrollContainer
				var host := shell.get("input_host") as VBoxContainer
				if scroll == null or host == null:
					failures.append("%s: Scroll/Host fehlt" % str(task.get("id", "?")))
					continue
				var content := host.get_combined_minimum_size().y
				if scroll.get_v_scroll_bar().visible or content > scroll.size.y + 1.0:
					failures.append("%s: content=%.1f, view=%.1f" % [
						str(task.get("id", "?")), content, scroll.size.y
					])
	if failures.is_empty():
		print("check_sort_bins_layout: OK (%d Aufgaben ohne Scrollen)" % checked)
		quit(0)
		return
	for failure in failures:
		printerr("check_sort_bins_layout: " + failure)
	quit(1)
