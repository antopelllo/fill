class_name PickupStar
extends Node2D

const FILL_COLOR := Color("#FFD54F")
const OUTLINE_COLOR := Color("#B8860B")
const GLOW_COLOR := Color(1.0, 0.88, 0.35, 0.18)

var _time := 0.0
var _base_y := 0.0


func _ready() -> void:
	_base_y = position.y
	_time = randf() * TAU
	z_index = 6


func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * 3.0) * 4.0
	rotation = sin(_time * 1.4) * 0.14


func _draw() -> void:
	draw_circle(Vector2.ZERO, 19.0, GLOW_COLOR)
	var points := _star_points(13.0, 6.0, 5)
	draw_colored_polygon(points, FILL_COLOR)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, OUTLINE_COLOR, 2.0)
	draw_circle(Vector2(-4.0, -4.0), 2.0, Color(1, 1, 1, 0.85))


func _star_points(outer: float, inner: float, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var step := PI / float(count)
	for index in count * 2:
		var angle := -PI * 0.5 + step * float(index)
		var radius := outer if index % 2 == 0 else inner
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points
