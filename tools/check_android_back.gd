extends SceneTree

## Prüft, dass die Android-Zurück-Geste nicht automatisch die App beendet
## (`application/config/quit_on_go_back=false`) und in Home, Lektionen,
## FillCode, Führerschein und Mini-Spiele-Hub bis nach Hause führt.
##
## Aufruf:
##   FILL_SAVE_DIR=/tmp/opencode/fill-back godot --headless --path . \
##     --script res://tools/check_android_back.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("check_android_back: " + message)


func _run() -> void:
	_check(not bool(ProjectSettings.get_setting("application/config/quit_on_go_back", true)), "quit_on_go_back muss false sein, damit die Zurück-Geste bei den Nodes ankommt")
	var save := root.get_node_or_null("/root/SaveManager")
	if save == null:
		_check(false, "SaveManager fehlt")
		_finish()
		return
	save.call("reset_data")
	save.call("complete_profile_setup", "Lena", "girl", 2)
	save.call("set_minigames_enabled", true)
	save.call("set_tts_autoplay", false)
	save.call("set_reduced_motion", true)
	await process_frame

	# Home: Overlay schließen, ohne die App zu beenden.
	_check_scene("res://main.tscn")
	await process_frame
	await process_frame
	var home := current_scene
	if home != null and home.has_method("_show_coming_soon"):
		home.call("_show_coming_soon", "Test")
		await process_frame
		_check(home.get("_overlay") != null, "Home: Overlay wurde nicht geöffnet")
		home.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(home.get("_overlay") == null, "Home: Zurück schließt das Overlay nicht")
		_check(current_scene == home, "Home: Overlay-Zurück wechselt die Szene")

	# Mini-Spiele-Auswahl: Zurück führt zu Home.
	_check_scene("res://src/core_ui/MinigameHubScreen.tscn")
	await process_frame
	await process_frame
	current_scene.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_scene("res://main.tscn", "Mini-Spiele-Hub-Zurück")

	# Führerschein: Zurück führt zu Home.
	_check_scene("res://src/core_ui/FuehrerscheinView.tscn")
	await process_frame
	await process_frame
	current_scene.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await _wait_scene("res://main.tscn", "Führerschein-Zurück")

	# Lektion: erste Zurück-Geste öffnet die Abfrage, zweite schließt sie;
	# nach „Beenden“ geht es zu Home.
	_check_scene("res://src/subjects/fill_math/MathRunner.tscn")
	await process_frame
	await process_frame
	var lesson := current_scene
	_check(lesson != null and bool(lesson.get("_session_active")), "Lektion: Session läuft nicht")
	if lesson != null:
		var shell = lesson.get("shell")
		lesson.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(shell != null and shell.get("_exit_overlay") != null, "Lektion: Zurück öffnet keine Beenden-Abfrage")
		lesson.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(shell != null and shell.get("_exit_overlay") == null, "Lektion: zweites Zurück schließt die Abfrage nicht")
		lesson.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(shell != null and shell.get("_exit_overlay") != null, "Lektion: Zurück öffnet die Abfrage nicht erneut")
		if shell != null:
			shell.call("_on_exit_confirmed")
		await _wait_scene("res://main.tscn", "Lektion-Beenden")

	# FillCode: gleiches Verhalten wie der Zurück-Button.
	_check_scene("res://src/subjects/fill_code/CodeRunner.tscn")
	await process_frame
	await process_frame
	var code := current_scene
	_check(code != null and bool(code.get("_session_active")), "FillCode: Session läuft nicht")
	if code != null:
		code.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(code.get("_exit_overlay") != null, "FillCode: Zurück öffnet keine Beenden-Abfrage")
		code.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(code.get("_exit_overlay") == null, "FillCode: zweites Zurück schließt die Abfrage nicht")
		code.propagate_notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		await process_frame
		_check(code.get("_exit_overlay") != null, "FillCode: Zurück öffnet die Abfrage nicht erneut")
		code.call("_on_exit_confirmed")
		await _wait_scene("res://main.tscn", "FillCode-Beenden")

	_finish()


func _check_scene(path: String) -> void:
	if current_scene != null:
		unload_current_scene()
	var err := change_scene_to_file(path)
	_check(err == OK, "Szene lädt nicht: " + path)


func _wait_scene(path: String, label: String) -> void:
	for _frame in 8:
		await process_frame
		if current_scene != null and current_scene.scene_file_path == path:
			return
	_check(false, "%s führt nicht zu %s" % [label, path])


func _finish() -> void:
	if _errors.is_empty():
		print("check_android_back: OK")
		quit(0)
	else:
		quit(1)
