extends SceneTree

# Prüft das Spielfeld von FillCode (CodeBoard):
# - alle Garten-Grafiken sind vorhanden und geladen,
# - jede Aufgabe aus code_k0–k4 lässt sich einrichten (Wände, Wasser, Eis, Sprung, Zitronen),
# - das Brett bleibt auch OHNE Texturen zeichenbar (Ersatzgrafik),
# - Zellen und Bildschirmpunkte lassen sich ineinander umrechnen,
# - der Ablauf der Simulator-Ereignisse endet auf dem richtigen Feld (Gehen, Drehen,
#   Eisstein, Rutschen, Springen, Anstoßen) und meldet jede eingesammelte Zitrone.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_board.gd

var _errors: Array[String] = []
var _collected := 0


func _init() -> void:
	_run.call_deferred()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _make_board() -> CodeBoard:
	var board := CodeBoard.new()
	board.size = Vector2(620, 540)
	board.motion_enabled = false
	board.speed_scale = 0.1
	root.add_child(board)
	return board


func _run() -> void:
	root.size = Vector2i(1280, 720)
	await process_frame
	# 1) Alle Grafiken vorhanden.
	for key in CodeBoard.TEXTURE_FILES:
		_expect(CodeBoard.texture_for(str(key)) != null, "Grafik fehlt: %s (%s)." % [key, CodeBoard.TEXTURE_FILES[key]])

	var board := _make_board()
	await process_frame
	await process_frame
	_expect(board.cell_size >= 80.0, "Felder sind zu klein (%d px)." % int(board.cell_size))
	var board_extent := board.cell_size * 5.0
	_expect(board_extent <= minf(board.size.x, board.size.y), "Das Brett ist größer als sein Platz.")

	# 2) Zellen <-> Punkte
	for y in 5:
		for x in 5:
			var cell := Vector2i(x, y)
			var center := board.call("_cell_center", cell) as Vector2
			_expect(board.cell_at_local(center) == cell, "Zelle %s wird nicht erkannt." % cell)
	_expect(board.cell_at_local(Vector2(-5, -5)) == Vector2i(-1, -1), "Punkt außerhalb liefert eine Zelle.")

	# 3) Alle Aufgaben einrichten
	var loader: Variant = load("res://src/subjects/fill_code/CodeLessonLoader.gd")
	var checked := 0
	for grade in 5:
		var file := FileAccess.open("res://data/lessons/code_k%d.json" % grade, FileAccess.READ)
		var parsed: Variant = JSON.parse_string(file.get_as_text())
		for raw_section in (parsed as Dictionary).get("sections", []):
			var section: Dictionary = raw_section
			for raw_task in section.get("tasks", []):
				var task: Dictionary = loader._normalize_task(raw_task as Dictionary, section)
				if task.is_empty():
					continue
				board.setup(task)
				checked += 1
				_expect(board.fill_cell == task.get("start"), "%s: Fill steht nicht am Start." % task.get("id", "?"))
				_expect(board.remaining_count() == (task.get("collectibles", []) as Array).size(), "%s: Zitronenzahl stimmt nicht." % task.get("id", "?"))
				_expect(board.walls.size() == (task.get("walls", []) as Array).size(), "%s: Hindernisse stimmen nicht." % task.get("id", "?"))
		await process_frame
	_expect(checked >= 340, "Nur %d Aufgaben eingerichtet." % checked)

	# 4) Ohne Texturen zeichnen (Ersatzgrafik)
	var saved_cache: Dictionary = CodeBoard._texture_cache.duplicate()
	for key in CodeBoard.TEXTURE_FILES:
		CodeBoard._texture_cache[str(key)] = null
	var task_with_everything := {
		"start": Vector2i(0, 0), "goal": Vector2i(4, 4), "facing": "east",
		"walls": [Vector2i(2, 2)], "water": [Vector2i(1, 0)], "ice": [Vector2i(3, 0)], "jump": [Vector2i(0, 3)],
		"collectibles": [Vector2i(4, 0), Vector2i(0, 4)]
	}
	board.setup(task_with_everything)
	board.set_marks({Vector2i(1, 1): Color(1, 0, 0, 0.3)})
	for _i in 3:
		await process_frame
	_expect(board.remaining_count() == 2, "Ersatzgrafik: Zitronen fehlen.")
	CodeBoard._texture_cache = saved_cache
	board.clear_marks()

	# 4b) Vier Ansichten: Ost/West Seite (West gespiegelt), Süden vorne, Norden hinten.
	board.setup(task_with_everything)
	var views := {}
	for facing in 4:
		board.fill_facing = facing
		board._apply_facing_visual()
		views[facing] = [board._sprite.texture, board._sprite.scale.x]
	_expect(views[0][0] == CodeBoard.FILL_RUN and views[0][1] > 0.0, "Osten zeigt nicht die Seitenansicht.")
	_expect(views[2][0] == CodeBoard.FILL_RUN and views[2][1] < 0.0, "Westen zeigt keine gespiegelte Seitenansicht.")
	_expect(views[1][0] == CodeBoard.FILL_IDLE, "Süden zeigt nicht die Vorderansicht.")
	_expect(views[3][0] == CodeBoard.FILL_BACK, "Norden zeigt nicht die Rückansicht.")
	_expect(CodeBoard.FILL_BACK != CodeBoard.FILL_IDLE and CodeBoard.FILL_BACK != null, "Rückansicht fehlt.")
	_expect(board._sprite.texture_filter == CanvasItem.TEXTURE_FILTER_LINEAR, "Fill auf dem Brett wird mit Mipmaps verwaschen statt linear gefiltert.")
	board.fill_facing = int(task_with_everything.get("facing_index", 0))
	board.reset_to_start()

	# 5) Ereignisse abspielen (Eis, Rutschen, Sprung, Anstoßen)
	board.collected.connect(func(_cell: Vector2i) -> void: _collected += 1)
	var run_task := {
		"start": Vector2i(0, 2), "goal": Vector2i(4, 2), "facing": "east",
		"walls": [], "water": [Vector2i(1, 2)], "ice": [], "jump": [],
		"collectibles": [Vector2i(0, 1)],
		"inventory": {"ice": 1, "jump": 0}
	}
	var sim := CodeSimulator.from_task(run_task)
	board.setup(run_task)
	var program := [
		{"kind": "left"}, {"kind": "forward"}, {"kind": "right"}, {"kind": "right"}, {"kind": "forward"},
		{"kind": "left"}, {"kind": "place_ice"}, {"kind": "forward"}, {"kind": "forward"}
	]
	var result := sim.run(program)
	for event in result.get("events", []):
		await board.play_event(event)
	_expect(board.fill_cell == result.get("cell"), "Brett endet auf %s statt %s." % [board.fill_cell, result.get("cell")])
	_expect(board.fill_facing == int(result.get("facing")), "Brett schaut in falsche Richtung.")
	_expect(board.ice.has(Vector2i(1, 2)) and not board.water.has(Vector2i(1, 2)), "Eisstein wird nicht gezeigt.")
	_expect(_collected == 1 and board.remaining_count() == 0, "Zitrone wurde nicht gemeldet (%d)." % _collected)

	var jump_task := {
		"start": Vector2i(0, 0), "goal": Vector2i(3, 0), "facing": "east",
		"jump": [Vector2i(1, 0)], "walls": [Vector2i(0, 3)]
	}
	var jump_sim := CodeSimulator.from_task(jump_task)
	board.setup(jump_task)
	var jump_result := jump_sim.run([{"kind": "forward"}])
	for event in jump_result.get("events", []):
		await board.play_event(event)
	_expect(board.fill_cell == Vector2i(3, 0), "Sprung endet auf %s statt (3,0)." % board.fill_cell)

	var crash_result := jump_sim.run([{"kind": "right"}, {"kind": "right"}, {"kind": "forward"}])
	board.setup(jump_task)
	for event in crash_result.get("events", []):
		await board.play_event(event)
	_expect(str(crash_result.get("reason")) == "rand", "Anstoßen am Rand wird nicht erkannt.")
	_expect(board.marks.has(Vector2i(-1, 0)), "Anstoß-Feld ist nicht markiert.")
	board.reset_to_start()
	_expect(board.fill_cell == Vector2i(0, 0) and board.marks.size() >= 0, "Zurücksetzen scheitert.")
	board.set_pose("cheer")
	board.set_pose("sad")
	board.set_pose("idle")

	# 6) Tastatur: Pfeiltaste meldet das Nachbarfeld
	board.interactive = true
	var pressed: Array[Vector2i] = []
	board.cell_pressed.connect(func(cell: Vector2i) -> void: pressed.append(cell))
	var key_event := InputEventKey.new()
	key_event.keycode = KEY_RIGHT
	key_event.pressed = true
	board._gui_input(key_event)
	_expect(pressed.size() == 1 and pressed[0] == Vector2i(1, 0), "Pfeiltaste meldet kein Nachbarfeld (%s)." % str(pressed))

	board.queue_free()
	await process_frame
	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_board: OK (Grafiken, alle Aufgaben, Ersatzgrafik, Ereignisse, Zellen, Tastatur)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_board: " + message)
	quit(1)
