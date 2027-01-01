class_name PlacementBoard
extends Control

signal answer_changed(answer: String, complete: bool)
signal selection_changed(piece_id: String)
signal piece_used(piece_id: String)
signal piece_freed(piece_id: String)

const MIN_HIT_SIZE := 56.0
const DEFAULT_BASE_COLOR := Color("#EAF7F9")

var _pieces: Dictionary = {}
var _pieces_order: Array[String] = []
var _pieces_by_value: Dictionary = {}
var _slots: Array[PlacementSlot] = []
var _slot_by_id: Dictionary = {}
var _slot_rects: Dictionary = {}
var _slot_expected: Dictionary = {}
var _placed: Dictionary = {}
var _selected_piece := ""
var _enabled := true
var _interactive := true
var _show_ghosts := true
var _expected_answer := ""
var _background: Texture2D
var _base_color := DEFAULT_BASE_COLOR


func _ready() -> void:
	clip_contents = true
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout_slots)
	queue_redraw()


func setup(task: Dictionary, interactive: bool = true) -> void:
	_clear_board()
	_interactive = interactive
	_show_ghosts = bool(task.get("show_ghosts", true))
	var color_text := str(task.get("board_color", "")).strip_edges()
	if not color_text.is_empty():
		_base_color = Color.from_string(color_text, DEFAULT_BASE_COLOR)
	else:
		_base_color = DEFAULT_BASE_COLOR
	var board_image_path := str(task.get("board_image", "")).strip_edges()
	_background = _load_texture(board_image_path)

	var raw_pieces: Variant = task.get("pieces", [])
	if raw_pieces is Array:
		for raw_piece in raw_pieces:
			if not (raw_piece is Dictionary):
				continue
			var piece := raw_piece as Dictionary
			var piece_id := str(piece.get("id", "")).strip_edges()
			if piece_id.is_empty() or _pieces.has(piece_id):
				continue
			var image_path := str(piece.get("image", "")).strip_edges()
			var texture := _load_texture(image_path)
			var piece_value := str(piece.get("value", piece_id)).strip_edges()
			if piece_value.is_empty():
				piece_value = piece_id
			_pieces[piece_id] = {
				"id": piece_id,
				"value": piece_value,
				"label": str(piece.get("label", piece_id)),
				"image_path": image_path,
				"image": texture
			}
			_pieces_order.append(piece_id)
			if not _pieces_by_value.has(piece_value):
				_pieces_by_value[piece_value] = []
			(_pieces_by_value[piece_value] as Array).append(piece_id)

	var raw_slots: Variant = task.get("slots", [])
	if raw_slots is Array:
		for raw_slot in raw_slots:
			if not (raw_slot is Dictionary):
				continue
			var slot_data := raw_slot as Dictionary
			var slot_id := str(slot_data.get("id", "")).strip_edges()
			var expected_value := str(slot_data.get("piece", "")).strip_edges()
			if slot_id.is_empty() or expected_value.is_empty() or _slot_by_id.has(slot_id):
				continue
			if not _pieces_by_value.has(expected_value):
				continue
			var rect_value: Variant = slot_data.get("rect", [])
			if not (rect_value is Array) or (rect_value as Array).size() != 4:
				continue
			var rect_array := rect_value as Array
			var rect := Rect2(
				float(rect_array[0]),
				float(rect_array[1]),
				float(rect_array[2]),
				float(rect_array[3])
			)
			if rect.size.x <= 0.0 or rect.size.y <= 0.0:
				continue
			var ghost_id := _first_piece_id_for_value(expected_value)
			var ghost_data := _pieces.get(ghost_id, {}) as Dictionary
			var slot := PlacementSlot.new()
			slot.name = "Slot_%s" % slot_id.validate_node_name()
			slot.configure(
				slot_id,
				expected_value,
				str(slot_data.get("label", ghost_data.get("label", slot_id))),
				ghost_data.get("image", null) as Texture2D,
				_show_ghosts
			)
			slot.slot_pressed.connect(_on_slot_pressed)
			slot.piece_dropped.connect(_on_slot_dropped)
			add_child(slot)
			_slots.append(slot)
			_slot_by_id[slot_id] = slot
			_slot_rects[slot_id] = rect
			_slot_expected[slot_id] = expected_value

	_build_expected_answer()
	var prefilled: Variant = task.get("prefilled", [])
	if prefilled is Array:
		for raw_slot_id in prefilled:
			var slot_id := str(raw_slot_id).strip_edges()
			if not _slot_by_id.has(slot_id):
				continue
			var expected_value := str(_slot_expected.get(slot_id, ""))
			if expected_value.is_empty():
				continue
			var piece_id := _first_unused_piece_for_value(expected_value)
			if piece_id.is_empty():
				continue
			var slot := _slot_by_id[slot_id] as PlacementSlot
			var piece_data := _pieces.get(piece_id, {}) as Dictionary
			if slot.place_piece(piece_id, piece_data.get("image", null) as Texture2D):
				_placed[slot_id] = piece_id

	if is_node_ready():
		_layout_slots()
		set_enabled_state(interactive)
		_emit_answer()
	else:
		call_deferred("_finish_setup", interactive)


func _finish_setup(interactive: bool) -> void:
	if not is_inside_tree():
		return
	_layout_slots()
	set_enabled_state(interactive)
	_emit_answer()


func get_piece_data_list() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for piece_id in _pieces_order:
		result.append((_pieces[piece_id] as Dictionary).duplicate(true))
	return result


func get_slot_count() -> int:
	return _slots.size()


func get_piece_count() -> int:
	return _pieces_order.size()


func get_expected_answer() -> String:
	return _expected_answer


func get_answer() -> String:
	if not is_complete():
		return ""
	var parts: Array[String] = []
	var keys: Array[String] = []
	for slot_id in _placed.keys():
		keys.append(str(slot_id))
	keys.sort()
	for slot_id in keys:
		var placed_id := str(_placed[slot_id])
		var placed_value := str((_pieces.get(placed_id, {}) as Dictionary).get("value", placed_id))
		parts.append("%s:%s" % [slot_id, placed_value])
	return "|".join(parts)


func is_complete() -> bool:
	if _slots.is_empty() or _placed.size() != _slots.size():
		return false
	for slot in _slots:
		if not slot.is_occupied():
			return false
	return true


func is_piece_used(piece_id: String) -> bool:
	for slot_id in _placed.keys():
		if str(_placed[slot_id]) == piece_id:
			return true
	return false


func get_selected_piece() -> String:
	return _selected_piece


func select_piece(piece_id: String) -> void:
	if not _enabled or not _interactive:
		return
	if not _pieces.has(piece_id) or is_piece_used(piece_id):
		_selected_piece = ""
	else:
		_selected_piece = "" if _selected_piece == piece_id else piece_id
	_update_slot_selection()
	selection_changed.emit(_selected_piece)


func clear_selection() -> void:
	if _selected_piece.is_empty():
		return
	_selected_piece = ""
	_update_slot_selection()
	selection_changed.emit("")


func begin_drag(piece_id: String) -> void:
	if not _enabled or not _interactive:
		return
	if not _pieces.has(piece_id) or is_piece_used(piece_id):
		return
	_selected_piece = piece_id
	_update_slot_selection()
	selection_changed.emit(_selected_piece)


func set_enabled_state(enabled: bool) -> void:
	_enabled = enabled and _interactive
	_selected_piece = ""
	for slot in _slots:
		slot.set_enabled_state(_enabled)
	_update_slot_selection()
	selection_changed.emit("")


func show_solution() -> void:
	_enabled = false
	_selected_piece = ""
	for slot in _slots:
		var slot_id := slot.slot_id
		if slot.is_occupied():
			continue
		var expected_value := str(_slot_expected.get(slot_id, ""))
		if expected_value.is_empty():
			continue
		var piece_id := _first_unused_piece_for_value(expected_value)
		if piece_id.is_empty():
			continue
		var piece_data := _pieces.get(piece_id, {}) as Dictionary
		if slot.place_piece(piece_id, piece_data.get("image", null) as Texture2D):
			_placed[slot_id] = piece_id
	for slot in _slots:
		slot.set_enabled_state(false)
	_update_slot_selection()
	_emit_answer()


func _place_in_slot(slot_id: String, piece_id: String) -> bool:
	if not _enabled or not _interactive:
		return false
	if not _slot_by_id.has(slot_id) or not _pieces.has(piece_id):
		return false
	var slot := _slot_by_id[slot_id] as PlacementSlot
	if slot.is_occupied():
		return false
	if is_piece_used(piece_id):
		return false
	var piece_data := _pieces[piece_id] as Dictionary
	var expected_value := str(_slot_expected.get(slot_id, ""))
	var piece_value := str(piece_data.get("value", piece_id))
	if piece_value != expected_value:
		return false
	if not slot.place_piece(piece_id, piece_data.get("image", null) as Texture2D):
		return false
	_placed[slot_id] = piece_id
	if _selected_piece == piece_id:
		_selected_piece = ""
	_update_slot_selection()
	piece_used.emit(piece_id)
	selection_changed.emit("")
	_emit_answer()
	return true


func _on_slot_pressed(slot_id: String) -> void:
	if not _enabled or not _interactive:
		return
	if not _slot_by_id.has(slot_id):
		return
	var slot := _slot_by_id[slot_id] as PlacementSlot
	if slot.is_occupied():
		var piece_id := slot.get_piece_id()
		slot.clear_piece()
		_placed.erase(slot_id)
		_selected_piece = ""
		_update_slot_selection()
		piece_freed.emit(piece_id)
		selection_changed.emit("")
		_emit_answer()
		return
	if _selected_piece.is_empty():
		return
	_place_in_slot(slot_id, _selected_piece)


func _on_slot_dropped(slot_id: String, piece_id: String) -> void:
	_place_in_slot(slot_id, piece_id)


func _update_slot_selection() -> void:
	var selected_value := ""
	if not _selected_piece.is_empty():
		selected_value = get_piece_value(_selected_piece)
	var has_selection := not selected_value.is_empty()
	for slot in _slots:
		var slot_id := slot.slot_id
		var matches := has_selection \
			and str(_slot_expected.get(slot_id, "")) == selected_value \
			and not slot.is_occupied()
		slot.set_selected_piece(_selected_piece)
		slot.set_target_state(has_selection, matches)


func get_available_piece_id_for_slot(slot_id: String) -> String:
	if not _slot_expected.has(slot_id):
		return ""
	return _first_unused_piece_for_value(str(_slot_expected[slot_id]))


func get_placed_piece_id(slot_id: String) -> String:
	return str(_placed.get(slot_id, ""))


func get_piece_value(piece_id: String) -> String:
	if not _pieces.has(piece_id):
		return ""
	return str((_pieces[piece_id] as Dictionary).get("value", piece_id))


func _first_piece_id_for_value(value: String) -> String:
	var ids: Variant = _pieces_by_value.get(value, [])
	if ids is Array and not (ids as Array).is_empty():
		return str((ids as Array)[0])
	return ""


func _first_unused_piece_for_value(value: String) -> String:
	var ids: Variant = _pieces_by_value.get(value, [])
	if ids is Array:
		for raw_id in (ids as Array):
			var piece_id := str(raw_id)
			if not is_piece_used(piece_id):
				return piece_id
	return ""


func _build_expected_answer() -> void:
	var parts: Array[String] = []
	var slot_ids: Array[String] = []
	for slot_id in _slot_expected.keys():
		slot_ids.append(str(slot_id))
	slot_ids.sort()
	for slot_id in slot_ids:
		parts.append("%s:%s" % [slot_id, str(_slot_expected[slot_id])])
	_expected_answer = "|".join(parts)


func _emit_answer() -> void:
	answer_changed.emit(get_answer(), is_complete())


func _layout_slots() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	for slot in _slots:
		if not is_instance_valid(slot):
			continue
		var slot_id := slot.slot_id
		if not _slot_rects.has(slot_id):
			continue
		var rect: Rect2 = _slot_rects[slot_id]
		var visual_size := Vector2(
			maxf(8.0, rect.size.x * size.x),
			maxf(8.0, rect.size.y * size.y)
		)
		var hit_size := Vector2(
			maxf(visual_size.x, MIN_HIT_SIZE),
			maxf(visual_size.y, MIN_HIT_SIZE)
		)
		var center := Vector2(
			(rect.position.x + rect.size.x * 0.5) * size.x,
			(rect.position.y + rect.size.y * 0.5) * size.y
		)
		var position := center - hit_size * 0.5
		position.x = clampf(position.x, 0.0, maxf(0.0, size.x - hit_size.x))
		position.y = clampf(position.y, 0.0, maxf(0.0, size.y - hit_size.y))
		slot.position = position
		slot.size = hit_size
		slot.set_visual_size(visual_size)
	queue_redraw()


func _clear_board() -> void:
	_pieces.clear()
	_pieces_order.clear()
	_pieces_by_value.clear()
	_slots.clear()
	_slot_by_id.clear()
	_slot_rects.clear()
	_slot_expected.clear()
	_placed.clear()
	_selected_piece = ""
	_expected_answer = ""
	for child in get_children():
		remove_child(child)
		child.queue_free()


func _load_texture(path: String) -> Texture2D:
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var resource := load(path)
	return resource as Texture2D


func _draw() -> void:
	var style := FillTheme.rounded_style(_base_color, 24, 0, 0)
	draw_style_box(style, Rect2(Vector2.ZERO, size))
	if _background != null:
		draw_texture_rect(_background, Rect2(Vector2.ZERO, size), false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_layout_slots()
