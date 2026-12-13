extends SceneTree

## Prüft, dass Diktat-/Tastaturaufgaben auch auf kleinen Bildschirmen
## ohne Scrollen und ohne abgeschnittene Tastatur in die Aufgabenkarte passen.
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-keyboard-layout godot --headless --path . \
##     --script res://tools/check_keyboard_layout.gd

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


func _find_keyboard(node: Node) -> Control:
	var script := node.get_script() as Script
	if script != null and script.resource_path.ends_with("FullKeyboardUI.gd"):
		return node as Control
	for child in node.get_children():
		var found := _find_keyboard(child)
		if found != null:
			return found
	return null


func _find_task() -> Dictionary:
	for file_name in DirAccess.get_files_at("res://data/lessons"):
		if not file_name.ends_with(".json"):
			continue
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/" + file_name))
		for section in data.get("sections", []):
			for task in section.get("tasks", []):
				if str(task.get("type", "")) != "keyboard" and str(task.get("type", "")) != "dictation":
					continue
				if str(task.get("prompt", "")).length() >= 45:
					return task
	return {}


func _run() -> void:
	var task := _find_task()
	if task.is_empty():
		printerr("check_keyboard_layout: keine lange Tastaturaufgabe gefunden")
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = SIZES[0]
	viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	root.add_child(viewport)
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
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
		var keyboard := _find_keyboard(host)
		var check := _find_button(host, "✓ Prüfen")
		if keyboard == null or check == null:
			failures.append("%dx%d: Tastatur oder Prüfen fehlt" % [size.x, size.y])
			continue
		if check.global_position.x < keyboard.global_position.x + keyboard.size.x - 1.0:
			failures.append("%dx%d: Prüfen liegt nicht rechts neben der Tastatur" % [size.x, size.y])
		if check.global_position.x + check.size.x > host.global_position.x + host.size.x + 1.0:
			failures.append("%dx%d: Prüfen ragt rechts aus dem Aufgabenbereich" % [size.x, size.y])
		if check.global_position.y < keyboard.global_position.y - 1.0 or check.global_position.y + check.size.y > keyboard.global_position.y + keyboard.size.y + 1.0:
			failures.append("%dx%d: Prüfen überdeckt die Tastatur" % [size.x, size.y])
		if keyboard.global_position.y + keyboard.size.y > host.global_position.y + host.size.y + 1.0:
			failures.append("%dx%d: Tastatur wird unten abgeschnitten" % [size.x, size.y])
		if keyboard.global_position.x < host.global_position.x - 1.0 or keyboard.global_position.x + keyboard.size.x > host.global_position.x + host.size.x + 1.0:
			failures.append("%dx%d: Tastatur wird seitlich abgeschnitten" % [size.x, size.y])
	if failures.is_empty():
		print("check_keyboard_layout: OK (4 Größen ohne Scrollen/Abschneiden)")
		quit(0)
		return
	for failure in failures:
		printerr("check_keyboard_layout: " + failure)
	quit(1)
