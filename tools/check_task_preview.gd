extends SceneTree

## Prüft den Testmodus im Aufgaben-Generator: eine einzelne Aufgabe wird in
## der LessonShell geöffnet, eine richtige Antwort schließt den Test wieder.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/fill-preview godot --headless --path . \
##     --script res://tools/check_task_preview.gd

var _closed := false


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var scene := load("res://src/core_ui/TaskPreviewOverlay.tscn") as PackedScene
	if scene == null:
		printerr("check_task_preview: Szene lädt nicht.")
		quit(1)
		return
	var overlay := scene.instantiate() as Control
	root.add_child(overlay)
	await process_frame
	await process_frame
	overlay.closed.connect(func() -> void: _closed = true)
	overlay.call("setup", {"id": "fill_deutsch", "display_name": "Deutsch"}, {
		"id": "preview_t01",
		"type": "choice",
		"prompt": "Ist das ein Test?",
		"choices": ["Ja", "Nein"],
		"answer": "Ja"
	})
	await process_frame
	await process_frame
	var shell: Node = overlay.get("_shell")
	if shell == null:
		printerr("check_task_preview: LessonShell fehlt.")
		quit(1)
		return
	var counter: Label = shell.get("task_counter")
	if counter == null or counter.text != "Aufgabe 1 von 1":
		printerr("check_task_preview: Aufgaben-Zähler ist nicht 1 von 1.")
		quit(1)
		return
	shell.emit_signal("answer_submitted", "Ja")
	await create_timer(1.3).timeout
	if not _closed:
		printerr("check_task_preview: Test schließt nach richtiger Antwort nicht.")
		quit(1)
		return
	print("check_task_preview: OK (Testmodus öffnet und schließt wieder)")
	quit(0)
