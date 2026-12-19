extends Node

var _errors: Array[String] = []


func _check(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)
		printerr("test_minigame_animations: " + message)


func _ready() -> void:
	await get_tree().process_frame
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


func _check_flight() -> void:
	var game := await _spawn("res://src/minigames/fill_flight/FillFlight.tscn")
	if game == null:
		return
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
	var overlay := game.get("overlay") as Control
	if overlay != null:
		overlay.visible = false
	game.set("_state", 2)
	await get_tree().process_frame
	await get_tree().process_frame
	var area := game.get_node_or_null("GameArea")
	_check(area != null and area.get_node_or_null("PlayerShadow") != null, "Fill-Catcher-Schatten fehlt")
	for asset_name in ["heart_full", "heart_empty", "item_golden", "item_obstacle", "item_coin"]:
		_check(ResourceLoader.exists("res://assets/ui/minigames/sprites/%s.png" % asset_name), "Fill-Catcher-Asset fehlt: " + asset_name)
	var hearts: Array = game.get("_hearts")
	_check(hearts.size() == 3, "Drei handgezeichnete Lebensherzen fehlen")
	# Gyro integration: force a positive tilt axis and expect Fill to move right.
	var catcher := game as FillCatcher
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
