extends SceneTree

# Prüft den Aufgabentyp place_parts:
# - alle Autoren-Aufgaben haben gültige, erreichbare Antworten,
# - das Board setzt vorbelegte Felder,
# - vollständiges Einsetzen ergibt exakt die hinterlegte Antwort,
# - Entfernen sperrt die Prüfen-Taste wieder,
# - die Lösungsansicht baut ein vollständiges Board,
# - LessonShell bindet das Board und den Prüfen-Button korrekt ein,
# - bei ausgewähltem Teil nur passende Felder aktiv sind (Schneemann-Kopf).
#
# Aufruf:
#   FILL_SAVE_DIR=/tmp/fill-placement godot --headless --path . \
#     --script res://tools/check_placement.gd

const LESSON_FILES := [
	"res://data/lessons/sachunterricht_k0.json",
	"res://data/lessons/sachunterricht_k1.json",
	"res://data/lessons/sachunterricht_k2.json",
	"res://data/lessons/sachunterricht_k3.json",
	"res://data/lessons/sachunterricht_k4.json",
]

var _errors: Array[String] = []
var _checked := 0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	var first_task: Dictionary = {}
	var group_task: Dictionary = {}
	for path in LESSON_FILES:
		var text := FileAccess.get_file_as_string(path)
		var parsed: Variant = JSON.parse_string(text)
		if not (parsed is Dictionary):
			_errors.append("%s lässt sich nicht lesen." % path)
			continue
		var sections: Variant = (parsed as Dictionary).get("sections", [])
		if not (sections is Array):
			continue
		for raw_section in sections:
			if not (raw_section is Dictionary):
				continue
			var section := raw_section as Dictionary
			var tasks: Variant = section.get("tasks", [])
			if not (tasks is Array):
				continue
			for raw_task in tasks:
				if not (raw_task is Dictionary):
					continue
				var task := raw_task as Dictionary
				if str(task.get("type", "")).to_lower() != "place_parts":
					continue
				_checked += 1
				if first_task.is_empty():
					first_task = task
				if group_task.is_empty() and _task_has_groups(task):
					group_task = task
				await _check_task(task)

	if _checked != 21:
		_errors.append("Erwartet: 21 place_parts-Aufgaben, gefunden: %d." % _checked)
	if first_task.is_empty():
		_errors.append("Keine place_parts-Aufgabe gefunden.")
	else:
		await _check_drag_payload()
		await _check_overlap_priority()
		await _check_generator(first_task)
		await _check_shell_integration(first_task)
		if not group_task.is_empty():
			await _check_generator(group_task)
			await _check_shell_integration(group_task)

	if _errors.is_empty():
		print("check_placement: OK (%d Aufgaben)" % _checked)
		quit(0)
		return
	for message in _errors:
		printerr("check_placement: " + message)
	quit(1)


func _check_task(task: Dictionary) -> void:
	var task_id := str(task.get("id", "?"))
	var board := PlacementBoard.new()
	root.add_child(board)
	board.setup(task, true)
	await process_frame

	var raw_slots: Array = task.get("slots", [])
	var raw_pieces: Array = task.get("pieces", [])
	if board.get_slot_count() != raw_slots.size():
		_errors.append("%s: Board baut %d statt %d Felder." % [task_id, board.get_slot_count(), raw_slots.size()])
	if board.get_piece_count() != raw_pieces.size():
		_errors.append("%s: Board baut %d statt %d Teile." % [task_id, board.get_piece_count(), raw_pieces.size()])
	if board.get_expected_answer() != str(task.get("answer", "")):
		_errors.append("%s: Board-Erwartung weicht von der JSON-Antwort ab." % task_id)

	var prefilled: Array = task.get("prefilled", [])
	var tap_slot := ""
	for raw_slot in raw_slots:
		if not (raw_slot is Dictionary):
			continue
		var slot_data := raw_slot as Dictionary
		var slot_id := str(slot_data.get("id", ""))
		if prefilled.has(slot_id):
			if board.get_placed_piece_id(slot_id).is_empty():
				_errors.append("%s: Vorbelegtes Feld %s ist leer." % [task_id, slot_id])
		elif tap_slot.is_empty():
			tap_slot = slot_id
	if not tap_slot.is_empty():
		var tap_piece := board.get_available_piece_id_for_slot(tap_slot)
		board.select_piece(tap_piece)
		if board.get_selected_piece() != tap_piece:
			_errors.append("%s: Antippen wählt das Teil nicht aus." % task_id)
		board.call("_on_slot_pressed", tap_slot)
		if not board.is_piece_used(tap_piece):
			_errors.append("%s: Antippen des Feldes setzt das Teil nicht ein." % task_id)
		board.call("_on_slot_pressed", tap_slot)
		if board.is_piece_used(tap_piece):
			_errors.append("%s: Erneutes Antippen gibt das Teil nicht zurück." % task_id)
	for raw_slot in raw_slots:
		if not (raw_slot is Dictionary):
			continue
		var slot_data := raw_slot as Dictionary
		var slot_id := str(slot_data.get("id", ""))
		if not prefilled.has(slot_id):
			var piece_id := board.get_available_piece_id_for_slot(slot_id)
			if piece_id.is_empty():
				_errors.append("%s: Kein passendes Teil für Feld %s." % [task_id, slot_id])
				continue
			board.call("_place_in_slot", slot_id, piece_id)
	if not board.is_complete():
		_errors.append("%s: Board ist nach dem Einsetzen nicht vollständig." % task_id)
	if board.get_answer() != str(task.get("answer", "")):
		_errors.append("%s: Zusammengesetzte Antwort ist falsch: %s" % [task_id, board.get_answer()])

	# Ein belegtes Feld antippen gibt das Teil zurück in die Ablage.
	var removable_slot := ""
	for raw_slot in raw_slots:
		if raw_slot is Dictionary:
			var slot_id := str((raw_slot as Dictionary).get("id", ""))
			if not prefilled.has(slot_id):
				removable_slot = slot_id
				break
	if not removable_slot.is_empty():
		board.call("_on_slot_pressed", removable_slot)
		if board.is_complete():
			_errors.append("%s: Entfernen eines Teils lässt das Board vollständig." % task_id)
		if not board.get_answer().is_empty():
			_errors.append("%s: Unvollständiges Board liefert eine Antwort." % task_id)
		var replacement := board.get_available_piece_id_for_slot(removable_slot)
		board.call("_place_in_slot", removable_slot, replacement)
		if not board.is_complete():
			_errors.append("%s: Erneutes Einsetzen vervollständigt das Board nicht." % task_id)

	board.queue_free()
	await process_frame

	# Lösungsboard ist nicht interaktiv, aber vollständig gefüllt.
	var solution := PlacementBoard.new()
	root.add_child(solution)
	solution.setup(task, false)
	solution.show_solution()
	await process_frame
	if not solution.is_complete():
		_errors.append("%s: Lösungsboard ist nicht vollständig." % task_id)
	if solution.get_answer() != str(task.get("answer", "")):
		_errors.append("%s: Lösungsboard-Antwort ist falsch." % task_id)
	solution.queue_free()
	await process_frame


func _check_overlap_priority() -> void:
	var snowman: Dictionary = {}
	for raw_section in (JSON.parse_string(FileAccess.get_file_as_string("res://data/lessons/sachunterricht_k0.json")) as Dictionary).get("sections", []):
		if not (raw_section is Dictionary):
			continue
		for raw_task in (raw_section as Dictionary).get("tasks", []):
			if raw_task is Dictionary and str((raw_task as Dictionary).get("id", "")) == "su_k0_s05_t01":
				snowman = raw_task as Dictionary
				break
		if not snowman.is_empty():
			break
	if snowman.is_empty():
		_errors.append("Schneemann-Aufgabe su_k0_s05_t01 nicht gefunden.")
		return
	var board := PlacementBoard.new()
	board.size = Vector2(600, 375)
	root.add_child(board)
	board.setup(snowman, true)
	await process_frame
	await process_frame
	var head := board.get_node_or_null("Slot_kopf") as PlacementSlot
	var nose := board.get_node_or_null("Slot_nase") as PlacementSlot
	var hat := board.get_node_or_null("Slot_hut") as PlacementSlot
	if head == null or nose == null or hat == null:
		_errors.append("Schneemann: Kopf-, Nasen- oder Hut-Feld fehlt.")
		board.queue_free()
		return
	if head.mouse_filter != Control.MOUSE_FILTER_STOP:
		_errors.append("Schneemann: Kopf-Feld ist ohne Auswahl nicht antippbar.")
	board.begin_drag("kopf")
	if head.mouse_filter != Control.MOUSE_FILTER_STOP:
		_errors.append("Schneemann: Kopf-Feld wird bei ausgewähltem Kopf nicht aktiviert.")
	if nose.mouse_filter != Control.MOUSE_FILTER_IGNORE or hat.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		_errors.append("Schneemann: Nase/Hut blockieren das Kopf-Feld bei ausgewähltem Kopf.")
	board.clear_selection()
	if nose.mouse_filter != Control.MOUSE_FILTER_STOP or hat.mouse_filter != Control.MOUSE_FILTER_STOP:
		_errors.append("Schneemann: Nase/Hut bleiben nach dem Abwählen gesperrt.")
	board.queue_free()
	await process_frame


func _task_has_groups(task: Dictionary) -> bool:
	var counts: Dictionary = {}
	for raw_piece in task.get("pieces", []):
		if not (raw_piece is Dictionary):
			continue
		var piece_id := str((raw_piece as Dictionary).get("id", ""))
		var value := str((raw_piece as Dictionary).get("value", piece_id))
		counts[value] = int(counts.get(value, 0)) + 1
		if int(counts[value]) > 1:
			return true
	return false


func _check_generator(task: Dictionary) -> void:
	var scene := load("res://src/parent_zone/TaskGenerator.tscn") as PackedScene
	if scene == null:
		_errors.append("TaskGenerator.tscn lädt nicht.")
		return
	var generator := scene.instantiate()
	root.add_child(generator)
	await process_frame
	await process_frame
	var computed := str(generator.call("_compute_answer", task))
	if computed != str(task.get("answer", "")):
		_errors.append("Aufgaben-Generator berechnet die place_parts-Antwort falsch: %s" % computed)
	var validation := str(generator.call("_validate_task", task))
	if not validation.is_empty():
		_errors.append("Aufgaben-Generator lehnt gültige place_parts-Aufgabe ab: %s" % validation)
	var draft: Dictionary = generator.call("_default_task", "place_parts") as Dictionary
	var draft_pieces: Variant = draft.get("pieces", [])
	var draft_slots: Variant = draft.get("slots", [])
	if not (draft_pieces is Array) or (draft_pieces as Array).size() < 2:
		_errors.append("Aufgaben-Generator hat keine place_parts-Vorlage (Teile).")
	if not (draft_slots is Array) or (draft_slots as Array).size() < 2:
		_errors.append("Aufgaben-Generator hat keine place_parts-Vorlage (Felder).")
	if str(generator.call("_compute_answer", draft)).is_empty():
		_errors.append("Aufgaben-Generator berechnet die Vorlagen-Antwort nicht.")
	await _check_existing_text_editable(generator, task)
	generator.queue_free()
	await process_frame


func _check_existing_text_editable(generator: Node, task: Dictionary) -> void:
	# Neue place_parts-Aufgaben sind im Eltern-Generator ausgeblendet,
	# bestehende gespeicherte Aufgaben müssen aber weiter bearbeitbar bleiben.
	generator.call("_on_new_collection_pressed")
	await process_frame
	generator.set("_draft", task.duplicate(true))
	generator.call("_fill_task_form")
	await process_frame
	if str(generator.call("_selected_type")) != "place_parts":
		_errors.append("Bestehende place_parts-Aufgabe ist im Generator nicht mehr editierbar.")
	var type_ids: Array = generator.get("_type_ids")
	if not type_ids.has("place_parts"):
		_errors.append("Bestehende place_parts-Aufgabe fehlt in der Typenauswahl.")


func _check_drag_payload() -> void:
	var texture := load("res://assets/ui/icon_lemon.png") as Texture2D
	var piece := PlacementPiece.new()
	root.add_child(piece)
	piece.setup({"id": "test_piece", "label": "Testteil", "image": texture})
	var payload: Variant = piece.call("get_drag_payload")
	if not (payload is Dictionary) or not (payload as Dictionary).has("placement_piece"):
		_errors.append("PlacementPiece liefert keine gültige Drag-Nutzlast.")
	else:
		var slot := PlacementSlot.new()
		root.add_child(slot)
		slot.configure("test_slot", "test_piece", "Testfeld", texture, true)
		slot.size = Vector2(80, 80)
		slot.set_visual_size(Vector2(60, 60))
		if not bool(slot.call("_can_drop_data", Vector2.ZERO, payload)):
			_errors.append("PlacementSlot akzeptiert die Drag-Nutzlast nicht.")
		var received: Array[String] = []
		slot.piece_dropped.connect(func(slot_id: String, piece_id: String) -> void:
			received.append("%s:%s" % [slot_id, piece_id])
		)
		slot.call("_drop_data", Vector2.ZERO, payload)
		if received != ["test_slot:test_piece"]:
			_errors.append("PlacementSlot meldet den Drop nicht korrekt: %s" % str(received))
		slot.queue_free()
	piece.queue_free()
	await process_frame


func _check_shell_integration(task: Dictionary) -> void:
	var scene := load("res://src/core_ui/LessonShell.tscn") as PackedScene
	if scene == null:
		_errors.append("LessonShell.tscn lädt nicht.")
		return
	var shell := scene.instantiate()
	root.add_child(shell)
	await process_frame
	await process_frame
	shell.call("set_task", task, 0, 10)
	await process_frame
	await process_frame

	var board: PlacementBoard = shell.get("_placement_board") as PlacementBoard
	if board == null:
		_errors.append("LessonShell baut kein PlacementBoard.")
		shell.queue_free()
		return
	var raw_slots: Array = task.get("slots", [])
	var prefilled: Array = task.get("prefilled", [])
	var free_piece_count := raw_slots.size() - prefilled.size()
	var pieces: Array = shell.get("_placement_pieces")
	if pieces.size() != free_piece_count:
		_errors.append("LessonShell zeigt %d statt %d Ablage-Teile." % [pieces.size(), free_piece_count])
	var confirm := shell.get("_confirm_button") as Button
	if confirm == null:
		_errors.append("LessonShell hat keinen Prüfen-Button.")
	else:
		if not confirm.disabled:
			_errors.append("Prüfen-Button ist vor dem Einsetzen aktiv.")
		for raw_slot in raw_slots:
			if not (raw_slot is Dictionary):
				continue
			var slot_data := raw_slot as Dictionary
			var slot_id := str(slot_data.get("id", ""))
			if prefilled.has(slot_id):
				continue
			var piece_id := board.get_available_piece_id_for_slot(slot_id)
			board.call("_place_in_slot", slot_id, piece_id)
		await process_frame
		if confirm.disabled:
			_errors.append("Prüfen-Button bleibt nach dem Einsetzen gesperrt.")
		if str(shell.get("_selected_value")) != str(task.get("answer", "")):
			_errors.append("LessonShell übernimmt die Board-Antwort nicht.")
		shell.call("_show_solution")
		await process_frame
		if shell.get("_feedback_choice_overlay") == null:
			_errors.append("Lösungsansicht für place_parts öffnet nicht.")
		shell.call("_close_feedback_choice")
		shell.call("_open_knowledge_popup")
		await process_frame
		await process_frame
		var popup := shell.get("_knowledge_popup") as Control
		if popup == null:
			_errors.append("Warum?-Popup für place_parts öffnet nicht.")
		else:
			var center := popup.get_child(1) as CenterContainer
			if center != null and center.get_child_count() > 0:
				var panel := center.get_child(0) as PanelContainer
				if panel != null and (panel.size.x > popup.size.x + 1.0 or panel.size.y > popup.size.y + 1.0):
					_errors.append("Warum?-Popup ragt aus dem Bildschirm (%s in %s)." % [panel.size, popup.size])
		shell.call("_close_knowledge_popup")
		await process_frame
		await process_frame
	shell.queue_free()
	await process_frame
	await process_frame
