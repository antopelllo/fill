extends SceneTree

# Prüft die Programmleiste (CodeProgramBar) von FillCode:
# - feste Felder: genau `limit` Felder, Limit wird durchgesetzt,
# - Einfügemarke, Einfügen mitten im Programm, Weg/Tauschen/Davor,
# - Wiederhole-Blöcke (Zählregel, Zahl ändern, Schleife beenden),
# - Verschieben und Ablegen per Drag-and-Drop,
# - Zurück/Alles weg, Sperren, Hervorheben und Altformat.
#
# Aufruf:
#   godot --headless --path . --script res://tools/check_code_program_bar.gd

var _errors: Array[String] = []


func _init() -> void:
	_run.call_deferred()


func _make_bar(limit: int, loops: bool = true) -> Control:
	var script: GDScript = load("res://src/subjects/fill_code/CodeProgramBar.gd")
	var bar: Control = script.new()
	bar.custom_minimum_size = Vector2(560, 200)
	bar.size = Vector2(560, 200)
	root.add_child(bar)
	bar.call("configure", limit, true, loops, "Dein Programm")
	return bar


func _kinds(bar: Control) -> Array[String]:
	var kinds: Array[String] = []
	for item in bar.call("get_program"):
		kinds.append(str((item as Dictionary).get("kind", "")))
	return kinds


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_errors.append(message)


func _slot_count(bar: Control) -> int:
	var total := 0
	var flow: Node = bar.get("_flow")
	for child in flow.get_children():
		if child is Button and str(child.get("variant")) == "slot":
			total += 1
	return total


func _run() -> void:
	root.size = Vector2i(1280, 720)
	await process_frame

	# 1) Felder und Limit
	var bar := _make_bar(4)
	await process_frame
	_expect(_slot_count(bar) == 4, "Leere Leiste zeigt %d statt 4 Felder." % _slot_count(bar))
	_expect(str(bar.call("check_runnable")) == "leer", "Leere Leiste ist laufbar.")
	for kind in ["forward", "forward", "right"]:
		_expect(bool(bar.call("add_command", {"kind": kind}).get("ok")), "Befehl %s nicht eingefügt." % kind)
	_expect(int(bar.call("count")) == 3, "Zählt %d statt 3." % int(bar.call("count")))
	_expect(_slot_count(bar) == 1, "Nach 3 Befehlen sollte ein Feld frei sein (%d)." % _slot_count(bar))
	_expect(bool(bar.call("add_command", {"kind": "forward"}).get("ok")), "Vierter Befehl abgelehnt.")
	var overflow: Dictionary = bar.call("add_command", {"kind": "left"})
	_expect(not bool(overflow.get("ok")) and str(overflow.get("reason")) == "limit", "Fünfter Befehl wurde nicht abgelehnt.")
	_expect(_slot_count(bar) == 0, "Volle Leiste zeigt noch freie Felder.")

	# 2) Löschen in der Mitte, Tauschen, Davor einfügen
	_expect(bool(bar.call("remove_path", [1])), "Löschen in der Mitte scheitert.")
	_expect(_kinds(bar) == ["forward", "right", "forward"], "Nach dem Löschen: %s." % str(_kinds(bar)))
	bar.call("select_path", [1])
	bar.get("_swap_button").pressed.emit()
	bar.call("add_command", {"kind": "left"})
	_expect(_kinds(bar) == ["forward", "left", "forward"], "Tauschen: %s." % str(_kinds(bar)))
	bar.call("select_path", [2])
	bar.get("_before_button").pressed.emit()
	bar.call("add_command", {"kind": "right"})
	_expect(_kinds(bar) == ["forward", "left", "right", "forward"], "Davor einfügen: %s." % str(_kinds(bar)))

	# 3) Undo / Alles weg
	_expect(bool(bar.call("clear")), "Alles weg scheitert.")
	_expect(int(bar.call("count")) == 0, "Alles weg leert nicht.")
	_expect(bool(bar.call("undo")), "Zurück nach Alles weg scheitert.")
	_expect(int(bar.call("count")) == 4, "Zurück stellt %d statt 4 Befehle her." % int(bar.call("count")))
	bar.queue_free()
	await process_frame

	# 4) Wiederhole-Block: Zählregel, Zahl, Fertig-Haken
	bar = _make_bar(5)
	await process_frame
	bar.call("add_command", {"kind": "forward"})
	var loop_result: Dictionary = bar.call("add_command", {"kind": "repeat", "times": 2, "body": []})
	_expect(bool(loop_result.get("ok")), "Wiederhole-Block nicht eingefügt.")
	_expect(str(bar.call("check_runnable")) == "schleife_leer", "Leerer Block ist laufbar.")
	_expect(int((bar.call("cursor_state") as Dictionary).get("container")) == 1, "Marke springt nicht in den Block.")
	bar.call("add_command", {"kind": "forward"})
	bar.call("add_command", {"kind": "right"})
	_expect(int(bar.call("count")) == 3, "Block zählt selbst mit: %d statt 3." % int(bar.call("count")))
	_expect(str(bar.call("check_runnable")) == "", "Gefüllter Block ist nicht laufbar.")
	var program: Array = bar.call("get_program")
	_expect(program.size() == 2 and (program[1] as Dictionary).get("body").size() == 2, "Block hat nicht 2 Befehle.")
	bar.call("_on_header_pressed", 1)
	_expect(int((bar.call("get_program")[1] as Dictionary).get("times")) == 3, "Tippen auf den Kopf erhöht die Zahl nicht.")
	for _i in 3:
		bar.call("_on_header_pressed", 1)
	_expect(int((bar.call("get_program")[1] as Dictionary).get("times")) == 2, "Zahl springt nicht von 5 auf 2 zurück.")
	bar.call("_on_loop_done_pressed", 1)
	_expect(int((bar.call("cursor_state") as Dictionary).get("container")) == -1, "Haken beendet die Schleife nicht.")
	bar.call("add_command", {"kind": "left"})
	_expect(_kinds(bar) == ["forward", "repeat", "left"], "Befehl nach der Schleife: %s." % str(_kinds(bar)))
	_expect(int(bar.call("count")) == 4, "Zählt %d statt 4." % int(bar.call("count")))
	# Schleife in der Schleife ist verboten.
	bar.call("set_cursor", 1, 0)
	var nested: Dictionary = bar.call("insert_at", 1, 0, {"kind": "repeat", "times": 2, "body": []})
	_expect(not bool(nested.get("ok")), "Verschachtelte Schleife wurde angenommen.")
	# Befehl aus dem Block herausziehen, in den Block hinein schieben.
	_expect(bool(bar.call("move_path", [1, 0], -1, 0)), "Herausschieben aus dem Block scheitert.")
	_expect(_kinds(bar) == ["forward", "forward", "repeat", "left"], "Nach Herausschieben: %s." % str(_kinds(bar)))
	_expect(bool(bar.call("move_path", [0], 2, 1)), "Hineinschieben in den Block scheitert.")
	_expect(_kinds(bar) == ["forward", "repeat", "left"], "Nach Hineinschieben: %s." % str(_kinds(bar)))
	_expect(int((bar.call("get_program")[1] as Dictionary).get("body").size()) == 2, "Block hat nach Hineinschieben nicht 2 Befehle.")
	_expect(not bool(bar.call("move_path", [1], 1, 0)), "Block ließ sich in sich selbst schieben.")
	_expect(bool(bar.call("remove_path", [1])), "Block entfernen scheitert.")
	_expect(int(bar.call("count")) == 2, "Nach dem Entfernen zählt %d statt 2." % int(bar.call("count")))
	bar.queue_free()
	await process_frame

	# 5) Drag-and-Drop über die Blöcke
	bar = _make_bar(4)
	await process_frame
	bar.call("add_command", {"kind": "forward"})
	bar.call("add_command", {"kind": "right"})
	var flow: Node = bar.get("_flow")
	var first_chip: Button = null
	var first_slot: Button = null
	for child in flow.get_children():
		if child is Button and str(child.get("variant")) == "chip" and first_chip == null:
			first_chip = child
		if child is Button and str(child.get("variant")) == "slot" and first_slot == null:
			first_slot = child
	_expect(first_chip != null and first_slot != null, "Drag-Test: Chip oder Feld fehlt.")
	if first_chip != null and first_slot != null:
		var palette_payload := {"code_cmd": {"kind": "left"}}
		_expect(bool(first_chip.call("_can_drop_data", Vector2.ZERO, palette_payload)), "Chip nimmt keinen Palette-Befehl an.")
		first_chip.call("_drop_data", Vector2.ZERO, palette_payload)
		_expect(_kinds(bar) == ["left", "forward", "right"], "Drop vor Chip: %s." % str(_kinds(bar)))
		bar.call("set_cursor", -1, 3)
		flow = bar.get("_flow")
		var moved_chip: Button = null
		for child in flow.get_children():
			if child is Button and str(child.get("variant")) == "chip":
				moved_chip = child
				break
		var drag: Variant = moved_chip.call("build_drag_payload")
		_expect(drag is Dictionary and (drag as Dictionary).has("from_path"), "Chip liefert keine Drag-Daten.")
		var slot_now: Button = null
		for child in flow.get_children():
			if child is Button and str(child.get("variant")) == "slot":
				slot_now = child
		slot_now.call("_drop_data", Vector2.ZERO, drag)
		_expect(_kinds(bar) == ["forward", "right", "left"], "Chip ans Ende ziehen: %s." % str(_kinds(bar)))
		var repeat_payload := {"code_cmd": {"kind": "repeat", "times": 2, "body": []}}
		var inner_target := {"container": 0, "index": 0}
		first_slot.set("drop_target", inner_target)
		_expect(not bool(first_slot.call("_can_drop_data", Vector2.ZERO, repeat_payload)), "Schleife darf nicht in eine Schleife gelegt werden.")
	bar.queue_free()
	await process_frame

	# 6) Sperren, Hervorheben, Altformat, Unterprogramm-Leiste
	bar = _make_bar(3)
	await process_frame
	bar.call("set_program", [{"kind": "forward", "repeat": 3}, {"kind": "left"}])
	var legacy: Array = bar.call("get_program")
	_expect(str((legacy[0] as Dictionary).get("kind")) == "repeat" and int((legacy[0] as Dictionary).get("times")) == 3, "Altformat wird nicht zum Block.")
	_expect(int(bar.call("count")) == 2, "Altformat zählt %d statt 2." % int(bar.call("count")))
	bar.call("set_locked", true)
	_expect(str(bar.call("add_command", {"kind": "right"}).get("reason")) == "locked", "Gesperrte Leiste nimmt Befehle an.")
	bar.call("highlight", [0, 0], "active")
	var chip_block := bar.call("get_block", [0, 0]) as Button
	_expect(chip_block != null and str(chip_block.get("block_state")) == "active", "Hervorhebung fehlt am Befehl im Block.")
	bar.call("highlight", [1], "active")
	_expect(str(chip_block.get("block_state")) == "done", "Vorheriger Befehl wird nicht als erledigt markiert.")
	bar.call("mark_error", [1])
	var error_block := bar.call("get_block", [1]) as Button
	_expect(error_block != null and str(error_block.get("block_state")) == "error", "Fehler wird nicht markiert.")
	bar.call("set_locked", false)
	var after_unlock := bar.call("get_block", [1]) as Button
	_expect(after_unlock != null and str(after_unlock.get("block_state")) == "error", "Entsperren löscht die Fehlermarkierung.")
	bar.call("clear_highlight")
	_expect(str((bar.call("get_block", [1]) as Button).get("block_state")) == "normal", "Hervorhebung wird nicht gelöscht.")
	bar.queue_free()
	await process_frame

	var script: GDScript = load("res://src/subjects/fill_code/CodeProgramBar.gd")
	var function_bar: Control = script.new()
	root.add_child(function_bar)
	function_bar.set("scope_name", "fn")
	function_bar.call("configure", 3, true, false, "Zauberspruch")
	_expect(not bool(function_bar.call("add_command", {"kind": "call"}).get("ok")), "Zauberspruch darf sich nicht selbst aufrufen.")
	_expect(not bool(function_bar.call("add_command", {"kind": "repeat", "times": 2, "body": []}).get("ok")), "Zauberspruch nimmt eine Schleife an.")
	_expect(bool(function_bar.call("add_command", {"kind": "forward"}).get("ok")), "Zauberspruch nimmt keinen Befehl an.")
	function_bar.queue_free()
	await process_frame

	_finish()


func _finish() -> void:
	if _errors.is_empty():
		print("check_code_program_bar: OK (Felder, Limit, Einfügemarke, Tauschen, Schleifen, Drag-and-Drop, Zurück, Sperren, Hervorheben)")
		quit(0)
		return
	for message in _errors:
		printerr("check_code_program_bar: " + message)
	quit(1)
