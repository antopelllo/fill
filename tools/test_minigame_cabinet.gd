extends Control

var _errors: Array[String] = []


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_minigame_cabinet: " + message)


func _ready() -> void:
	CoinManager.add_coins(1)
	MinigameCabinet.pending_game_path = "res://src/minigames/fill_flight/FillFlight.tscn"
	var packed := load("res://src/core_ui/MinigameCabinet.tscn") as PackedScene
	_check(packed != null, "Cabinet-Szene fehlt")
	if packed == null:
		_finish()
		return
	var cabinet := packed.instantiate() as MinigameCabinet
	add_child(cabinet)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var screen := cabinet.get("_screen") as SubViewport
	var container := cabinet.get("_container") as SubViewportContainer
	var game := cabinet.get("_game") as Node
	_check(screen != null, "SubViewport fehlt")
	_check(container != null and container.visible, "Screen-Container fehlt")
	_check(game != null, "Mini-Game wurde nicht geladen")
	_check(screen.size == Vector2i(1280, 720), "SubViewport muss 1280x720 sein")
	_check(container.size.x > 100.0 and container.size.y > 50.0, "Screen wurde nicht skaliert")
	if DisplayServer.get_name() != "headless":
		_check(bool(cabinet.get("_tv_mode")), "TV-Modus muss auf Desktop aktiv sein")
	var game_overlay := game.get("overlay") as Control if game != null else null
	if game_overlay != null:
		game_overlay.visible = false
	await get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/opencode/minigame_cabinet.png")
	print("cabinet screen rect: ", cabinet.get("_screen_rect"))

	# Input forwarding: click the in-game primary button and expect the game
	# to leave the menu state.
	game_overlay.visible = true
	await get_tree().process_frame
	var primary := game.get_node_or_null("Overlay/Center/Card/VBox/Buttons/PrimaryButton") as Button
	_check(primary != null, "Start-Button im Spiel fehlt")
	if primary != null and not primary.disabled:
		var screen_rect: Rect2 = cabinet.get("_screen_rect")
		var scale_value := screen_rect.size.x / 1280.0
		var target := screen_rect.position + primary.get_global_rect().get_center() * scale_value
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
		await get_tree().process_frame
		await get_tree().process_frame
		var state := int(game.get("_state"))
		_check(state != 0, "Input wurde nicht an das Mini-Game weitergegeben")
		print("game state after forwarded click: ", state)
	cabinet.queue_free()
	await get_tree().process_frame
	for path in [
		"res://src/minigames/lemon_jump/LemonJump.tscn",
		"res://src/minigames/fill_catcher/FillCatcher.tscn",
	]:
		MinigameCabinet.pending_game_path = path
		var other := packed.instantiate() as MinigameCabinet
		add_child(other)
		await get_tree().process_frame
		await get_tree().process_frame
		_check(other.get("_game") != null, "Spiel im Cabinet lädt nicht: " + path)
		other.queue_free()
		await get_tree().process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("OK: minigame cabinet")
		get_tree().quit(0)
	else:
		for error in _errors:
			printerr("test_minigame_cabinet: " + error)
		get_tree().quit(1)
