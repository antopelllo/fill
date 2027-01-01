extends SceneTree

# Prüft die Fill-Flight-Röhren: nur jede fünfte Röhre schwingt vertikal,
# Röhren springen beim Score-Wechsel nicht, das Tempo bleibt moderat und
# die untere Röhre reicht immer bis unter den Bildschirmrand.
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-flight godot --headless --path . \
#     --script res://tools/check_fill_flight.gd

const SPAWNER_SCRIPT := "res://src/minigames/fill_flight/ObstacleSpawner.gd"
const SCREEN := Vector2(1280.0, 720.0)
const GROUND_TOP := 646.0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var errors: Array[String] = []
	var script := load(SPAWNER_SCRIPT) as GDScript
	if script == null:
		_fail(["ObstacleSpawner.gd lädt nicht."])
		return
	var spawner: Node = script.new() as Node
	root.add_child(spawner)
	await process_frame
	spawner.call("setup", SCREEN, GROUND_TOP)
	spawner.call("reset")
	# 10 Röhren direkt spawnen (ohne Bewegung), dann Typprüfung.
	for index in 10:
		spawner.call("_spawn_pipe")
	var pipes: Array = spawner.get("_pipes")
	if pipes.size() != 10:
		errors.append("Es wurden nicht 10 Röhren erzeugt.")
	var moving_count := 0
	for index in pipes.size():
		var pipe: Node2D = pipes[index]
		var is_moving := bool(pipe.get("moving"))
		if is_moving:
			moving_count += 1
		var expected_moving := (index + 1) % 5 == 0
		if is_moving != expected_moving:
			errors.append("Röhre %d: moving=%s, erwartet %s (nur jede 5.)" % [index + 1, is_moving, expected_moving])
	if moving_count != 2:
		errors.append("Von 10 Röhren sollten genau 2 schwingen, sind aber %d." % moving_count)

	# Untere Röhre muss bis unter den Bildschirmrand reichen (kein Schweben).
	var first_pipe: Node2D = pipes[0]
	var rects: Array = first_pipe.call("get_collision_rects")
	if rects.size() < 2:
		errors.append("Röhre hat keine zwei Kollisionsrechtecke.")
	else:
		var bottom_rect: Rect2 = rects[1]
		if bottom_rect.end.y < SCREEN.y + 100.0:
			errors.append("Untere Röhre endet bei y=%0.1f und reicht nicht bis unten." % bottom_rect.end.y)
		var top_rect: Rect2 = rects[0]
		if top_rect.position.y > -SCREEN.y:
			errors.append("Obere Röhre beginnt nicht weit genug oben.")

	# Bewegte Röhre: Position darf beim Score-Wechsel nicht springen.
	var far_rect := Rect2(-10000.0, -10000.0, 1.0, 1.0)
	var moving_pipe: Node2D = null
	for pipe in pipes:
		if bool(pipe.get("moving")):
			moving_pipe = pipe
			break
	if moving_pipe == null:
		errors.append("Keine bewegte Röhre zum Testen gefunden.")
	else:
		spawner.set("_active", true)
		spawner.set("_spawn_timer", 999.0)
		for _frame in 10:
			spawner.call("update_game", 1.0 / 60.0, far_rect)
		var before_y: float = moving_pipe.position.y
		var before_vy := absf(float(moving_pipe.get("move_amplitude")) * float(moving_pipe.get("move_speed")))
		spawner.set("_score", 25)
		spawner.call("update_game", 1.0 / 60.0, far_rect)
		var after_y: float = moving_pipe.position.y
		var max_step := before_vy / 60.0 + 0.01
		if absf(after_y - before_y) > max_step:
			errors.append("Bewegte Röhre springt beim Score-Wechsel (%0.3f -> %0.3f)." % [before_y, after_y])

	# Tempo moderat und unabhängig von plötzlichen Sprüngen.
	spawner.set("_score", 0)
	var x_before: float = first_pipe.position.x
	spawner.call("update_game", 0.1, far_rect)
	var moved := x_before - first_pipe.position.x
	if moved > 16.1:
		errors.append("Röhren sind zu schnell: %0.1f px in 0,1 s." % moved)
	spawner.set("_score", 100)
	x_before = first_pipe.position.x
	spawner.call("update_game", 0.1, far_rect)
	moved = x_before - first_pipe.position.x
	if moved > 26.1:
		errors.append("Maximaltempo ist zu hoch: %0.1f px in 0,1 s." % moved)

	# Biene: spawnt zwischen Röhren, fliegt nach links und löst bei
	# Berührung sofort den Verlust aus (Rückgabe true).
	spawner.call("reset")
	spawner.set("_spawn_timer", 999.0)
	spawner.set("_bee_timer", 0.0)
	spawner.call("update_game", 1.0 / 60.0, far_rect)
	var bees: Array = spawner.get("_bees")
	if bees.is_empty():
		errors.append("Biene wurde nicht gespawt.")
	else:
		var bee: Node2D = bees[0]
		var bee_x: float = bee.position.x
		spawner.call("update_game", 1.0 / 60.0, far_rect)
		if bee.position.x >= bee_x:
			errors.append("Biene fliegt nicht nach links.")
		var hit_player: Rect2 = bee.call("get_collision_rect") as Rect2
		hit_player = hit_player.grow(-2.0)
		if not bool(spawner.call("update_game", 1.0 / 60.0, hit_player)):
			errors.append("Bienen-Berührung beendet das Spiel nicht.")

	spawner.queue_free()
	await process_frame
	if errors.is_empty():
		print("check_fill_flight: OK (jede 5. Röhre bewegt, kein Positionssprung, Bodenkontakt, Tempo)")
		quit(0)
		return
	_fail(errors)


func _fail(errors: Array[String]) -> void:
	for message in errors:
		printerr("check_fill_flight: " + message)
	quit(1)
