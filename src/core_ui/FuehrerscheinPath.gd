class_name FuehrerscheinPath
extends Control

## Weg der Führerschein-Reise, im Heft-Look selbst gezeichnet:
## - Medien: eine weiche Filzstift-Straße mit Mittelstreifen durch die Medienstadt.
## - Code: Modelleisenbahn-Gleise, die nur im rechten Winkel abbiegen (wie
##   Pfeil-Befehle), mit einem Loop bei jeder Schleifen-Station.
## Bis zur aktuellen Station ist der Weg ausgemalt, danach nur mit Bleistift
## vorgezeichnet. Bus bzw. Lok fahren beim Öffnen zur aktuellen Station.
## Die Stationen (`FuehrerscheinNode`, `FuehrerscheinFlag`) liegen als Kinder
## über dem Weg, weil `_draw()` immer hinter den Kindern landet.

signal node_pressed(kind: String, index: int)

const NODE_SIZE := 104.0
const FLAG_SIZE := Vector2(150, 150)
const LEFT := 20.0
const RIGHT_INSET := 30.0
const AMPLITUDE := 50.0
const WAVES := 1.15
const MAX_STEP := 200.0
const MIN_STEP := 135.0
const MAX_SPAN := 800.0
const EDGE := 24.0
const MIN_SCALE := 0.66
const FIT_REFERENCE := 120.0
## Code-Gleise: Höhenstufen je Station (in `CODE_RISE`-Schritten).
const CODE_LEVELS := [0, -1, -1, 0, 1, 1]
const CODE_RISE := 38.0
const ROAD_WIDTH := 46.0
const TRACK_GAUGE := 8.0
const LEAD_IN := 150.0
const LEAD_OUT := 46.0
const PENCIL := Color(0.36, 0.30, 0.22, 0.5)
const SLEEPER := Color("#8B6B4A")

var _nodes: Array[Dictionary] = []
var _node_views: Array[Control] = []
var _scheme_id := "medien"
var _start := 0.0
var _step := 0.0
var _node_scale := 1.0
var _route := PackedVector2Array()
var _progress_x := -INF
var _vehicle_target := 0.0
var _vehicle_tween: Tween
var _last_signature := ""
var _vehicle_layer: VehicleLayer
var accent := Color("#6C5CE7")
## x-Position des Fahrzeugs (Bus/Lok) entlang des Wegs.
var vehicle_x := 0.0:
	set(value):
		vehicle_x = value
		if is_instance_valid(_vehicle_layer):
			_vehicle_layer.queue_redraw()


func _ready() -> void:
	resized.connect(_position_all)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func setup(nodes: Array[Dictionary], scheme_id: String) -> void:
	_nodes = nodes.duplicate(true)
	_scheme_id = scheme_id
	_rebuild()


func get_node_count() -> int:
	return _node_views.size()


func is_rail() -> bool:
	return _scheme_id == "code"


func _rebuild() -> void:
	for child in get_children():
		child.queue_free()
	_node_views.clear()
	for index in _nodes.size():
		var data: Dictionary = _nodes[index]
		var kind := str(data.get("kind", "module"))
		if kind == "exam":
			var flag := FuehrerscheinFlag.new()
			flag.setup(str(data.get("state", "locked")))
			flag.pressed.connect(_on_node_pressed.bind("exam", -1))
			add_child(flag)
			_node_views.append(flag)
		else:
			var node := FuehrerscheinNode.new()
			node.setup(data)
			node.pressed.connect(_on_node_pressed.bind("module", int(data.get("index", -1))))
			add_child(node)
			_node_views.append(node)
	# Bus bzw. Lok liegen über den Stationen, damit sie nie verdeckt sind.
	_vehicle_layer = VehicleLayer.new()
	_vehicle_layer.path = self
	_vehicle_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_vehicle_layer)
	_position_all()


func _path_y(x_local: float) -> float:
	var base_y := minf(100.0, size.y * 0.5)
	if is_rail():
		if _step <= 0.0:
			return base_y
		var index := clampi(int(roundf((x_local - _start) / _step)), 0, maxi(0, _nodes.size() - 1))
		return base_y + float(CODE_LEVELS[index % CODE_LEVELS.size()]) * CODE_RISE
	var t := (x_local - LEFT) / maxf(1.0, size.x - RIGHT_INSET - LEFT)
	return base_y + sin(t * TAU * WAVES) * AMPLITUDE


## Verteilt die Stationen so, dass alle auf den Pfad passen: Reicht der Platz nicht
## für den Wunschabstand, rücken die Stationen näher und werden etwas kleiner
## (mindestens `MIN_SCALE`, damit Tippflächen groß genug bleiben).
func _position_all() -> void:
	if _node_views.is_empty():
		return
	var count := _node_views.size()
	var step := 0.0
	var start := size.x * 0.5
	var node_scale := 1.0
	if count > 1:
		step = clampf(MAX_SPAN / float(count - 1), MIN_STEP, MAX_STEP)
		var usable := maxf(320.0, size.x - 2.0 * EDGE)
		var fit_step := (usable - NODE_SIZE * MIN_SCALE) / float(count - 1)
		if fit_step < step:
			step = fit_step
			node_scale = clampf(step / FIT_REFERENCE, MIN_SCALE, 1.0)
		start = size.x * 0.5 - step * float(count - 1) * 0.5
	_start = start
	_step = step
	_node_scale = node_scale
	for index in _node_views.size():
		var x := start + step * float(index)
		var y := _path_y(x)
		var view := _node_views[index]
		if view is FuehrerscheinFlag:
			view.size = FLAG_SIZE
			view.pivot_offset = FLAG_SIZE * Vector2(0.5, 1.0)
			view.scale = Vector2(node_scale, node_scale)
			view.position = Vector2(x - FLAG_SIZE.x * 0.5 - 25.0 * node_scale, y - 125.0)
		else:
			view.size = Vector2(NODE_SIZE, NODE_SIZE)
			view.pivot_offset = Vector2(NODE_SIZE, NODE_SIZE) * 0.5
			view.scale = Vector2(node_scale, node_scale)
			view.position = Vector2(x - NODE_SIZE * 0.5, y - NODE_SIZE * 0.5)
	_build_route()
	_update_progress()
	if is_instance_valid(_vehicle_layer):
		_vehicle_layer.position = Vector2.ZERO
		_vehicle_layer.size = size
	queue_redraw()


## Gesamtbreite der Stationen (für Tests): linkester und rechtester Rand.
func get_extent() -> Vector2:
	var left := INF
	var right := -INF
	for view in _node_views:
		var visual_width := view.size.x * view.scale.x
		var center := view.position.x + view.size.x * 0.5
		left = minf(left, center - visual_width * 0.5)
		right = maxf(right, center + visual_width * 0.5)
	return Vector2(left, right)


func _station_x(index: int) -> float:
	return _start + _step * float(index)


func _build_route() -> void:
	_route = PackedVector2Array()
	var count := _nodes.size()
	if count == 0:
		return
	var first_x := _station_x(0)
	var last_x := _station_x(count - 1)
	var from_x := first_x - LEAD_IN
	var to_x := last_x + LEAD_OUT
	if not is_rail():
		var x := from_x
		while x < to_x:
			_route.append(Vector2(x, _path_y(x)))
			x += 6.0
		_route.append(Vector2(to_x, _path_y(to_x)))
		return
	# Gleise: waagerecht bis zur Mitte zwischen zwei Stationen, dann senkrecht.
	var raw := PackedVector2Array()
	raw.append(Vector2(from_x, _path_y(first_x)))
	for index in count:
		var x := _station_x(index)
		raw.append(Vector2(x, _path_y(x)))
		if index < count - 1:
			var next_x := _station_x(index + 1)
			var mid := (x + next_x) * 0.5
			var y_now := _path_y(x)
			var y_next := _path_y(next_x)
			if not is_equal_approx(y_now, y_next):
				# Höhenwechsel als 45°-Rampe in der Lücke zwischen zwei Stationen.
				var half := absf(y_next - y_now) * 0.5
				raw.append(Vector2(mid - half, y_now))
				raw.append(Vector2(mid + half, y_next))
	raw.append(Vector2(to_x, _path_y(last_x)))
	_route = _bevel(raw, 12.0)


## Ecken eines Linienzugs abschrägen (Gleise biegen nicht ganz eckig ab).
func _bevel(points: PackedVector2Array, radius: float) -> PackedVector2Array:
	if points.size() < 3:
		return points
	var result := PackedVector2Array()
	result.append(points[0])
	for index in range(1, points.size() - 1):
		var prev := points[index - 1]
		var here := points[index]
		var next := points[index + 1]
		var a := (prev - here)
		var b := (next - here)
		if a.length() < 0.5 or b.length() < 0.5 or absf(a.normalized().dot(b.normalized())) > 0.99:
			result.append(here)
			continue
		var r := minf(radius, minf(a.length(), b.length()) * 0.45)
		result.append(here + a.normalized() * r)
		result.append(here + b.normalized() * r)
	result.append(points[points.size() - 1])
	return result


## Wie weit der Weg ausgemalt ist: bis zur aktuellen Station (oder ganz).
func _update_progress() -> void:
	_progress_x = -INF
	var target_index := -1
	for index in _nodes.size():
		var data: Dictionary = _nodes[index]
		var state := str(data.get("state", "open"))
		if str(data.get("kind", "")) == "exam":
			if state == "passed":
				_progress_x = INF
				target_index = index
			elif state == "ready":
				target_index = index
			break
		if state == "current":
			target_index = index
			break
	if target_index >= 0 and _progress_x != INF:
		_progress_x = _station_x(target_index)
	# Das Fahrzeug parkt zwischen der letzten und der aktuellen Station.
	var stop_index := target_index if target_index >= 0 else 0
	if stop_index == 0:
		_vehicle_target = _station_x(0) - (NODE_SIZE * 0.5 + 44.0) * _node_scale
	else:
		_vehicle_target = (_station_x(stop_index - 1) + _station_x(stop_index)) * 0.5
	var signature := "%s|%d|%d" % [_scheme_id, _nodes.size(), stop_index]
	if signature == _last_signature:
		vehicle_x = _vehicle_target
		return
	_last_signature = signature
	_drive_vehicle()


func _drive_vehicle() -> void:
	if _vehicle_tween != null and _vehicle_tween.is_valid():
		_vehicle_tween.kill()
	var from_x := _station_x(0) - LEAD_IN + 30.0
	if not is_inside_tree() or SaveManager.is_reduced_motion() or _vehicle_target <= from_x + 1.0:
		vehicle_x = _vehicle_target
		return
	vehicle_x = from_x
	_vehicle_tween = create_tween()
	_vehicle_tween.tween_interval(0.25)
	_vehicle_tween.tween_property(self, "vehicle_x", _vehicle_target, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _draw() -> void:
	if _route.size() < 2:
		return
	var done := _clip_route(_progress_x)
	if is_rail():
		_draw_track(_route, false)
		_draw_track(done, true)
		_draw_loops()
		_draw_buffer_stop()
	else:
		_draw_road(_route, false)
		_draw_road(done, true)
	if is_instance_valid(_vehicle_layer):
		_vehicle_layer.queue_redraw()


## Teil des Wegs links von `limit_x`.
func _clip_route(limit_x: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	if limit_x == -INF:
		return result
	for index in _route.size():
		var point := _route[index]
		if point.x <= limit_x:
			result.append(point)
			continue
		if index > 0:
			var prev := _route[index - 1]
			if prev.x < limit_x:
				var t := (limit_x - prev.x) / maxf(0.001, point.x - prev.x)
				result.append(prev.lerp(point, t))
		break
	return result


## Parallele Linie im Abstand `distance` (Gehrung an den Ecken).
func _offset(points: PackedVector2Array, distance: float) -> PackedVector2Array:
	var result := PackedVector2Array()
	var count := points.size()
	for index in count:
		var n_prev := Vector2.ZERO
		var n_next := Vector2.ZERO
		if index > 0:
			n_prev = (points[index] - points[index - 1]).normalized().orthogonal()
		if index < count - 1:
			n_next = (points[index + 1] - points[index]).normalized().orthogonal()
		if index == 0:
			n_prev = n_next
		if index == count - 1:
			n_next = n_prev
		var denom := 1.0 + n_prev.dot(n_next)
		var miter := (n_prev + n_next) / maxf(0.2, denom)
		result.append(points[index] + miter * distance)
	return result


func _draw_road(points: PackedVector2Array, done: bool) -> void:
	if points.size() < 2:
		return
	var half := ROAD_WIDTH * 0.5
	var left := _offset(points, -half)
	var right := _offset(points, half)
	if done:
		draw_polyline(points, Color(accent.lightened(0.45), 0.62), ROAD_WIDTH, true)
		PaperDraw.marker(self, left, Color(GameCard.PRINT, 0.7), 2.4)
		PaperDraw.marker(self, right, Color(GameCard.PRINT, 0.7), 2.4)
		PaperDraw.dashed(self, points, Color(1, 1, 1, 0.95), 3.4, 13.0, 10.0)
	else:
		draw_polyline(points, Color(0.86, 0.82, 0.74, 0.32), ROAD_WIDTH, true)
		PaperDraw.dashed(self, left, PENCIL, 1.6, 7.0, 5.0)
		PaperDraw.dashed(self, right, PENCIL, 1.6, 7.0, 5.0)
		PaperDraw.dashed(self, points, Color(PENCIL, 0.35), 1.6, 10.0, 12.0)


func _draw_track(points: PackedVector2Array, done: bool) -> void:
	if points.size() < 2:
		return
	if not done:
		draw_polyline(points, Color(0.6, 0.6, 0.6, 0.1), 32.0, true)
	_draw_sleepers(points, done)
	for side in [-TRACK_GAUGE, TRACK_GAUGE]:
		var rail := _offset(points, side)
		if done:
			PaperDraw.marker(self, rail, accent.darkened(0.2), 3.2)
		else:
			PaperDraw.dashed(self, rail, PENCIL, 1.6, 8.0, 5.0)


func _draw_sleepers(points: PackedVector2Array, done: bool) -> void:
	var spacing := 15.0
	var carry := spacing * 0.5
	for index in range(points.size() - 1):
		var a := points[index]
		var b := points[index + 1]
		var seg := a.distance_to(b)
		if seg < 0.01:
			continue
		var dir := (b - a) / seg
		var normal := dir.orthogonal()
		var pos := carry
		while pos < seg:
			var at := a + dir * pos
			var from := at - normal * (TRACK_GAUGE + 6.0)
			var to := at + normal * (TRACK_GAUGE + 6.0)
			if done:
				draw_line(from, to, Color(SLEEPER, 0.85), 4.0, true)
			else:
				draw_line(from, to, Color(PENCIL, 0.45), 1.6, true)
			pos += spacing
		carry = pos - seg


## Bei jeder Schleifen-Station macht das Gleis über der Station einen Loop.
func _draw_loops() -> void:
	for index in _nodes.size():
		var data: Dictionary = _nodes[index]
		if str(data.get("icon", "")) != "loop":
			continue
		var x := _station_x(index)
		var center := Vector2(x, _path_y(x) - (NODE_SIZE * 0.5 + 20.0) * _node_scale)
		var radius := 22.0 * _node_scale
		var done := x <= _progress_x
		var ring := PackedVector2Array()
		for step in 33:
			var angle := TAU * float(step) / 32.0 + PI * 0.5
			ring.append(center + Vector2(cos(angle), sin(angle)) * radius)
		for step in 12:
			var angle := TAU * float(step) / 12.0
			var dir := Vector2(cos(angle), sin(angle))
			draw_line(center + dir * (radius - 9.0), center + dir * (radius + 9.0), Color(SLEEPER, 0.8) if done else Color(PENCIL, 0.45), 3.0 if done else 1.4, true)
		for side in [-5.0, 5.0]:
			var rail := PackedVector2Array()
			for point in ring:
				rail.append(center + (point - center).normalized() * (radius + side))
			if done:
				PaperDraw.marker(self, rail, accent.darkened(0.2), 2.6)
			else:
				PaperDraw.dashed(self, rail, PENCIL, 1.4, 6.0, 5.0)


## Prellbock am Ende der Gleise.
func _draw_buffer_stop() -> void:
	var end := _route[_route.size() - 1]
	var rect := Rect2(end + Vector2(-2, -16), Vector2(10, 32))
	draw_rect(rect, Color("#E05A4F"))
	draw_rect(Rect2(rect.position + Vector2(0, 10), Vector2(10, 6)), Color.WHITE)
	PaperDraw.marker(self, PaperDraw.wobble_rect(rect, 7, 0.5, 2.0), Color(GameCard.INK, 0.7), 1.8)


## Punkt auf dem Weg zur x-Position (erster Treffer).
func _route_point(x: float) -> Vector2:
	if _route.is_empty():
		return Vector2(x, _path_y(x))
	if x <= _route[0].x:
		return _route[0]
	for index in range(1, _route.size()):
		var a := _route[index - 1]
		var b := _route[index]
		if x <= b.x and b.x > a.x:
			return a.lerp(b, (x - a.x) / (b.x - a.x))
	return _route[_route.size() - 1]


func draw_vehicle(c: CanvasItem) -> void:
	var at := _route_point(vehicle_x)
	var s := clampf(_node_scale, 0.75, 1.0)
	c.draw_set_transform(at, 0.0, Vector2(s, s))
	if is_rail():
		_draw_locomotive(c)
	else:
		_draw_bus(c)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Medien-Bus mit Antenne (fährt nach rechts).
func _draw_bus(c: CanvasItem) -> void:
	var ink := Color(GameCard.INK, 0.8)
	var body := Rect2(Vector2(-34, -38), Vector2(68, 32))
	c.draw_colored_polygon(PaperDraw.torn_rect(body, 3, 0.6), Color("#FFD94A"))
	PaperDraw.marker(c, PaperDraw.wobble_rect(body, 4, 0.6, 7.0), ink, 2.2)
	c.draw_rect(Rect2(body.position + Vector2(0, 20), Vector2(68, 4)), Color(accent, 0.8))
	for wx in [-26.0, -12.0, 2.0]:
		var window := Rect2(Vector2(wx, -33), Vector2(11, 11))
		c.draw_rect(window, Color("#DDF1FF"))
		c.draw_rect(window, ink, false, 1.4)
	var front := Rect2(Vector2(17, -33), Vector2(13, 14))
	c.draw_rect(front, Color("#DDF1FF"))
	c.draw_rect(front, ink, false, 1.4)
	for wx in [-20.0, 20.0]:
		c.draw_circle(Vector2(wx, -5), 7.0, Color(GameCard.INK, 0.9))
		c.draw_circle(Vector2(wx, -5), 2.6, Color("#C9C1B2"))
	# Antenne mit Funkwellen: der Medien-Bus sendet.
	c.draw_line(Vector2(-18, -38), Vector2(-24, -52), ink, 2.0, true)
	c.draw_circle(Vector2(-24, -53), 2.6, Color("#E57B8C"))
	c.draw_arc(Vector2(-24, -53), 7.0, -2.4, -0.7, 8, Color(accent, 0.7), 1.6, true)


## Kleine Lok mit Schornstein (fährt nach rechts).
func _draw_locomotive(c: CanvasItem) -> void:
	var ink := Color(GameCard.INK, 0.8)
	var boiler := Rect2(Vector2(-12, -30), Vector2(40, 20))
	var cab := Rect2(Vector2(-32, -42), Vector2(22, 32))
	c.draw_colored_polygon(PaperDraw.torn_rect(boiler, 5, 0.5), accent.lightened(0.15))
	c.draw_colored_polygon(PaperDraw.torn_rect(cab, 6, 0.5), Color("#E05A4F"))
	PaperDraw.marker(c, PaperDraw.wobble_rect(boiler, 7, 0.5, 5.0), ink, 2.0)
	PaperDraw.marker(c, PaperDraw.wobble_rect(cab, 8, 0.5, 4.0), ink, 2.0)
	var window := Rect2(Vector2(-27, -37), Vector2(12, 11))
	c.draw_rect(window, Color("#DDF1FF"))
	c.draw_rect(window, ink, false, 1.4)
	var chimney := Rect2(Vector2(14, -42), Vector2(8, 12))
	c.draw_rect(chimney, Color(GameCard.INK, 0.85))
	c.draw_circle(Vector2(20, -50), 5.0, Color(1, 1, 1, 0.85))
	c.draw_circle(Vector2(27, -57), 3.5, Color(1, 1, 1, 0.7))
	c.draw_arc(Vector2(20, -50), 5.0, 0.0, TAU, 12, Color(PENCIL, 0.6), 1.2, true)
	for wx in [-22.0, 0.0, 18.0]:
		c.draw_circle(Vector2(wx, -7), 6.5, Color(GameCard.INK, 0.9))
		c.draw_circle(Vector2(wx, -7), 2.4, Color("#FFD94A"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(28, -12), Vector2(36, -2), Vector2(28, -2)]), Color(GameCard.INK, 0.8))


func _exit_tree() -> void:
	if _vehicle_tween != null and _vehicle_tween.is_valid():
		_vehicle_tween.kill()


func _on_node_pressed(kind: String, index: int) -> void:
	SFXManager.play_pop()
	node_pressed.emit(kind, index)


## Oberste Ebene des Wegs: zeichnet nur das Fahrzeug.
class VehicleLayer:
	extends Control

	var path: FuehrerscheinPath

	func _draw() -> void:
		if path != null:
			path.draw_vehicle(self)
