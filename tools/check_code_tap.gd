extends SceneTree

# Prüft den Vorschul-Programmiermodus „Tippe den Weg“ (code mode tap_path):
# - fill_code ist für Klasse 0 freigeschaltet,
# - code_k0 liefert 10 Aufgaben,
# - Programmleiste, Befehle und „Los!“ sind ausgeblendet,
# - das 5×5-Spielfeld hat große Felder und nimmt Touch-Eingaben an,
# - ein Tipp auf ein Nachbarfeld bewegt und dreht den Pfeil,
# - Mauern und nicht benachbarte Felder blockieren,
# - der Weg bis zum Ziel wird als richtig gewertet.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_tap.gd

const GRID := 5
const DIRECTIONS := [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const FACING_ROTATIONS := [0.0, PI * 0.5, PI, -PI * 0.5]

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	root.size = Vector2i(1280, 720)
	var save_manager := root.get_node_or_null("SaveManager")
	var registry := root.get_node_or_null("SubjectRegistry")
	if save_manager == null or registry == null:
		_finish("SaveManager oder SubjectRegistry fehlt.")
		return
	save_manager.complete_profile_setup("Testkind", "neutral", 0)
	save_manager.set_code_tutorials_enabled(false)
	save_manager.set_reduced_motion(true)
	if not bool(registry.call("is_grade_supported", "fill_code", 0)):
		_errors.append("fill_code ist für Klasse 0 nicht freigeschaltet.")
	var scene := load("res://src/subjects/fill_code/CodeRunner.tscn") as PackedScene
	if scene == null:
		_finish("CodeRunner.tscn lädt nicht.")
		return
	var runner := scene.instantiate()
	root.add_child(runner)
	await process_frame
	await process_frame
	await process_frame

	var tasks: Array = runner.get("_tasks")
	if tasks.size() != 10:
		_errors.append("code_k0 liefert %d statt 10 Aufgaben." % tasks.size())
		_finish("")
		return
	for task in tasks:
		if str((task as Dictionary).get("mode", "")) != "tap_path":
			_errors.append("Aufgabe %s hat nicht den Modus tap_path." % task.get("id", "?"))
		if not _reachable(task.get("start"), task.get("goal"), task.get("walls", [])):
			_errors.append("Aufgabe %s ist nicht erreichbar." % task.get("id", "?"))

	var bar: Control = runner.get("program_bar")
	if bar != null and bar.visible:
		_errors.append("Die Programmleiste ist im Tipp-Modus sichtbar.")
	var run_button := runner.get("run_button") as Button
	if run_button != null and run_button.visible:
		_errors.append("„Los!“ ist im Tipp-Modus sichtbar.")
	for button_name in ["undo_button", "clear_button", "speed_button"]:
		var tool_button := runner.get(button_name) as Button
		if tool_button != null and tool_button.visible:
			_errors.append("Werkzeugknopf ist im Tipp-Modus sichtbar: %s" % button_name)
	var board: Control = runner.get("board")
	if board == null or not bool(board.get("interactive")):
		_errors.append("Das Spielfeld ist im Tipp-Modus nicht antippbar.")
		_finish("")
		return
	var cell_size := float(board.get("cell_size"))
	if cell_size < 64.0:
		_errors.append("Die Felder sind zu klein zum Antippen (%d px)." % int(cell_size))

	# Ein Schritt auf ein Nachbarfeld bewegt Fill und dreht ihn.
	var task: Dictionary = tasks[0]
	var start: Vector2i = task.get("start")
	var goal: Vector2i = task.get("goal")
	var walls: Dictionary = runner.get("_walls")
	var step := _best_step(start, goal, walls)
	if step == Vector2i(-1, -1):
		_errors.append("Kein Nachbarschritt für den Bewegungstest gefunden.")
	else:
		var center: Vector2 = board.call("cell_global_center", step)
		var down := InputEventScreenTouch.new()
		down.index = 0
		down.position = center
		down.pressed = true
		Input.parse_input_event(down)
		await process_frame
		var up := InputEventScreenTouch.new()
		up.index = 0
		up.position = center
		up.pressed = false
		Input.parse_input_event(up)
		await create_timer(0.7).timeout
		if runner.get("_player_cell") != step:
			_errors.append("Tipp auf ein Nachbarfeld bewegt Fill nicht (%s statt %s)." % [runner.get("_player_cell"), step])
		var expected_facing := _facing_for_delta(step - start)
		if int(runner.get("_player_facing")) != expected_facing:
			_errors.append("Fill dreht sich nicht in die Laufrichtung.")
		if int(board.get("fill_facing")) != expected_facing:
			_errors.append("Die Spielfeld-Figur dreht sich nicht in die Laufrichtung.")

	# Mauer blockiert.
	var wall_task_index := -1
	var wall_cell := Vector2i(-1, -1)
	for index in tasks.size():
		var candidate: Dictionary = tasks[index]
		var candidate_start: Vector2i = candidate.get("start")
		for raw_wall in candidate.get("walls", []):
			var wall: Vector2i = raw_wall
			if absi(wall.x - candidate_start.x) + absi(wall.y - candidate_start.y) == 1:
				wall_task_index = index
				wall_cell = wall
				break
		if wall_task_index >= 0:
			break
	if wall_task_index >= 0:
		runner.call("_load_task", wall_task_index)
		await process_frame
		var before: Vector2i = runner.get("_player_cell")
		runner.call("_on_tap_path_cell", _index(wall_cell))
		await create_timer(0.6).timeout
		if runner.get("_player_cell") != before:
			_errors.append("Der Pfeil läuft durch eine Mauer.")
	else:
		_errors.append("Keine Aufgabe mit angrenzender Mauer gefunden.")

	# Nicht benachbartes Feld blockiert.
	runner.call("_load_task", 0)
	await process_frame
	var current: Vector2i = runner.get("_player_cell")
	var goal0: Vector2i = tasks[0].get("goal", Vector2i.ZERO)
	var far := Vector2i(clampi(current.x + 2, 0, GRID - 1), current.y)
	if far == current or far == goal0:
		far = Vector2i(clampi(current.x - 2, 0, GRID - 1), current.y)
	if far != current:
		runner.call("_on_tap_path_cell", _index(far))
		await create_timer(0.3).timeout
		if runner.get("_player_cell") != current:
			_errors.append("Der Pfeil springt über mehrere Felder.")

	# Kompletter Weg bis zum Ziel wird als richtig gewertet.
	runner.call("_load_task", 0)
	await process_frame
	var path := _path_to_goal(tasks[0].get("start"), tasks[0].get("goal"), runner.get("_walls"))
	if path.is_empty():
		_errors.append("Kein Weg zum Ziel für den Abschlusstest gefunden.")
	else:
		for cell in path:
			runner.call("_on_tap_path_cell", _index(cell))
			await create_timer(0.45).timeout
		await create_timer(0.6).timeout
		if int(runner.get("_correct")) < 1:
			_errors.append("Das Erreichen des Ziels wurde nicht als richtig gewertet.")

	runner.queue_free()
	_finish("")


func _reachable(start: Vector2i, goal: Vector2i, raw_walls: Array) -> bool:
	var walls := {}
	for raw_wall in raw_walls:
		walls[raw_wall] = true
	return not _path_to_goal(start, goal, walls).is_empty()


func _path_to_goal(start: Vector2i, goal: Vector2i, walls: Dictionary) -> Array[Vector2i]:
	var queue: Array[Vector2i] = [start]
	var previous := {start: start}
	var head := 0
	while head < queue.size():
		var current := queue[head]
		head += 1
		if current == goal:
			var path: Array[Vector2i] = []
			var cursor := goal
			while cursor != start:
				path.push_front(cursor)
				cursor = previous[cursor]
			return path
		for direction in DIRECTIONS:
			var next: Vector2i = current + direction
			if next.x < 0 or next.y < 0 or next.x >= GRID or next.y >= GRID:
				continue
			if walls.has(next) or previous.has(next):
				continue
			previous[next] = current
			queue.append(next)
	return []


func _best_step(start: Vector2i, goal: Vector2i, walls: Dictionary) -> Vector2i:
	var best := Vector2i(-1, -1)
	var best_length := 999
	for direction in DIRECTIONS:
		var next: Vector2i = start + direction
		if next.x < 0 or next.y < 0 or next.x >= GRID or next.y >= GRID or walls.has(next):
			continue
		var path := _path_to_goal(next, goal, walls)
		if path.is_empty() and next != goal:
			continue
		var length := path.size()
		if length < best_length:
			best_length = length
			best = next
	return best


func _facing_for_delta(delta: Vector2i) -> int:
	if delta == Vector2i(1, 0):
		return 0
	if delta == Vector2i(0, 1):
		return 1
	if delta == Vector2i(-1, 0):
		return 2
	return 3


func _index(cell: Vector2i) -> int:
	return cell.y * GRID + cell.x


func _finish(fatal: String) -> void:
	if not fatal.is_empty():
		_errors.append(fatal)
	if _errors.is_empty():
		print("check_code_tap: OK (Klasse 0, 10 Tipp-Aufgaben, Bewegung, Drehung, Mauern, Ziel)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_tap: " + message)
	quit(1)
