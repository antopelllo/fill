class_name TraceCanvas
extends Control

var waypoints: Array[Vector2] = []
var tolerance := 0.14
var _strokes: Array[PackedVector2Array] = []
var _active: PackedVector2Array
var _drawing := false


func setup(points: Array, new_tolerance: float = 0.14) -> void:
	waypoints.clear()
	for point in points:
		if point is Array and point.size() >= 2:
			waypoints.append(Vector2(float(point[0]), float(point[1])))
		elif point is Vector2:
			waypoints.append(point)
	tolerance = maxf(0.05, new_tolerance)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	queue_redraw()


func clear_strokes() -> void:
	_strokes.clear()
	_active = PackedVector2Array()
	_drawing = false
	queue_redraw()


func coverage() -> float:
	if waypoints.is_empty():
		return 0.0
	var all_points := PackedVector2Array()
	for stroke in _strokes:
		all_points.append_array(stroke)
	if _active.size() > 0:
		all_points.append_array(_active)
	if all_points.is_empty():
		return 0.0
	var hits := 0
	for waypoint in waypoints:
		for point in all_points:
			if point.distance_to(waypoint) <= tolerance:
				hits += 1
				break
	return float(hits) / float(waypoints.size())


func has_ink() -> bool:
	for stroke in _strokes:
		if stroke.size() >= 2:
			return true
	return _active.size() >= 2


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_start_stroke(mouse.position)
			else:
				_end_stroke()
			accept_event()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if _drawing and (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_add_point(motion.position)
			accept_event()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed:
			_start_stroke(touch.position)
		else:
			_end_stroke()
		accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if _drawing:
			_add_point(drag.position)
			accept_event()


func _start_stroke(position: Vector2) -> void:
	_drawing = true
	_active = PackedVector2Array([_normalized(position)])
	queue_redraw()


func _add_point(position: Vector2) -> void:
	var point := _normalized(position)
	if _active.size() == 0 or _active[_active.size() - 1].distance_to(point) > 0.004:
		_active.append(point)
		queue_redraw()


func _end_stroke() -> void:
	if not _drawing:
		return
	_drawing = false
	if _active.size() >= 2:
		_strokes.append(_active)
	_active = PackedVector2Array()
	queue_redraw()


func _normalized(position: Vector2) -> Vector2:
	var safe_size := size
	if safe_size.x <= 0.0 or safe_size.y <= 0.0:
		return Vector2.ZERO
	return Vector2(clampf(position.x / safe_size.x, 0.0, 1.0), clampf(position.y / safe_size.y, 0.0, 1.0))


func _draw() -> void:
	for stroke in _strokes:
		_draw_stroke(stroke, Color("#1FB6C9"))
	if _active.size() >= 2:
		_draw_stroke(_active, Color("#1FB6C9"))


func _draw_stroke(stroke: PackedVector2Array, color: Color) -> void:
	if stroke.size() < 2:
		return
	var points := PackedVector2Array()
	for point in stroke:
		points.append(point * size)
	draw_polyline(points, color, 10.0, true)
