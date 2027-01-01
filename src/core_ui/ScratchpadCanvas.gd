class_name ScratchpadCanvas
extends Control

## Kästchenpapier-Zeichenfläche für das Notizblatt.
## Striche werden normalisiert gespeichert, damit sie beim Drehen oder
## Skalieren des Bildschirms erhalten bleiben. Der Radierer entfernt
## Striche bzw. Teilstücke, ohne das Raster zu überdecken.

signal ink_changed(has_ink: bool)

enum Tool { PEN, ERASER }

const PAPER_COLOR := Color("#FFFDF5")
const GRID_COLOR := Color("#C4DDE9")
const GRID_MAJOR_COLOR := Color("#A9CEE0")
const BORDER_COLOR := Color("#93BED2")
const PEN_COLOR := Color("#123B5E")
const PEN_WIDTH := 4.5
const ERASER_RADIUS := 22.0

var tool: int = Tool.PEN
var _strokes: Array[PackedVector2Array] = []
var _active_stroke := PackedVector2Array()
var _drawing := false
var _erasing := false
var _last_erase_px := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	clip_contents = true
	resized.connect(queue_redraw)
	queue_redraw()


## 7-mm-Kästchen: auf 1280×720 etwa 38 px, auf kleinen Displays mindestens 28 px.
func grid_step() -> float:
	var basis := minf(size.x, size.y)
	if basis <= 0.0:
		basis = 520.0
	return clampf(basis / 13.5, 28.0, 42.0)


func set_tool(new_tool: int) -> void:
	if _drawing or _erasing:
		_finish_pointer()
	tool = new_tool if new_tool == Tool.ERASER else Tool.PEN
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	queue_redraw()


func clear_canvas() -> void:
	var had_ink := has_ink()
	_drawing = false
	_erasing = false
	_active_stroke = PackedVector2Array()
	_strokes.clear()
	queue_redraw()
	if had_ink:
		ink_changed.emit(false)


func has_ink() -> bool:
	if _active_stroke.size() > 0:
		return true
	for stroke in _strokes:
		if stroke.size() > 0:
			return true
	return false


func stroke_count() -> int:
	return _strokes.size()


func point_count() -> int:
	var total := 0
	for stroke in _strokes:
		total += stroke.size()
	return total


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				_begin_pointer(mouse.position)
			else:
				_finish_pointer()
			accept_event()
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if (_drawing or _erasing) and (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_move_pointer(motion.position)
			accept_event()
	elif event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.index == 0:
			if touch.pressed:
				_begin_pointer(touch.position)
			else:
				_finish_pointer()
			accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == 0 and (_drawing or _erasing):
			_move_pointer(drag.position)
			accept_event()


func _begin_pointer(position: Vector2) -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var point := _normalized(position)
	if tool == Tool.ERASER:
		_drawing = false
		_erasing = true
		_last_erase_px = point * size
		_erase_pixels([_last_erase_px])
		return
	_erasing = false
	_drawing = true
	_active_stroke = PackedVector2Array([point])
	ink_changed.emit(true)
	queue_redraw()


func _move_pointer(position: Vector2) -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var point := _normalized(position)
	if _erasing:
		var target_px := point * size
		var distance := _last_erase_px.distance_to(target_px)
		if distance <= 0.5:
			return
		var steps := maxi(1, int(ceil(distance / 8.0)))
		var samples: Array[Vector2] = []
		for step in range(1, steps + 1):
			samples.append(_last_erase_px.lerp(target_px, float(step) / float(steps)))
		_last_erase_px = target_px
		_erase_pixels(samples)
		return
	if not _drawing:
		return
	if _active_stroke.size() > 0 and _active_stroke[_active_stroke.size() - 1].distance_to(point) > 0.002:
		_active_stroke.append(point)
		queue_redraw()


func _finish_pointer() -> void:
	if _drawing:
		if _active_stroke.size() > 0:
			_strokes.append(_active_stroke)
		_active_stroke = PackedVector2Array()
		_drawing = false
		queue_redraw()
	if _erasing:
		_erasing = false
		queue_redraw()


func _erase_pixels(samples: Array[Vector2]) -> void:
	if _strokes.is_empty():
		return
	var kept: Array[PackedVector2Array] = []
	var changed := false
	for stroke in _strokes:
		var current := PackedVector2Array()
		for point in stroke:
			var px := point * size
			var hit := false
			for sample in samples:
				if px.distance_to(sample) <= ERASER_RADIUS:
					hit = true
					break
			if hit:
				changed = true
				if current.size() > 0:
					kept.append(current)
					current = PackedVector2Array()
			else:
				current.append(point)
		if current.size() > 0:
			kept.append(current)
	if not changed:
		return
	_strokes = kept
	queue_redraw()
	ink_changed.emit(has_ink())


func _normalized(position: Vector2) -> Vector2:
	return Vector2(
		clampf(position.x / size.x, 0.0, 1.0),
		clampf(position.y / size.y, 0.0, 1.0)
	)


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), PAPER_COLOR, true)
	var step := grid_step()
	var column := 0
	var x := 0.0
	while x <= size.x + 0.5:
		var major := column % 5 == 0
		draw_line(
			Vector2(x, 0.0),
			Vector2(x, size.y),
			GRID_MAJOR_COLOR if major else GRID_COLOR,
			1.5 if major else 1.0,
			true
		)
		x += step
		column += 1
	var row := 0
	var y := 0.0
	while y <= size.y + 0.5:
		var major := row % 5 == 0
		draw_line(
			Vector2(0.0, y),
			Vector2(size.x, y),
			GRID_MAJOR_COLOR if major else GRID_COLOR,
			1.5 if major else 1.0,
			true
		)
		y += step
		row += 1
	for stroke in _strokes:
		_draw_stroke(stroke)
	if _drawing and _active_stroke.size() > 0:
		_draw_stroke(_active_stroke)
	draw_rect(Rect2(Vector2.ZERO, size), BORDER_COLOR, false, 2.0)


func _draw_stroke(stroke: PackedVector2Array) -> void:
	if stroke.is_empty():
		return
	if stroke.size() == 1:
		draw_circle(stroke[0] * size, PEN_WIDTH * 0.55, PEN_COLOR)
		return
	var points := PackedVector2Array()
	for point in stroke:
		points.append(point * size)
	draw_polyline(points, PEN_COLOR, PEN_WIDTH, true)
	draw_circle(points[0], PEN_WIDTH * 0.5, PEN_COLOR)
	draw_circle(points[points.size() - 1], PEN_WIDTH * 0.5, PEN_COLOR)
