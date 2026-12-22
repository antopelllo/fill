extends Node

var _errors: Array[String] = []


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_minigame_animations: " + message)


func _ready() -> void:
	await get_tree().process_frame
	await _check_hub()
	await _check_flight()
	await _check_lemon()
	await _check_catcher()
	if _errors.is_empty():
		print("OK: minigame animations")
		get_tree().quit(0)
	else:
		for error in _errors:
			printerr("test_minigame_animations: " + error)
		get_tree().quit(1)


func _check_home_back(button: Button, label: String) -> void:
	if button == null:
		_check(false, label + ": Zurück-Button fehlt")
		return
	_check(str(button.text).is_empty(), label + ": Zurück-Button zeigt noch einen Pfeil oder Text")
	var icon := button.get_node_or_null("HomeIcon") as TextureRect
	_check(icon != null and icon.texture != null and icon.texture.resource_path == "res://assets/ui/icon_home.png", label + ": Haus-Icon am Zurück-Button fehlt")
	_check(icon != null and icon.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, label + ": Haus-Icon wird nicht linear mit Mipmaps gefiltert")
	_check(not str(button.tooltip_text).strip_edges().is_empty(), label + ": Tooltip am Zurück-Button fehlt")


func _check_hub() -> void:
	var hub := await _spawn("res://src/core_ui/MinigameHub.tscn")
	if hub == null:
		return
	_check_home_back(hub.get("back_button") as Button, "Mini-Spiele-Hub")
	hub.queue_free()
	await get_tree().process_frame


func _check_flight() -> void:
	var game := await _spawn("res://src/minigames/fill_flight/FillFlight.tscn")
	if game == null:
		return
	_check_home_back(game.get("back_button") as Button, "Fill Flight")
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	var player := game.get("player") as Node
	_check(player != null, "Fill Flight Player fehlt")
	if player != null:
		player.call("flap")
		await get_tree().process_frame
		_check(player.get_node_or_null("JetpackFx") != null, "JetpackFx fehlt")
		_check(player.get_node_or_null("JetpackFx/Flame") != null, "Jetpack-Flamme fehlt")
		_check(player.get_node_or_null("JetpackFx/Smoke") != null, "Jetpack-Rauch fehlt")
	var clouds := game.get_node_or_null("Clouds")
	_check(clouds != null and clouds.get_child_count() >= 2, "Gezeichnete Driftwolken fehlen")
	_check(game.get_node_or_null("FlightDecor") != null, "FlightDecor (Ballon) fehlt")
	game.queue_free()
	await get_tree().process_frame


func _check_lemon() -> void:
	var game := await _spawn("res://src/minigames/lemon_jump/LemonJump.tscn")
	if game == null:
		return
	_check_home_back(game.get("back_button") as Button, "Lemon Jump")
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	game.set("_state", 2)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var sprite := game.get_node_or_null("Player/Sprite") as Sprite2D
	_check(sprite != null, "Lemon Jump Sprite fehlt")
	if sprite != null:
		_check(sprite.texture != null and str(sprite.texture.resource_path).ends_with("fill_jump_side.png"), "Sprungpose wird nicht verwendet")
		_check(sprite.get_node_or_null("DropShadow") != null, "Fill-Schatten fehlt")
	_check(game.get_node_or_null("Background/Butterflies") != null, "Schmetterlings-Deko fehlt")
	game.queue_free()
	await get_tree().process_frame


func _check_catcher() -> void:
	var game := await _spawn("res://src/minigames/fill_catcher/FillCatcher.tscn")
	if game == null:
		return
	_check_home_back(game.get("back_button") as Button, "Fill Catcher")
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	game.set("_state", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var area := game.get_node_or_null("GameArea")
	_check(area != null and area.get_node_or_null("PlayerShadow") != null, "Fill-Catcher-Schatten fehlt")
	for asset_name in ["heart_full", "heart_empty", "item_lemon", "item_star", "item_golden", "item_clock", "item_clock_rare", "item_obstacle", "item_coin"]:
		_check(ResourceLoader.exists("res://assets/ui/minigames/sprites/%s.png" % asset_name), "Fill-Catcher-Asset fehlt: " + asset_name)
	var hearts: Array = game.get("_hearts")
	_check(hearts.size() == 3, "Drei handgezeichnete Lebensherzen fehlen")
	_check(is_equal_approx(FillCatcher.TIME_BONUS, 2.0), "Normale Zeituhr muss +2 s Extrazeit geben")
	_check(is_equal_approx(FillCatcher.RARE_TIME_BONUS, 10.0), "Seltene Uhr muss +10 s Extrazeit geben")
	# Zeituhren: fallen regelmäßig bzw. selten, geben Extrazeit, Punkte und verlängern den Zeitbalken.
	var catcher := game as FillCatcher
	if area != null:
		game.set("_elapsed", 10.0)
		var rng := game.get("_rng") as RandomNumberGenerator
		if rng != null:
			rng.seed = 20261221
		var clock_spawned := false
		var rare_clock_spawned := false
		for _index in 600:
			game.call("_spawn_item")
			var items: Array = game.get("_items")
			if items.is_empty():
				continue
			var spawned_kind := (items[items.size() - 1] as FallingItem).kind
			if spawned_kind == FallingItem.Kind.CLOCK:
				clock_spawned = true
			elif spawned_kind == FallingItem.Kind.RARE_CLOCK:
				rare_clock_spawned = true
			if clock_spawned and rare_clock_spawned:
				break
		_check(clock_spawned, "Zeituhr wird nicht gespawnt")
		_check(rare_clock_spawned, "Seltene Uhr wird nicht gespawnt")
		game.call("_reset_game")
		var time_bar := game.get("_time_bar") as ProgressBar
		var clock_item := FallingItem.new()
		clock_item.setup(FallingItem.Kind.CLOCK, 26.0)
		clock_item.position = Vector2(100, 100)
		area.add_child(clock_item)
		var time_before := float(game.get("_time_left"))
		var score_before := int(game.get("_score"))
		game.call("_handle_catch", clock_item)
		_check(is_equal_approx(float(game.get("_time_left")), time_before + FillCatcher.TIME_BONUS), "Zeituhr gibt nicht genau +2 s Extrazeit")
		_check(int(game.get("_score")) > score_before, "Zeituhr gibt keine Punkte")
		_check(time_bar != null and time_bar.max_value >= float(game.get("_time_left")) - 0.01, "Zeitbalken wächst nicht mit der Extrazeit")
		area.remove_child(clock_item)
		clock_item.queue_free()
		game.call("_reset_game")
		_check(time_bar != null and is_equal_approx(time_bar.max_value, FillCatcher.GAME_DURATION), "Zeitbalken bleibt nach Neustart verlängert")
		var rare_item := FallingItem.new()
		rare_item.setup(FallingItem.Kind.RARE_CLOCK, 27.0)
		rare_item.position = Vector2(200, 100)
		area.add_child(rare_item)
		time_before = float(game.get("_time_left"))
		score_before = int(game.get("_score"))
		game.call("_handle_catch", rare_item)
		_check(is_equal_approx(float(game.get("_time_left")), time_before + FillCatcher.RARE_TIME_BONUS), "Seltene Uhr gibt nicht genau +10 s Extrazeit")
		_check(int(game.get("_score")) > score_before, "Seltene Uhr gibt keine Punkte")
		_check(time_bar != null and time_bar.max_value >= float(game.get("_time_left")) - 0.01, "Zeitbalken wächst bei der seltenen Uhr nicht mit")
		area.remove_child(rare_item)
		rare_item.queue_free()
		game.call("_reset_game")
		_check(time_bar != null and is_equal_approx(time_bar.max_value, FillCatcher.GAME_DURATION), "Zeitbalken bleibt nach Neustart mit seltener Uhr verlängert")
		await get_tree().process_frame
	# Gyro integration: force a positive tilt axis and expect Fill to move right.
	var p := game.get_node_or_null("GameArea/Player") as TextureRect
	if catcher != null and p != null:
		var before := p.position.x
		catcher.set("_tilt_supported", true)
		catcher.set("_tilt_active", true)
		catcher.set("_tilt_axis", 1.0)
		catcher.call("_update_player", 0.1)
		_check(p.position.x > before, "Gyro-Achse bewegt Fill nicht")
		_check(FillCatcher.tilt_axis_from_gravity(Vector3(0.5, 0.0, 9.8)) > 0.0, "Gyro-Mapping positiv fehlt")
		_check(FillCatcher.tilt_axis_from_gravity(Vector3(-0.5, 0.0, 9.8)) < 0.0, "Gyro-Mapping negativ fehlt")
		_check(is_zero_approx(FillCatcher.tilt_axis_from_gravity(Vector3(0.02, 9.8, 0.0))), "Gyro-Deadzone fehlt")
		# Calibration must compensate the current hold angle.
		Input.set_gravity(Vector3(2.0, 9.6, 0.0))
		catcher.call("_start_tilt_calibration")
		catcher.call("_update_tilt", 0.4)
		catcher.call("_update_tilt", 0.1)
		_check(absf(float(catcher.get("_tilt_axis"))) < 0.001, "Gyro-Kalibrierung gleicht Haltung nicht aus")
		# A clear tilt after calibration drives the axis in the matching direction.
		Input.set_gravity(Vector3(5.0, 8.4, 0.0))
		catcher.call("_update_tilt", 0.2)
		_check(float(catcher.get("_tilt_axis")) > 0.5, "Gyro-Achse nach rechts fehlt")
		Input.set_gravity(Vector3(-5.0, 8.4, 0.0))
		catcher.call("_update_tilt", 0.2)
		_check(float(catcher.get("_tilt_axis")) < -0.5, "Gyro-Achse nach links fehlt")
		# Missing sensor data falls back to touch controls.
		Input.set_gravity(Vector3.ZERO)
		catcher.call("_update_tilt", 2.0)
		_check(not bool(catcher.get("_tilt_active")), "Gyro-Fallback bei fehlenden Sensordaten fehlt")
		_check(absf(float(catcher.get("_tilt_axis"))) < 0.001, "Gyro-Achse bleibt ohne Sensor stehen")
		Input.set_gravity(Vector3.ZERO)
	game.queue_free()
	await get_tree().process_frame


func _spawn(path: String) -> Node:
	var packed := load(path) as PackedScene
	_check(packed != null, "Szene lädt nicht: " + path)
	if packed == null:
		return null
	var game := packed.instantiate()
	add_child(game)
	await get_tree().process_frame
	await get_tree().process_frame
	return game
