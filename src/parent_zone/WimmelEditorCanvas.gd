class_name WimmelEditorCanvas
extends Control

## Zeichenfläche für die Wimmel-Werkstatt: Bild anzeigen, Hotspots als
## Rechtecke aufziehen, auswählen, verschieben und am Eckgriff skalieren.

signal rect_drawn(rect_value: Rect2)
signal item_selected(index: int)
signal item_changed(index: int)

const HANDLE_SIZE := 18.0
const MIN_RECT_PIXELS := 10.0

var image_texture: Texture2D
var image_size := Vector2.ZERO
var items: Array[Dictionary] = []
var selected_index := -1
var tool := "draw"

var scale_value := 1.0
var offset := Vector2.ZERO
var min_scale := 1.0
var max_scale := 1.0

var _drag_mode := ""
var _drag_start_image := Vector2.ZERO
var _drag_start_screen := Vector2.ZERO
var _preview_rect := Rect2()
var _moving_original := Rect2()
var _dragging := false
var _panning := false
var _last_mouse := Vector2.ZERO


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resized.connect(_on_resized)


func set_image(texture: Texture2D, source_size: Vector2) -> void:
	image_texture = texture
	image_size = source_size
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		image_size = WimmelStore.get_texture_size(texture)
	_recalculate_zoom(true)
	queue_redraw()


func set_items(value: Array[Dictionary]) -> void:
	items = value.duplicate(true)
	if selected_index >= items.size():
		selected_index = -1
	queue_redraw()


func set_selected(index: int) -> void:
	selected_index = index
	queue_redraw()


func set_tool(value: String) -> void:
	tool = value if value in ["draw", "select", "pan"] else "draw"
	queue_redraw()


func get_zoom_percent() -> int:
	if min_scale <= 0.0:
		return 100
	return int(round((scale_value / min_scale) * 100.0))


func zoom_by(factor: float, focus: Vector2 = Vector2.INF) -> void:
	if image_texture == null:
		return
	var target := focus
	if target == Vector2.INF:
		target = size * 0.5
	var new_scale := clampf(scale_value * factor, min_scale, max_scale)
	if is_equal_approx(new_scale, scale_value):
		return
	offset = WimmelViewMath.zoom_offset(target, offset, scale_value, new_scale, image_size)
	scale_value = new_scale
	offset = WimmelViewMath.clamp_offset(offset, size, image_size, scale_value)
	queue_redraw()


func _on_resized() -> void:
	if image_texture == null or image_size.x <= 0.0 or image_size.y <= 0.0:
		return
	var old_min := min_scale
	min_scale = WimmelViewMath.fit_scale(size, image_size, 12.0)
	max_scale = min_scale * 4.0
	if scale_value <= old_min * 1.01:
		scale_value = min_scale
		offset = WimmelViewMath.centered_offset(size, image_size, scale_value)
	else:
		scale_value = clampf(scale_value, min_scale, max_scale)
		offset = WimmelViewMath.clamp_offset(offset, size, image_size, scale_value)
	queue_redraw()


func _recalculate_zoom(reset: bool) -> void:
	if image_texture == null or image_size.x <= 0.0 or image_size.y <= 0.0:
		return
	var old_min := min_scale
	min_scale = WimmelViewMath.fit_scale(size, image_size, 12.0)
	max_scale = min_scale * 4.0
	if reset or scale_value <= old_min * 1.01:
		scale_value = min_scale
		offset = WimmelViewMath.centered_offset(size, image_size, scale_value)
	else:
		scale_value = clampf(scale_value, min_scale, max_scale)
		offset = WimmelViewMath.clamp_offset(offset, size, image_size, scale_value)


func _draw() -> void:
	if image_texture == null:
		var font := get_theme_default_font()
		if font != null:
			draw_string(font, Vector2(18, 38), "Bild auswählen, um zu beginnen.", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#53656E"))
		return
	draw_texture_rect(image_texture, WimmelViewMath.image_rect(offset, image_size, scale_value), false)
	for index in items.size():
		var item := items[index]
		var screen_rect := WimmelViewMath.screen_rect_for_item(item, offset, image_size, scale_value)
		if screen_rect.size.x <= 0.0 or screen_rect.size.y <= 0.0:
			continue
		var selected := index == selected_index
		var is_target := bool(item.get("target", true))
		var fill := Color(0.05, 0.55, 0.60, 0.15 if is_target else 0.10)
		var border := FillTheme.TEAL_STRONG if is_target else Color("#7A878D")
		if selected:
			fill = Color(1.0, 0.82, 0.18, 0.20)
			border = FillTheme.ORANGE
		draw_rect(screen_rect, fill, true)
		draw_rect(screen_rect, border, false, 3.0 if selected else 2.0)
		var badge_rect := Rect2(screen_rect.position + Vector2(3, 3), Vector2(22, 18))
		draw_rect(badge_rect, FillTheme.TEAL_STRONG if is_target else Color("#6F7B80"), true)
		var font := get_theme_default_font()
		if font != null:
			draw_string(font, badge_rect.position + Vector2(6, 14), str(index + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)
			if selected:
				var label := str(item.get("label", ""))
				if label.is_empty():
					label = "Objekt %d" % (index + 1)
				var tag_size := Vector2(minf(240.0, 12.0 + label.length() * 7.0), 20.0)
				var tag_pos := screen_rect.position + Vector2(0, -22)
				if tag_pos.y < 2.0:
					tag_pos.y = screen_rect.position.y + 3.0
					tag_pos.x = screen_rect.position.x + 28.0
				draw_rect(Rect2(tag_pos, tag_size), Color(1.0, 0.97, 0.85, 0.96), true)
				draw_rect(Rect2(tag_pos, tag_size), FillTheme.ORANGE, false, 2.0)
				draw_string(font, tag_pos + Vector2(5, 15), label.substr(0, 30), HORIZONTAL_ALIGNMENT_LEFT, tag_size.x - 10.0, 12, FillTheme.TEAL_DEEP)
		if selected:
			var handle_pos := screen_rect.position + screen_rect.size - Vector2(HANDLE_SIZE * 0.5, HANDLE_SIZE * 0.5)
			draw_rect(Rect2(handle_pos, Vector2(HANDLE_SIZE, HANDLE_SIZE)), Color.WHITE, true)
			draw_rect(Rect2(handle_pos, Vector2(HANDLE_SIZE, HANDLE_SIZE)), FillTheme.ORANGE, false, 2.0)
	if _preview_rect.size.x > 0.0 and _preview_rect.size.y > 0.0:
		draw_rect(_preview_rect, Color(0.05, 0.55, 0.60, 0.18), true)
		draw_rect(_preview_rect, FillTheme.TEAL_STRONG, false, 2.0)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_WHEEL_UP and mouse.pressed:
			zoom_by(1.15, mouse.position)
			accept_event()
			return
		if mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse.pressed:
			zoom_by(1.0 / 1.15, mouse.position)
			accept_event()
			return
		if mouse.button_index == MOUSE_BUTTON_RIGHT or mouse.button_index == MOUSE_BUTTON_MIDDLE:
			_panning = mouse.pressed
			_last_mouse = mouse.position
			accept_event()
			return
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			grab_focus()
			_begin_left_drag(mouse.position)
		else:
			_finish_left_drag(mouse.position)
		accept_event()
		return
	if event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _panning:
			offset = WimmelViewMath.clamp_offset(offset + motion.relative, size, image_size, scale_value)
			queue_redraw()
			accept_event()
			return
		if _dragging:
			_update_left_drag(motion.position)
			accept_event()
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			grab_focus()
			_begin_left_drag(touch.position)
		else:
			_finish_left_drag(touch.position)
		accept_event()
		return
	if event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if _dragging:
			_update_left_drag(drag.position)
		accept_event()
		return
	if event is InputEventMagnifyGesture:
		var magnify := event as InputEventMagnifyGesture
		zoom_by(magnify.factor, magnify.position)
		accept_event()
		return
	if event is InputEventKey:
		_handle_key(event as InputEventKey)


func _handle_key(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	if event.keycode == KEY_DELETE or event.keycode == KEY_BACKSPACE:
		if selected_index >= 0 and selected_index < items.size():
			items.remove_at(selected_index)
			selected_index = -1
			queue_redraw()
			item_changed.emit(-1)
			accept_event()
		return
	var step := 0.003 if event.shift_pressed else 0.0015
	if event.is_action_pressed("ui_left"):
		_nudge_selected(Vector2(-step, 0))
	elif event.is_action_pressed("ui_right"):
		_nudge_selected(Vector2(step, 0))
	elif event.is_action_pressed("ui_up"):
		_nudge_selected(Vector2(0, -step))
	elif event.is_action_pressed("ui_down"):
		_nudge_selected(Vector2(0, step))
	else:
		return
	accept_event()


func _nudge_selected(delta: Vector2) -> void:
	if selected_index < 0 or selected_index >= items.size():
		return
	var item := items[selected_index]
	var hitbox: Variant = item.get("hitbox", {})
	if not (hitbox is Dictionary):
		return
	var box := hitbox as Dictionary
	var rect_value: Variant = box.get("rect", [])
	if not (rect_value is Array) or (rect_value as Array).size() < 4:
		return
	var x := clampf(float(rect_value[0]) + delta.x, 0.0, 1.0 - float(rect_value[2]))
	var y := clampf(float(rect_value[1]) + delta.y, 0.0, 1.0 - float(rect_value[3]))
	box["rect"] = [x, y, float(rect_value[2]), float(rect_value[3])]
	item["hitbox"] = box
	items[selected_index] = item
	queue_redraw()
	item_changed.emit(selected_index)


func _begin_left_drag(screen_pos: Vector2) -> void:
	if image_texture == null:
		return
	if tool == "pan":
		_panning = true
		_last_mouse = screen_pos
		return
	_drag_start_screen = screen_pos
	_drag_start_image = WimmelViewMath.screen_to_image(screen_pos, offset, scale_value)
	if tool == "draw":
		_dragging = true
		_drag_mode = "draw"
		_preview_rect = Rect2()
		return
	_drag_mode = "select"
	var hit_index := _item_index_at(_drag_start_image)
	if hit_index < 0:
		selected_index = -1
		item_selected.emit(-1)
		_dragging = true
		return
	selected_index = hit_index
	item_selected.emit(hit_index)
	var item := items[hit_index]
	var screen_rect := WimmelViewMath.screen_rect_for_item(item, offset, image_size, scale_value)
	var handle_rect := Rect2(screen_rect.position + screen_rect.size - Vector2(HANDLE_SIZE, HANDLE_SIZE), Vector2(HANDLE_SIZE, HANDLE_SIZE))
	if handle_rect.has_point(screen_pos):
		_drag_mode = "resize"
	else:
		_drag_mode = "move"
		var box: Dictionary = item.get("hitbox", {}) as Dictionary
		var rect_value: Array = box.get("rect", [0, 0, 0.1, 0.1]) as Array
		_moving_original = Rect2(float(rect_value[0]), float(rect_value[1]), float(rect_value[2]), float(rect_value[3]))
	_dragging = true
	queue_redraw()


func _update_left_drag(screen_pos: Vector2) -> void:
	if not _dragging:
		return
	var image_pos := WimmelViewMath.screen_to_image(screen_pos, offset, scale_value)
	if tool == "draw" or _drag_mode == "draw":
		var start := _drag_start_image
		var rect_value := Rect2(
			Vector2(minf(start.x, image_pos.x), minf(start.y, image_pos.y)),
			Vector2(absf(image_pos.x - start.x), absf(image_pos.y - start.y))
		)
		_preview_rect = Rect2(offset + rect_value.position * scale_value, rect_value.size * scale_value)
		queue_redraw()
		return
	if selected_index < 0 or selected_index >= items.size():
		return
	var item := items[selected_index]
	var box: Dictionary = item.get("hitbox", {}) as Dictionary
	var rect_value: Array = box.get("rect", [0, 0, 0.1, 0.1]) as Array
	if _drag_mode == "move":
		var delta := (image_pos - _drag_start_image) / image_size
		var x := clampf(_moving_original.position.x + delta.x, 0.0, 1.0 - _moving_original.size.x)
		var y := clampf(_moving_original.position.y + delta.y, 0.0, 1.0 - _moving_original.size.y)
		box["rect"] = [x, y, _moving_original.size.x, _moving_original.size.y]
	elif _drag_mode == "resize":
		var x := float(rect_value[0])
		var y := float(rect_value[1])
		var new_width := clampf(float(rect_value[2]) + (image_pos.x - _drag_start_image.x) / image_size.x, 0.012, 1.0 - x)
		var new_height := clampf(float(rect_value[3]) + (image_pos.y - _drag_start_image.y) / image_size.y, 0.012, 1.0 - y)
		box["rect"] = [x, y, new_width, new_height]
		_drag_start_image = image_pos
	item["hitbox"] = box
	items[selected_index] = item
	queue_redraw()


func _finish_left_drag(screen_pos: Vector2) -> void:
	if _panning:
		_panning = false
		return
	if not _dragging:
		return
	_dragging = false
	if tool == "draw" or _drag_mode == "draw":
		var image_pos := WimmelViewMath.screen_to_image(screen_pos, offset, scale_value)
		var pixel_rect := Rect2(
			Vector2(minf(_drag_start_image.x, image_pos.x), minf(_drag_start_image.y, image_pos.y)),
			Vector2(absf(image_pos.x - _drag_start_image.x), absf(image_pos.y - _drag_start_image.y))
		)
		_preview_rect = Rect2()
		queue_redraw()
		if pixel_rect.size.x < MIN_RECT_PIXELS or pixel_rect.size.y < MIN_RECT_PIXELS:
			return
		if image_size.x <= 0.0 or image_size.y <= 0.0:
			return
		var normalized := Rect2(
			pixel_rect.position / image_size,
			pixel_rect.size / image_size
		)
		rect_drawn.emit(normalized)
		return
	if _drag_mode in ["move", "resize"] and selected_index >= 0:
		item_changed.emit(selected_index)
	_drag_mode = ""


func _item_index_at(image_pos: Vector2) -> int:
	for index in range(items.size() - 1, -1, -1):
		var item := items[index]
		var hitbox: Variant = item.get("hitbox", {})
		if not (hitbox is Dictionary):
			continue
		var rect_value: Variant = (hitbox as Dictionary).get("rect", [])
		if not (rect_value is Array) or (rect_value as Array).size() < 4:
			continue
		var rect_pixels := WimmelViewMath.normalized_rect_to_pixels(rect_value as Array, image_size)
		if rect_pixels.has_point(image_pos):
			return index
	return -1
