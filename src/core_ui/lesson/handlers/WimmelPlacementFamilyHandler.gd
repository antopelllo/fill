class_name WimmelPlacementFamilyHandler
extends LessonTaskHandler

## Aufgaben-Handler-Familie für: place_parts, wimmel

func build(task: Dictionary) -> void:
	var type_id = str(task.get("type", "choice")).to_lower()
	if type_id == "wimmel":
		shell._build_wimmel()
	else:
		shell._build_place_parts()


func _build_place_parts() -> void:
	var raw_slots: Variant = shell._task.get("slots", [])
	var raw_pieces: Variant = shell._task.get("pieces", [])
	if not (raw_slots is Array) or not (raw_pieces is Array) or (raw_slots as Array).is_empty() or (raw_pieces as Array).is_empty():
		shell._build_choice(shell._get_choices(), false)
		return
	var box = HBoxContainer.new()
	box.custom_minimum_size = Vector2(660, 0)
	box.add_theme_constant_override("separation", 10)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var board_aspect = clampf(float(shell._task.get("board_aspect", 1.6)), 1.2, 2.2)
	var board_holder = AspectRatioContainer.new()
	board_holder.ratio = board_aspect
	board_holder.stretch_mode = AspectRatioContainer.STRETCH_WIDTH_CONTROLS_HEIGHT
	board_holder.custom_minimum_size = Vector2(320, 320.0 / board_aspect)
	board_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	board_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var board = PlacementBoard.new()
	board.name = "PlacementBoard"
	board_holder.add_child(board)
	board.setup(shell._task)
	board.answer_changed.connect(shell._on_placement_answer_changed)
	board.selection_changed.connect(shell._on_placement_selection_changed)
	board.piece_used.connect(shell._on_placement_piece_used)
	board.piece_freed.connect(shell._on_placement_piece_freed)
	shell._placement_board = board
	box.add_child(board_holder)

	var side = VBoxContainer.new()
	side.custom_minimum_size = Vector2(200, 0)
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 6)
	var tray_title = Label.new()
	tray_title.text = "Teile"
	tray_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(tray_title, 16, FillTheme.TEAL_DEEP)
	side.add_child(tray_title)
	var tray_wrap = CenterContainer.new()
	var tray = GridContainer.new()
	tray.columns = 2
	tray.add_theme_constant_override("h_separation", 6)
	tray.add_theme_constant_override("v_separation", 6)
	tray_wrap.add_child(tray)
	side.add_child(tray_wrap)
	for piece_data in board.get_piece_data_list():
		var piece_button = PlacementPiece.new()
		tray.add_child(piece_button)
		piece_button.setup(piece_data)
		piece_button.piece_pressed.connect(shell._on_placement_piece_pressed)
		piece_button.preview_requested.connect(shell._on_placement_piece_preview)
		piece_button.drag_started.connect(shell._on_placement_piece_drag_started)
		piece_button.drag_finished.connect(shell._on_placement_piece_drag_finished)
		var piece_id = str(piece_data.get("id", ""))
		piece_button.set_used(board.is_piece_used(piece_id))
		shell._placement_pieces.append(piece_button)
		shell._action_buttons.append(piece_button)

	var explanation = str(shell._task.get("explanation", "")).strip_edges()
	if not explanation.is_empty():
		shell._add_knowledge_button("Warum?", "Erklärung anzeigen")

	shell._confirm_button = shell._make_confirm_button()
	shell._confirm_button.custom_minimum_size = Vector2(160, 48)
	shell._confirm_button.text = "✓ Prüfen"
	var confirm_wrap = CenterContainer.new()
	confirm_wrap.add_child(shell._confirm_button)
	shell._action_buttons.append(shell._confirm_button)
	side.add_child(confirm_wrap)
	box.add_child(side)
	shell._add_centered(box)
	shell._on_placement_answer_changed(board.get_answer(), board.is_complete())


func _on_placement_piece_pressed(piece_id: String) -> void:
	if shell._input_locked or shell._placement_board == null:
		return
	SFXManager.play_click()
	shell._placement_board.select_piece(piece_id)


func _on_placement_piece_preview(label_text: String) -> void:
	if shell._input_locked:
		return
	var spoken = label_text.strip_edges()
	if not spoken.is_empty():
		TTSManager.speak(spoken, shell._choice_language())


func _on_placement_piece_drag_started(piece_id: String) -> void:
	if shell._placement_board != null:
		shell._placement_board.begin_drag(piece_id)


func _on_placement_piece_drag_finished(_piece_id: String) -> void:
	if shell._placement_board != null:
		shell._placement_board.clear_selection()


func _on_placement_selection_changed(piece_id: String) -> void:
	shell._placement_selected = piece_id
	for piece_button in shell._placement_pieces:
		if is_instance_valid(piece_button):
			piece_button.set_selected(piece_button.piece_id == piece_id)


func _on_placement_piece_used(piece_id: String) -> void:
	SFXManager.play_click()
	for piece_button in shell._placement_pieces:
		if is_instance_valid(piece_button) and piece_button.piece_id == piece_id:
			piece_button.set_used(true)
			piece_button.set_selected(false)


func _on_placement_piece_freed(piece_id: String) -> void:
	SFXManager.play_click()
	for piece_button in shell._placement_pieces:
		if is_instance_valid(piece_button) and piece_button.piece_id == piece_id:
			piece_button.set_used(false)


func _on_placement_answer_changed(answer: String, complete: bool) -> void:
	if shell._input_locked:
		return
	shell._selected_value = answer if complete else ""
	if shell._confirm_button != null and is_instance_valid(shell._confirm_button):
		shell._confirm_button.disabled = not complete


func _build_wimmel() -> void:
	shell._wimmel_game = shell.WIMMEL_GAME_SCENE.instantiate() as WimmelGame
	if shell._wimmel_game == null:
		shell._build_choice(shell._get_choices(), false)
		return
	shell.add_child(shell._wimmel_game)
	shell._wimmel_game.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shell._wimmel_game.z_index = 60
	shell._wimmel_game.completed.connect(shell._on_wimmel_completed)
	shell._wimmel_game.back_requested.connect(shell._on_wimmel_back_requested)
	shell._wimmel_game.setup(shell._task, false, 0, true, false)


func _on_wimmel_completed() -> void:
	shell.progress_tracker.mark(shell._current_index, true)
	if is_instance_valid(shell._wimmel_game):
		shell._wimmel_game.queue_free()
		shell._wimmel_game = null
	shell.wimmel_completed.emit()


func _on_wimmel_back_requested() -> void:
	shell._on_back_pressed()
