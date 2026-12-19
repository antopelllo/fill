extends SceneTree

# Prüft die Android-Neigungssteuerung von Lemon Jump ohne echtes Gerät.
# Godot erlaubt in Tests das Einspeisen eines künstlichen Gravitationsvektors.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-lemon godot --headless --path . \
#     --script res://tools/check_lemon_jump.gd

const SCENE_PATH := "res://src/minigames/lemon_jump/LemonJump.tscn"
const PLAYING_STATE := 2


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	if not bool(ProjectSettings.get_setting("input_devices/sensors/enable_gravity", false)):
		errors.append("Android-Gravitationssensor ist in project.godot nicht aktiviert.")
	if not bool(ProjectSettings.get_setting("input_devices/sensors/enable_accelerometer", false)):
		errors.append("Android-Beschleunigungssensor (Fallback) ist in project.godot nicht aktiviert.")
	for asset_path in [
		"res://assets/ui/minigames/sprites/platform_static.png",
		"res://assets/ui/minigames/sprites/platform_moving.png",
		"res://assets/ui/minigames/sprites/platform_breakable.png",
		"res://assets/ui/minigames/sprites/platform_spring.png",
		"res://assets/ui/minigames/sprites/star_pickup.png",
		"res://assets/ui/minigames/sprites/pickup_lemon.png",
		"res://assets/ui/minigames/sprites/butterfly.png",
	]:
		if not ResourceLoader.exists(asset_path):
			errors.append("Lemon-Jump-Asset fehlt: " + asset_path)

	var packed := load(SCENE_PATH) as PackedScene
	if packed == null:
		_fail(["LemonJump.tscn lädt nicht."] + errors)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	game.set("_tilt_supported", true)
	game.set("_state", PLAYING_STATE)

	# Neutral, Deadzone, rechts und links.
	Input.set_gravity(Vector3(0.0, 9.81, 0.0))
	game.call("_start_tilt_calibration")
	game.call("_update_tilt", 0.4)
	_drive(game, 30)
	if absf(float(game.get("_tilt_axis"))) > 0.001:
		errors.append("Gerade gehaltene Neigung ergibt nicht 0.")
	Input.set_gravity(Vector3(0.25, 9.80, 0.0))
	_drive(game, 60)
	if absf(float(game.get("_tilt_axis"))) > 0.001:
		errors.append("Tilt-Deadzone greift nicht.")
	Input.set_gravity(Vector3(5.0, 8.4, 0.0))
	_drive(game, 60)
	if float(game.get("_tilt_axis")) < 0.5:
		errors.append("Rechtsneigung erzeugt keine ausreichende positive Achse.")
	Input.set_gravity(Vector3(-5.0, 8.4, 0.0))
	_drive(game, 60)
	if float(game.get("_tilt_axis")) > -0.5:
		errors.append("Linksneigung erzeugt keine ausreichende negative Achse.")

	# Kalibrierung: gleicher Wert wie der Nullpunkt bleibt neutral.
	Input.set_gravity(Vector3(2.0, 9.0, 0.0))
	game.call("_start_tilt_calibration")
	game.call("_update_tilt", 0.4)
	_drive(game, 60)
	if absf(float(game.get("_tilt_axis"))) > 0.001:
		errors.append("Kalibrierter Nullpunkt wird nicht berücksichtigt.")

	var left := game.get_node_or_null("HUD/HUDRoot/LeftButton") as Button
	var right := game.get_node_or_null("HUD/HUDRoot/RightButton") as Button
	if left == null or right == null:
		errors.append("Touch-Buttons fehlen.")
	elif left.visible or right.visible:
		errors.append("Touch-Buttons bleiben bei aktiver Neigungssteuerung sichtbar.")

	# Ohne Sensordaten muss nach dem Timeout die Touch-Steuerung zurückkommen.
	Input.set_gravity(Vector3.ZERO)
	Input.set_accelerometer(Vector3.ZERO)
	_drive(game, 80)
	if left != null and right != null and (not left.visible or not right.visible):
		errors.append("Touch-Steuerung erscheint ohne Sensor nicht wieder.")

	# Fallback auf den Beschleunigungssensor, wenn der Gravitationssensor
	# (z. B. auf Geräten ohne TYPE_GRAVITY) Vector3.ZERO liefert.
	Input.set_gravity(Vector3.ZERO)
	Input.set_accelerometer(Vector3(0.0, 9.8, 0.0))
	game.set("_tilt_missing_time", 0.0)
	game.call("_start_tilt_calibration")
	_drive(game, 30)
	Input.set_accelerometer(Vector3(5.0, 8.4, 0.0))
	_drive(game, 120)
	if float(game.get("_tilt_axis")) < 0.5:
		errors.append("Beschleunigungssensor-Fallback bewegt Fill nicht nach rechts.")
	Input.set_accelerometer(Vector3(-5.0, 8.4, 0.0))
	_drive(game, 120)
	if float(game.get("_tilt_axis")) > -0.5:
		errors.append("Beschleunigungssensor-Fallback bewegt Fill nicht nach links.")
	Input.set_accelerometer(Vector3.ZERO)

	# Bonuszitrone (+4).
	game.set("_state", PLAYING_STATE)
	var player_node := game.get_node("Player") as Node2D
	var bonus_before := int(game.get("_bonus_points"))
	var lemon := PickupLemon.new()
	lemon.position = player_node.position
	game.add_child(lemon)
	(game.get("_lemons") as Array).append(lemon)
	game.call("_update_lemons")
	if int(game.get("_bonus_points")) != bonus_before + 4:
		errors.append("Bonuszitrone gibt nicht +4 Punkte.")
	game.queue_free()
	await process_frame

	if errors.is_empty():
		print("check_lemon_jump: OK (Neigung, Deadzone, Kalibrierung, Fallback)")
		quit(0)
		return
	_fail(errors)


func _drive(game: Node, frames: int) -> void:
	for _index in frames:
		game.call("_update_tilt", 1.0 / 60.0)


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_lemon_jump: " + message)
	quit(1)
