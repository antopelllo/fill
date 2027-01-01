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
		"res://assets/ui/minigames/sprites/platform_breakable_broken.png",
		"res://assets/ui/minigames/sprites/platform_spring.png",
		"res://assets/ui/minigames/sprites/platform_extra_pink.png",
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
	_check_platform_chain(game, errors)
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

	# Trampolin: gerade rosa Plattform -> platform_spring -> gerade ->
	# platform_spring um 180° gedreht -> wieder gerade.
	var platform_script := load("res://src/minigames/lemon_jump/JumpPlatform.gd") as GDScript
	var spring = platform_script.new()
	var constants := _game_constants(game)
	spring.setup("spring", float(constants["PLATFORM_WIDTH"]), float(constants["PLATFORM_HEIGHT"]), RandomNumberGenerator.new())
	spring.position = Vector2(-4000.0, -4000.0)
	game.add_child(spring)
	await process_frame
	var poses: Array[int] = [int(spring.get("_spring_pose"))]
	spring.on_player_landed()
	poses.append(int(spring.get("_spring_pose")))
	var deadline := Time.get_ticks_msec() + 2000
	while Time.get_ticks_msec() < deadline:
		await process_frame
		var pose := int(spring.get("_spring_pose"))
		if poses[poses.size() - 1] != pose:
			poses.append(pose)
		if poses.size() >= 5 and poses[poses.size() - 1] == 0:
			break
	if poses != [0, 1, 0, 2, 0]:
		errors.append("Trampolin-Animation folgt nicht dem Ablauf 0-1-0-2-0: " + str(poses))
	spring.queue_free()

	# Zerbrechliche Plattform: zeigt die Bruchfassung kurz sichtbar, löst sie
	# per Shader auf und entfernt sie erst danach.
	var breakable_script := load("res://src/minigames/lemon_jump/JumpPlatform.gd") as GDScript
	var breakable_constants := breakable_script.get_script_constant_map()
	var broken_texture = breakable_constants.get("BREAKABLE_BROKEN_TEXTURE") as Texture2D
	if broken_texture == null or not broken_texture.resource_path.ends_with("platform_breakable_broken.png"):
		errors.append("Bruch-Textur der zerbrechlichen Plattform fehlt.")
	var break_shader = breakable_constants.get("BREAK_SHADER") as Shader
	if break_shader == null or not break_shader.resource_path.ends_with("break_dissolve.gdshader"):
		errors.append("Bruch-Shader der zerbrechlichen Plattform fehlt.")
	var breakable = breakable_script.new()
	breakable.setup("breakable", float(constants["PLATFORM_WIDTH"]), float(constants["PLATFORM_HEIGHT"]), RandomNumberGenerator.new())
	breakable.position = Vector2(-4200.0, -4400.0)
	game.add_child(breakable)
	await process_frame
	breakable.on_player_landed()
	if not bool(breakable.get("_broken")):
		errors.append("Zerbrechliche Plattform wird beim Landen nicht als zerbrochen markiert.")
	await process_frame
	await process_frame
	if not is_instance_valid(breakable) or breakable.is_queued_for_deletion():
		errors.append("Zerbrechliche Plattform verschwindet sofort statt zu zerbrechen.")
	else:
		var break_shape := breakable.get("_shape") as CollisionShape2D
		if break_shape == null or not break_shape.disabled:
			errors.append("Zerbrechliche Plattform bleibt nach dem Zerbrechen begehbar.")
		if float(breakable.modulate.a) < 0.99:
			errors.append("Zerbrechliche Plattform verblasst sofort statt sichtbar zu zerbrechen.")
		var break_material := breakable.material as ShaderMaterial
		if break_material == null or break_material.shader != break_shader:
			errors.append("Bruch-Shader-Material fehlt auf der zerbrechlichen Plattform.")
		var saw_shader_progress := false
		var freed := false
		var break_deadline := Time.get_ticks_msec() + 1500
		while Time.get_ticks_msec() < break_deadline:
			await process_frame
			if not is_instance_valid(breakable):
				freed = true
				break
			if break_material != null:
				var progress_value = break_material.get_shader_parameter("progress")
				if progress_value != null and float(progress_value) > 0.2:
					saw_shader_progress = true
		if not saw_shader_progress:
			errors.append("Bruch-Shader der zerbrechlichen Plattform läuft nicht ab.")
		if not freed:
			errors.append("Zerbrechliche Plattform wird nach dem Auflösen nicht entfernt.")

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
		print("check_lemon_jump: OK (Neigung, Deadzone, Kalibrierung, Fallback, Plattformen, Trampolin, Zerbrechen)")
		quit(0)
		return
	_fail(errors)


func _game_constants(game: Node) -> Dictionary:
	return (game.get_script() as GDScript).get_script_constant_map()


func _check_platform_chain(game: Node, errors: Array[String]) -> void:
	var rng := game.get("_rng") as RandomNumberGenerator
	rng.seed = 20261219
	for _index in 200:
		game.call("_spawn_next_platform")
	var list: Array = game.get("_platform_list")
	var constants := _game_constants(game)
	var gravity := float(constants["GRAVITY"])
	var jump_velocity := float(constants["JUMP_VELOCITY"])
	var move_speed := float(constants["MOVE_SPEED"])
	var platform_width := float(constants["PLATFORM_WIDTH"])
	var min_gap := float(constants["PLATFORM_GAP_MIN"])
	var max_gap := float(constants["PLATFORM_GAP_MAX"])
	var max_rise := _max_jump_rise(gravity, jump_velocity)
	var previous = null
	for entry in list:
		var platform = entry
		if platform == null or not is_instance_valid(platform):
			continue
		if previous != null:
			var gap: float = previous.position.y - platform.position.y
			if gap < min_gap - 0.01 or gap > max_gap + 0.01:
				errors.append("Plattform-Höhenabstand außerhalb des Bereichs: %.1f" % gap)
				break
			if gap >= max_rise:
				errors.append("Plattform-Höhenabstand nicht erreichbar: %.1f (max %.1f)" % [gap, max_rise])
				break
			var worst_dx: float = absf(platform.position.x - previous.position.x)
			worst_dx += float(previous.call("get_move_range")) + float(platform.call("get_move_range"))
			if worst_dx > _horizontal_reach_for_gap(gap, gravity, jump_velocity, move_speed, platform_width) + 0.01:
				errors.append("Plattform waagerecht nicht erreichbar: dx=%.1f bei gap=%.1f" % [worst_dx, gap])
				break
		previous = platform
	if previous != null and list.size() < 50:
		errors.append("Zu wenige Plattformen für den Erreichbarkeits-Test erzeugt: %d" % list.size())


func _max_jump_rise(gravity: float, jump_velocity: float) -> float:
	var velocity := jump_velocity
	var y := 0.0
	var dt := 1.0 / 60.0
	for _step in 600:
		velocity += gravity * dt
		y += velocity * dt
		if velocity >= 0.0:
			break
	return -y


func _horizontal_reach_for_gap(gap: float, gravity: float, jump_velocity: float, move_speed: float, platform_width: float) -> float:
	var velocity := jump_velocity
	var y := 0.0
	var t := 0.0
	var dt := 1.0 / 60.0
	var last_above := 0.0
	for _step in 600:
		velocity += gravity * dt
		y += velocity * dt
		t += dt
		if -y >= gap:
			last_above = t
	return last_above * move_speed + platform_width


func _drive(game: Node, frames: int) -> void:
	for _index in frames:
		game.call("_update_tilt", 1.0 / 60.0)


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_lemon_jump: " + message)
	quit(1)
