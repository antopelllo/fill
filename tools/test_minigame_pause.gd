extends Control

## Regressionstest: Pause in Mini-Games muss auch im TV-Cabinet (SubViewport)
## per Klick auf „Weiter“ und „Zum Menü“ bedienbar sein.

var _errors: Array[String] = []
var _phase := 0


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_minigame_pause: " + message)


func _find_button(node: Node, text: String) -> Button:
	if node is Button and str((node as Button).text) == text:
		return node as Button
	for child in node.get_children():
		var found := _find_button(child, text)
		if found != null:
			return found
	return null


func _click_control(cabinet: Node, control: Control) -> void:
	var screen_rect: Rect2 = cabinet.get("_screen_rect")
	var scale_value := screen_rect.size.x / 1280.0
	var target := screen_rect.position + control.get_global_rect().get_center() * scale_value
	var window_scale := Vector2(get_window().size) / get_viewport_rect().size
	var physical_target := target * window_scale
	var motion := InputEventMouseMotion.new()
	motion.position = physical_target
	get_viewport().push_input(motion)
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = physical_target
	get_viewport().push_input(down)
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = physical_target
	get_viewport().push_input(up)


func _ready() -> void:
	_phase = 1
	get_tree().paused = false
	SaveManager.set_minigames_enabled(true)
	SaveManager.set_root("coins", 5, true)
	CoinManager.add_coins(5)
	await get_tree().process_frame
	for path in [
		"res://src/minigames/fill_flight/FillFlight.tscn",
		"res://src/minigames/lemon_jump/LemonJump.tscn",
		"res://src/minigames/fill_catcher/FillCatcher.tscn",
	]:
		await _check_pause(path)
	await _check_menu_click()
	get_tree().paused = false
	if _errors.is_empty():
		print("OK: minigame pause (Weiter + Zum Menü im Cabinet)")
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _check_menu_click() -> void:
	SaveManager.set_reduced_motion(false)
	MinigameCabinet.pending_game_path = "res://src/minigames/fill_flight/FillFlight.tscn"
	var packed := load("res://src/core_ui/MinigameCabinet.tscn") as PackedScene
	if packed == null:
		return
	var cabinet := packed.instantiate() as MinigameCabinet
	add_child(cabinet)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var game := cabinet.get("_game") as Node
	if game == null:
		_check(false, "Menü-Klick: Spiel lädt nicht im Cabinet")
		cabinet.queue_free()
		return
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	game.set("_state", 2)
	game.call("_pause_game")
	await get_tree().process_frame
	var pause_layer := game.get("_pause_layer") as Control
	var menu_button := _find_button(pause_layer, "Zum Menü") if pause_layer != null else null
	if menu_button == null:
		_check(false, "Menü-Klick: Zum-Menü-Knopf fehlt")
		get_tree().paused = false
		cabinet.queue_free()
		return
	_click_control(cabinet, menu_button)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(not get_tree().paused, "Menü-Klick: Zum Menü hebt die Pause nicht auf (Klick kommt nicht an)")
	_check(SceneTransition.is_transitioning(), "Menü-Klick: Szenenwechsel zum Hauptmenü wurde nicht gestartet")
	get_tree().paused = false
	cabinet.queue_free()


func _check_pause(game_path: String) -> void:
	var lab := game_path.get_file().get_basename()
	MinigameCabinet.pending_game_path = game_path
	var packed := load("res://src/core_ui/MinigameCabinet.tscn") as PackedScene
	_check(packed != null, "Cabinet-Szene fehlt")
	if packed == null:
		return
	var cabinet := packed.instantiate() as MinigameCabinet
	add_child(cabinet)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var game := cabinet.get("_game") as Node
	_check(game != null, lab + ": Spiel lädt nicht im Cabinet")
	if game == null:
		cabinet.queue_free()
		return
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	game.set("_state", 2)  # PLAYING (ohne Countdown-Wartezeit)
	game.call("_pause_game")
	await get_tree().process_frame
	_check(get_tree().paused, lab + ": Pause pausiert den Szenenbaum nicht")
	_check(not game.can_process(), lab + ": Spiel läuft trotz Pause weiter (process_mode)")
	var pause_layer := game.get("_pause_layer") as Control
	_check(pause_layer != null and pause_layer.visible, lab + ": Pause-Overlay fehlt")
	if pause_layer == null or not pause_layer.visible:
		game.call("_resume_game")
		cabinet.queue_free()
		return

	var resume := _find_button(pause_layer, "Weiter")
	_check(resume != null, lab + ": Weiter-Knopf fehlt")
	if resume != null:
		_click_control(cabinet, resume)
		await get_tree().process_frame
		await get_tree().process_frame
		_check(not get_tree().paused, lab + ": Weiter hebt die Pause nicht auf (Klick kommt nicht an)")
		_check(not pause_layer.visible, lab + ": Pause-Overlay bleibt nach Weiter sichtbar")
		_check(game.can_process(), lab + ": Spiel läuft nach Weiter nicht weiter")

	# „Zum Menü“ liegt im selben Pause-Layer und erbt PROCESS_MODE_ALWAYS;
	# wenn „Weiter“ den Klick durch das pausierte Cabinet bekommt, gilt das
	# auch für den Menü-Knopf. Ein echter Klick würde hier den Test-Root
	# ersetzen, daher prüfen wir Sichtbarkeit, Modus und Erreichbarkeit.
	var menu_button := _find_button(pause_layer, "Zum Menü")
	_check(menu_button != null, lab + ": Zum-Menü-Knopf fehlt")
	if menu_button != null:
		_check(menu_button.visible and not menu_button.disabled, lab + ": Zum-Menü-Knopf nicht bedienbar")
		_check(pause_layer.process_mode == Node.PROCESS_MODE_ALWAYS, lab + ": Pause-Layer verarbeitet Eingaben nicht im Pausenzustand")
	get_tree().paused = false
	if is_instance_valid(cabinet):
		cabinet.queue_free()
	await get_tree().process_frame


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		if is_inside_tree():
			get_tree().paused = false
