extends SceneTree

## Prüft, dass das Ziffernfeld auch auf kleinen Bildschirmen ohne Scrollen
## in die Aufgabenkarte passt und der „✓ Prüfen“-Button rechts daneben sitzt
## (nicht unter der untersten Ziffernreihe).
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-numpad-layout godot --headless --path . \
##     --script res://tools/check_numpad_layout.gd

const SIZES := [
	Vector2i(1280, 720),
	Vector2i(1024, 600),
	Vector2i(960, 540),
	Vector2i(800, 480),
]


func _init() -> void:
	_run.call_deferred()


func _find_button(node: Node, text: String) -> Button:
	if node is Button and str((node as Button).text) == text:
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _find_task() -> Dictionary:
	var best: Dictionary = {}
	var best_length := -1
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		if data == null:
			continue
		for section in data.get("sections", []):
			for task in section.get("tasks", []):
				if str(task.get("type", "")) != "numpad":
					continue
				var length := str(task.get("prompt", "")).length()
				if length > best_length:
					best = task
					best_length = length
	if best.is_empty():
		return {
			"type": "numpad",
			"prompt": "Wie viele Einer hat 921?",
			"answer": "1"
		}
	return best


func _run() -> void:
	var task := _find_task()
	var viewport := SubViewport.new()
	viewport.size = SIZES[0]
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		printerr("check_numpad_layout: LessonShell.tscn lädt nicht.")
		quit(1)
		return
	var shell := scene.instantiate()
	viewport.add_child(shell)
	await process_frame
	await process_frame
	var failures: Array[String] = []
	for size in SIZES:
		viewport.size = size
		shell.call("set_task", task, 0, 10)
		for frame in 14:
			await process_frame
		var scroll := shell.get("input_scroll") as ScrollContainer
		var host := shell.get("input_host") as VBoxContainer
		if scroll == null or host == null:
			failures.append("%dx%d: Scroll/Host fehlt" % [size.x, size.y])
			continue
		var content := host.get_combined_minimum_size().y
		if scroll.get_v_scroll_bar().visible or content > scroll.size.y + 1.0:
			failures.append("%dx%d: content=%.1f, view=%.1f" % [
				size.x, size.y, content, scroll.size.y
			])
		var pad := shell.get("_numpad") as Control
		if pad == null:
			failures.append("%dx%d: Ziffernfeld fehlt" % [size.x, size.y])
			continue
		var holder := pad.get_parent() as Control
		var check := _find_button(holder, "✓ Prüfen") if holder != null else null
		if check == null:
			failures.append("%dx%d: Prüfen-Knopf fehlt" % [size.x, size.y])
			continue
		var gap := check.global_position.x - (pad.global_position.x + pad.size.x)
		if gap < 10.0:
			failures.append("%dx%d: Prüfen liegt nicht rechts neben dem Ziffernfeld (Abstand %.1f)" % [
				size.x, size.y, gap
			])
		if check.global_position.x + check.size.x > host.global_position.x + host.size.x + 1.0:
			failures.append("%dx%d: Prüfen ragt rechts aus dem Aufgabenbereich" % [size.x, size.y])
		if check.global_position.y < pad.global_position.y - 1.0 or check.global_position.y + check.size.y > pad.global_position.y + pad.size.y + 1.0:
			failures.append("%dx%d: Prüfen überdeckt das Ziffernfeld" % [size.x, size.y])
		if pad.global_position.x < host.global_position.x - 1.0 or pad.global_position.x + pad.size.x > host.global_position.x + host.size.x + 1.0:
			failures.append("%dx%d: Ziffernfeld wird seitlich abgeschnitten" % [size.x, size.y])
		if pad.global_position.y + pad.size.y > host.global_position.y + host.size.y + 1.0:
			failures.append("%dx%d: Ziffernfeld wird unten abgeschnitten" % [size.x, size.y])
		for child in pad.find_children("*", "Button", true, false):
			var key := child as Control
			if key != null and key.custom_minimum_size.y < 56.0:
				failures.append("%dx%d: Ziffern-Tippziel unter 56 px" % [size.x, size.y])
				break
		if check.size.y < 56.0 or check.size.x < 120.0:
			failures.append("%dx%d: Prüfen-Tippziel zu klein (%.0fx%.0f)" % [
				size.x, size.y, check.size.x, check.size.y
			])
	if failures.is_empty():
		print("check_numpad_layout: OK (4 Größen, Prüfen rechts neben dem Ziffernfeld)")
		quit(0)
		return
	for failure in failures:
		printerr("check_numpad_layout: " + failure)
	quit(1)
