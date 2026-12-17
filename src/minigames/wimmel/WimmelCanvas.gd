class_name WimmelCanvas
extends Control

## Zoombare, verschiebbare Bildfläche mit normalisierten Hotspots.
## Zeichnet das Szenenbild, gefundene Objekte, Hinweise und ein
## Tastatur-Fadenkreuz.

signal item_tapped(item_id: String)
signal empty_tapped()
signal zoom_changed(percent: int)

const TAP_SLOP := 12.0
const TAP_PADDING := 14.0
const MIN_ZOOM_FACTOR := 1.0
const MAX_ZOOM_FACTOR := 3.0

var image_texture: Texture2D
var image_size := Vector2.ZERO
var items: Array[Dictionary] = []
var found_ids: Dictionary = {}

var scale_value := 1.0
var offset := Vector2.ZERO
var min_scale := 1.0
var max_scale := 1.0

var _blocked := false
var _drag_active := false
var _drag_distance := 0.0
var _drag_start := Vector2.ZERO
var _last_pos := Vector2.ZERO
var _pan_active := false
var _primary_touch := -1
var _touches: Dictionary = {}
var _pinch_active := false
var _pinch_distance := 0.0
var _pinch_scale := 1.0

var _hint_rect := Rect2()
var _hint_until := 0
var _hint_timer: Timer

var _reticle_image := Vector2(0.5, 0.5)
var _reticle_visible := false


func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_hint_timer = Timer.new()
	_hint_timer.one_shot = true
	_hint_timer.timeout.connect(_clear_hint)
	add_child(_hint_timer)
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
	queue_redraw()


func set_found(value: Dictionary) -> void:
	found_ids = value.duplicate(true)
	queue_redraw()


func set_blocked(value: bool) -> void:
	_blocked = value
	mouse_filter = Control.MOUSE_FILTER_IGNORE if value else Control.MOUSE_FILTER_STOP
	if value:
		_drag_active = false
		_pan_active = false
		_pinch_active = false
		_touches.clear()


func show_hint(rect_value: Rect2, seconds: float = 2.5) -> void:
	_hint_rect = rect_value
	_hint_until = Time.get_ticks_msec() + int(seconds * 1000.0)
	_hint_timer.start(seconds)
	queue_redraw()


func zoom_by(factor: float, focus: Vector2 = Vector2.INF) -> void:
	if image_texture == null or _blocked:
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
	_reticle_image = WimmelViewMath.screen_to_image(target, offset, scale_value)
	_reticle_image.x = clampf(_reticle_image.x, 0.0, image_size.x if image_size.x > 0.0 else 1.0)
	_reticle_image.y = clampf(_reticle_image.y, 0.0, image_size.y if image_size.y > 0.0 else 1.0)
	zoom_changed.emit(get_zoom_percent())
	queue_redraw()


func get_zoom_percent() -> int:
	if min_scale <= 0.0:
		return 100
	return int(round((scale_value / min_scale) * 100.0))


func _on_resized() -> void:
	_recalculate_zoom(false)
	queue_redraw()


func _recalculate_zoom(reset: bool) -> void:
	if image_texture == null or image_size.x <= 0.0 or image_size.y <= 0.0:
		return
	var old_min := min_scale
	min_scale = WimmelViewMath.fit_scale(size, image_size, 10.0)
	max_scale = min_scale * MAX_ZOOM_FACTOR
	if reset or scale_value <= old_min * 1.01:
		scale_value = min_scale
		offset = WimmelViewMath.centered_offset(size, image_size, scale_value)
	else:
		scale_value = clampf(scale_value, min_scale, max_scale)
		offset = WimmelViewMath.clamp_offset(offset, size, image_size, scale_value)
	zoom_changed.emit(get_zoom_percent())


func _draw() -> void:
	if image_texture == null or image_size.x <= 0.0 or image_size.y <= 0.0:
		return
	var draw_rect_value := WimmelViewMath.image_rect(offset, image_size, scale_value)
	draw_texture_rect(image_texture, draw_rect_value, false)
	_draw_hint()
	_draw_found()
	if _reticle_visible and has_focus():
		_draw_reticle()


func _draw_hint() -> void:
	if Time.get_ticks_msec() >= _hint_until or _hint_rect.size.x <= 0.0 or _hint_rect.size.y <= 0.0:
		return
	var screen_rect := Rect2(
		offset + _hint_rect.position * scale_value,
		_hint_rect.size * scale_value
	).grow(8.0)
	draw_rect(screen_rect, Color(1.0, 0.82, 0.18, 0.20), true)
	draw_rect(screen_rect, Color(1.0, 0.68, 0.05, 0.85), false, 3.0)


func _draw_found() -> void:
	for item in items:
		var item_id := str(item.get("id", ""))
		if item_id.is_empty() or not found_ids.has(item_id):
			continue
		var screen_rect := WimmelViewMath.screen_rect_for_item(item, offset, image_size, scale_value)
		if screen_rect.size.x <= 0.0 or screen_rect.size.y <= 0.0:
			continue
		var visual := screen_rect.grow(2.0)
		draw_rect(visual, Color(0.05, 0.55, 0.60, 0.12), true)
		draw_rect(visual, Color(0.04, 0.42, 0.47, 0.88), false, 3.0)
		var badge_center := Vector2(visual.position.x + 14.0, visual.position.y + 14.0)
		draw_circle(badge_center, 13.0, Color(0.05, 0.55, 0.60, 0.95))
		draw_line(badge_center + Vector2(-6, 0), badge_center + Vector2(-1, 5), Color.WHITE, 3.0, true)
		draw_line(badge_center + Vector2(-1, 5), badge_center + Vector2(7, -5), Color.WHITE, 3.0, true)


func _draw_reticle() -> void:
	var pos := offset + _reticle_image * scale_value
	var color := Color(0.04, 0.30, 0.34, 0.92)
	draw_circle(pos, 14.0, Color(1.0, 1.0, 1.0, 0.35))
	draw_arc(pos, 14.0, 0.0, TAU, 32, color, 2.0, true)
	draw_line(pos + Vector2(-20, 0), pos + Vector2(-8, 0), color, 2.0, true)
	draw_line(pos + Vector2(8, 0), pos + Vector2(20, 0), color, 2.0, true)
	draw_line(pos + Vector2(0, -20), pos + Vector2(0, -8), color, 2.0, true)
	draw_line(pos + Vector2(0, 8), pos + Vector2(0, 20), color, 2.0, true)


func _gui_input(event: InputEvent) -> void:
	if _blocked:
		return
	if event is InputEventMouseButton:
		_handle_mouse_button(event as InputEventMouseButton)
		return
	if event is InputEventMouseMotion:
		_handle_mouse_motion(event as InputEventMouseMotion)
		return
	if event is InputEventScreenTouch:
		_handle_screen_touch(event as InputEventScreenTouch)
		return
	if event is InputEventScreenDrag:
		_handle_screen_drag(event as InputEventScreenDrag)
		return
	if event is InputEventMagnifyGesture:
		var magnify := event as InputEventMagnifyGesture
		zoom_by(magnify.factor, magnify.position)
		accept_event()
		return
	if event is InputEventPanGesture:
		var pan := event as InputEventPanGesture
		offset = WimmelViewMath.clamp_offset(offset - pan.delta, size, image_size, scale_value)
		queue_redraw()
		accept_event()
		return
	if event is InputEventKey:
		_handle_key(event as InputEventKey)


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
		zoom_by(1.15, event.position)
		accept_event()
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
		zoom_by(1.0 / 1.15, event.position)
		accept_event()
		return
	if event.button_index == MOUSE_BUTTON_RIGHT or event.button_index == MOUSE_BUTTON_MIDDLE:
		_pan_active = event.pressed
		if event.pressed:
			_last_pos = event.position
		accept_event()
		return
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		grab_focus()
		_reticle_visible = true
		if event.double_click:
			var target := min_scale * 1.8
			if scale_value > min_scale * 1.35:
				target = min_scale
			var factor := target / scale_value
			zoom_by(factor, event.position)
			accept_event()
			return
		_drag_active = true
		_drag_distance = 0.0
		_drag_start = event.position
		_last_pos = event.position
	else:
		if _drag_active and _drag_distance < TAP_SLOP:
			_tap_at(event.position)
		_drag_active = false
	accept_event()


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if _pan_active:
		offset = WimmelViewMath.clamp_offset(offset + event.relative, size, image_size, scale_value)
		queue_redraw()
		accept_event()
		return
	if _drag_active:
		_drag_distance += event.relative.length()
		offset = WimmelViewMath.clamp_offset(offset + event.relative, size, image_size, scale_value)
		queue_redraw()
		accept_event()


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		grab_focus()
		_reticle_visible = true
		_touches[event.index] = event.position
		if _touches.size() == 1:
			_primary_touch = event.index
			_drag_active = true
			_drag_distance = 0.0
			_drag_start = event.position
			_last_pos = event.position
		elif _touches.size() == 2:
			_pinch_active = true
			_drag_active = false
			var points := _touch_points()
			if points.size() >= 2:
				_pinch_distance = points[0].distance_to(points[1])
				_pinch_scale = scale_value
		accept_event()
		return
	_touches.erase(event.index)
	var was_primary := event.index == _primary_touch
	if was_primary:
		_primary_touch = -1
	if _pinch_active:
		if _touches.size() < 2:
			_pinch_active = false
		return
	if _drag_active and was_primary:
		if _drag_distance < TAP_SLOP:
			_tap_at(event.position)
		_drag_active = false
	accept_event()


func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	_touches[event.index] = event.position
	if _pinch_active and _touches.size() >= 2:
		var points := _touch_points()
		if points.size() >= 2:
			var distance := points[0].distance_to(points[1])
			if _pinch_distance > 0.0:
				var target := clampf(_pinch_scale * (distance / _pinch_distance), min_scale, max_scale)
				var center := (points[0] + points[1]) * 0.5
				offset = WimmelViewMath.zoom_offset(center, offset, scale_value, target, image_size)
				scale_value = target
				offset = WimmelViewMath.clamp_offset(offset, size, image_size, scale_value)
				zoom_changed.emit(get_zoom_percent())
				queue_redraw()
		accept_event()
		return
	if _drag_active:
		_drag_distance += event.relative.length()
		offset = WimmelViewMath.clamp_offset(offset + event.relative, size, image_size, scale_value)
		queue_redraw()
		accept_event()


func _touch_points() -> Array[Vector2]:
	var points: Array[Vector2] = []
	for key in _touches.keys():
		var value: Variant = _touches[key]
		if value is Vector2:
			points.append(value)
	return points


func _handle_key(event: InputEventKey) -> void:
	if not event.pressed or event.echo:
		return
	var step := 0.035
	if event.is_action_pressed("ui_left"):
		_reticle_image.x = clampf(_reticle_image.x - step * image_size.x, 0.0, image_size.x)
	elif event.is_action_pressed("ui_right"):
		_reticle_image.x = clampf(_reticle_image.x + step * image_size.x, 0.0, image_size.x)
	elif event.is_action_pressed("ui_up"):
		_reticle_image.y = clampf(_reticle_image.y - step * image_size.y, 0.0, image_size.y)
	elif event.is_action_pressed("ui_down"):
		_reticle_image.y = clampf(_reticle_image.y + step * image_size.y, 0.0, image_size.y)
	elif event.is_action_pressed("ui_accept"):
		_reticle_visible = true
		_tap_at(offset + _reticle_image * scale_value)
	else:
		return
	_reticle_visible = true
	queue_redraw()
	accept_event()


func _tap_at(screen_pos: Vector2) -> void:
	if image_size.x <= 0.0 or image_size.y <= 0.0:
		return
	var image_pos := WimmelViewMath.screen_to_image(screen_pos, offset, scale_value)
	_reticle_image = image_pos
	_reticle_visible = true
	var item := _find_item_at(image_pos)
	if item.is_empty():
		empty_tapped.emit()
		queue_redraw()
		return
	item_tapped.emit(str(item.get("id", "")))


func _find_item_at(image_pos: Vector2) -> Dictionary:
	var padding := TAP_PADDING / maxf(scale_value, 0.01)
	for index in range(items.size() - 1, -1, -1):
		var item := items[index]
		var hitbox: Variant = item.get("hitbox", {})
		if not (hitbox is Dictionary):
			continue
		var box := hitbox as Dictionary
		var shape := str(box.get("shape", "rect")).to_lower()
		if shape == "polygon":
			var points: Variant = box.get("points", [])
			if not (points is Array):
				continue
			var padded_points := _padded_polygon(points as Array, padding, image_size)
			var normalized_pos := Vector2(
				image_pos.x / maxf(image_size.x, 1.0),
				image_pos.y / maxf(image_size.y, 1.0)
			)
			if WimmelViewMath.polygon_contains_point(padded_points, normalized_pos):
				return item
			continue
		var rect_value: Variant = box.get("rect", [])
		if not (rect_value is Array) or (rect_value as Array).size() < 4:
			continue
		var item_rect := WimmelViewMath.normalized_rect_to_pixels(rect_value as Array, image_size)
		if WimmelViewMath.rect_contains_point(item_rect, image_pos, padding):
			return item
	return {}


func _padded_polygon(points: Array, padding: float, bounds: Vector2) -> Array:
	var result: Array = []
	for raw_point in points:
		if not (raw_point is Array) or (raw_point as Array).size() < 2:
			continue
		var point := Vector2(float(raw_point[0]) * bounds.x, float(raw_point[1]) * bounds.y)
		var center := bounds * 0.5
		var direction := (point - center).normalized()
		var padded := point + direction * padding
		result.append([padded.x / maxf(bounds.x, 1.0), padded.y / maxf(bounds.y, 1.0)])
	return result


func _clear_hint() -> void:
	_hint_rect = Rect2()
	_hint_until = 0
	queue_redraw()
