class_name PlacementSlot
extends Control

signal slot_pressed(slot_id: String)
signal piece_dropped(slot_id: String, piece_id: String)

const OUTLINE_COLOR := Color("#2A8C99")
const OUTLINE_SELECTED := Color("#E0A800")
const FILL_COLOR := Color(1.0, 1.0, 1.0, 0.36)
const GHOST_TINT := Color(0.10, 0.42, 0.46, 0.17)

var slot_id := ""
var expected_piece := ""
var slot_label := ""

var _visual_size := Vector2.ZERO
var _visual_rect := Rect2()
var _ghost: TextureRect
var _piece: TextureRect
var _ghost_texture: Texture2D
var _piece_texture: Texture2D
var _occupied := false
var _placed_piece := ""
var _enabled := true
var _selected_piece := ""
var _has_selection := false
var _is_match := false
var _hovered := false
var _show_ghost := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	_ghost = TextureRect.new()
	_ghost.texture = _ghost_texture
	_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost.modulate = GHOST_TINT
	_ghost.visible = false
	add_child(_ghost)

	_piece = TextureRect.new()
	_piece.texture = _piece_texture
	_piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_piece.visible = _occupied
	add_child(_piece)

	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_update_layout()


func configure(
	id: String,
	expected: String,
	label_text: String,
	ghost_texture: Texture2D,
	show_ghost: bool
) -> void:
	slot_id = id
	expected_piece = expected
	slot_label = label_text
	_show_ghost = show_ghost
	_ghost_texture = ghost_texture
	if is_instance_valid(_ghost):
		_ghost.texture = _ghost_texture
	_refresh_accessible_name()
	_update_layout()


func set_visual_size(value: Vector2) -> void:
	_visual_size = Vector2(maxf(value.x, 8.0), maxf(value.y, 8.0))
	_update_layout()


func place_piece(piece_id: String, texture: Texture2D) -> bool:
	if _occupied:
		return false
	_occupied = true
	_placed_piece = piece_id
	_piece_texture = texture
	if is_instance_valid(_piece):
		_piece.texture = _piece_texture
		_piece.visible = true
	if is_instance_valid(_ghost):
		_ghost.visible = false
	_refresh_accessible_name()
	_update_layout()
	return true


func clear_piece() -> void:
	_occupied = false
	_placed_piece = ""
	_piece_texture = null
	if is_instance_valid(_piece):
		_piece.texture = null
		_piece.visible = false
	_refresh_accessible_name()
	_update_layout()


func is_occupied() -> bool:
	return _occupied


func get_piece_id() -> String:
	return _placed_piece


func set_enabled_state(enabled: bool) -> void:
	_enabled = enabled
	_hovered = false
	_apply_interaction_state()


func set_target_state(has_selection: bool, is_match: bool) -> void:
	_has_selection = has_selection
	_is_match = is_match
	_apply_interaction_state()
	queue_redraw()


func _apply_interaction_state() -> void:
	var active := _enabled and (not _has_selection or _is_match)
	mouse_filter = Control.MOUSE_FILTER_STOP if active else Control.MOUSE_FILTER_IGNORE
	if not _enabled:
		modulate = Color(1, 1, 1, 0.72)
	elif _has_selection and not _is_match:
		modulate = Color(1, 1, 1, 0.38)
	else:
		modulate = Color.WHITE
	_update_layout()
	queue_redraw()


func set_selected_piece(piece_id: String) -> void:
	_selected_piece = piece_id
	queue_redraw()


func _update_layout() -> void:
	if is_instance_valid(_ghost):
		_visual_rect = Rect2((size - _visual_size) * 0.5, _visual_size)
		_ghost.position = _visual_rect.position
		_ghost.size = _visual_rect.size
		if _ghost.texture != null:
			_ghost.visible = _show_ghost and not _occupied and _enabled
	if is_instance_valid(_piece):
		_piece.position = _visual_rect.position
		_piece.size = _visual_rect.size
	queue_redraw()


func _refresh_accessible_name() -> void:
	var label_text := slot_label if not slot_label.is_empty() else "Feld"
	if _occupied:
		accessibility_name = "%s, belegt" % label_text
		tooltip_text = "%s – antippen, um das Teil zurückzulegen." % label_text
	else:
		accessibility_name = "%s, leer" % label_text
		tooltip_text = "%s – hierhin ziehen." % label_text


func _draw() -> void:
	if _visual_size.x <= 0.0 or _visual_size.y <= 0.0:
		return
	var rect := _visual_rect.grow(1.0)
	var highlighted := _hovered or (_has_selection and _is_match)
	var color := OUTLINE_SELECTED if highlighted and not _occupied else OUTLINE_COLOR
	var fill_alpha := FILL_COLOR
	if _hovered and _enabled:
		fill_alpha = Color(1.0, 0.96, 0.68, 0.52)
	elif _has_selection and _is_match:
		fill_alpha = Color(1.0, 0.96, 0.68, 0.30)
	draw_rect(rect, fill_alpha, true)
	var width := 3.0 if _occupied else 2.5
	if not _occupied:
		# A dashed frame makes empty target spots easy to recognise.
		draw_dashed_line(rect.position, Vector2(rect.end.x, rect.position.y), color, width, 7.0)
		draw_dashed_line(Vector2(rect.end.x, rect.position.y), rect.end, color, width, 7.0)
		draw_dashed_line(rect.end, Vector2(rect.position.x, rect.end.y), color, width, 7.0)
		draw_dashed_line(Vector2(rect.position.x, rect.end.y), rect.position, color, width, 7.0)
	else:
		# A subtle frame keeps the target visible without boxing in the finished picture.
		draw_rect(rect, Color(color.r, color.g, color.b, 0.28), false, 1.5)
	if not _occupied and _visual_size.x < 54.0 and _visual_size.y < 54.0 and (not _has_selection or _is_match):
		# Very small targets (nose, headlight, ...) get a friendly plus sign.
		var center := rect.get_center()
		var arm := 7.0
		draw_line(center - Vector2(arm, 0), center + Vector2(arm, 0), Color(1, 1, 1, 0.78), 3.0)
		draw_line(center - Vector2(0, arm), center + Vector2(0, arm), Color(1, 1, 1, 0.78), 3.0)


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if not _enabled or _occupied:
		return false
	if not (data is Dictionary) or not (data as Dictionary).has("placement_piece"):
		return false
	var payload := data as Dictionary
	var value := str(payload.get("placement_value", ""))
	return expected_piece.is_empty() or value == expected_piece


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if not _enabled or _occupied:
		return
	var payload := data as Dictionary
	var piece_id := str(payload.get("placement_piece", "")).strip_edges()
	if piece_id.is_empty():
		return
	piece_dropped.emit(slot_id, piece_id)


func _gui_input(event: InputEvent) -> void:
	if not _enabled:
		return
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed:
			slot_pressed.emit(slot_id)
			accept_event()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			slot_pressed.emit(slot_id)
			accept_event()


func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()


func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_layout()
