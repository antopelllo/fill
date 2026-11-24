class_name FallingItem
extends Control

enum Kind { LEMON, STAR, COIN, GOLDEN, OBSTACLE }

const LEMON_COLOR := Color("#FFE14D")
const LEMON_OUTLINE := Color("#C99A00")
const LEMON_LEAF := Color("#4CAF50")
const STAR_COLOR := Color("#FFD54F")
const STAR_OUTLINE := Color("#B8860B")
const COIN_COLOR := Color("#FFC928")
const COIN_OUTLINE := Color("#9A6B00")
const GOLDEN_COLOR := Color("#FFD700")
const GOLDEN_OUTLINE := Color("#9A6B00")
const OBSTACLE_COLOR := Color("#E53935")
const OBSTACLE_OUTLINE := Color("#7F1414")
const OBSTACLE_INNER := Color("#8E1B1B")

var kind: Kind = Kind.LEMON
var points := 1
var radius := 24.0
var fall_speed := 260.0
var _time := 0.0


func setup(item_kind: Kind, item_radius: float) -> void:
	kind = item_kind
	radius = item_radius
	points = 1
	match kind:
		Kind.STAR:
			points = 2
		Kind.COIN:
			points = 3
		Kind.GOLDEN:
			points = 5
		Kind.OBSTACLE:
			points = 0
	custom_minimum_size = Vector2(radius * 2.0, radius * 2.0)
	size = custom_minimum_size
	pivot_offset = size * 0.5
	rotation = 0.0
	_time = randf() * TAU
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	rotation = sin(_time * 2.2) * 0.12


func _draw() -> void:
	var center := size * 0.5
	var glow := Color(1.0, 0.2, 0.2, 0.10) if kind == Kind.OBSTACLE else Color(1.0, 0.92, 0.55, 0.12)
	draw_circle(center, radius * 1.18, glow)
	match kind:
		Kind.LEMON:
			_draw_lemon(center)
		Kind.STAR:
			_draw_star(center)
		Kind.COIN:
			_draw_coin(center)
		Kind.GOLDEN:
			_draw_golden(center)
		Kind.OBSTACLE:
			_draw_obstacle(center)


func _draw_lemon(center: Vector2) -> void:
	var body_radius := radius * 0.82
	draw_circle(center, body_radius, LEMON_COLOR)
	draw_arc(center, body_radius, 0.0, TAU, 40, LEMON_OUTLINE, 2.0)
	draw_circle(center + Vector2(-radius * 0.28, -radius * 0.28), radius * 0.2, Color(1, 1, 1, 0.6))
	draw_circle(center + Vector2(radius * 0.34, -radius * 0.58), radius * 0.2, LEMON_LEAF)


func _draw_star(center: Vector2) -> void:
	var points := _star_points(center, radius, radius * 0.46, 5)
	draw_colored_polygon(points, STAR_COLOR)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, STAR_OUTLINE, 2.0)


func _draw_coin(center: Vector2) -> void:
	draw_circle(center, radius, COIN_COLOR)
	draw_arc(center, radius, 0.0, TAU, 40, COIN_OUTLINE, 2.0)
	draw_arc(center, radius * 0.64, 0.0, TAU, 32, COIN_OUTLINE, 2.0)
	draw_circle(center, radius * 0.2, COIN_OUTLINE)


func _draw_golden(center: Vector2) -> void:
	var body_radius := radius * 0.82
	draw_circle(center, body_radius, GOLDEN_COLOR)
	draw_arc(center, body_radius, 0.0, TAU, 40, GOLDEN_OUTLINE, 2.0)
	draw_circle(center + Vector2(-radius * 0.28, -radius * 0.28), radius * 0.22, Color(1, 1, 1, 0.7))
	for index in 3:
		var x := center.x - radius * 0.42 + float(index) * radius * 0.42
		var crown := PackedVector2Array([
			Vector2(x - radius * 0.14, center.y - radius * 0.62),
			Vector2(x, center.y - radius * 1.02),
			Vector2(x + radius * 0.14, center.y - radius * 0.62)
		])
		draw_colored_polygon(crown, Color("#FFC107"))
	draw_circle(center + Vector2(radius * 0.32, -radius * 0.18), 2.5, Color.WHITE)
	draw_line(center + Vector2(radius * 0.32, -radius * 0.32), center + Vector2(radius * 0.32, -radius * 0.04), Color.WHITE, 1.5)
	draw_line(center + Vector2(radius * 0.18, -radius * 0.18), center + Vector2(radius * 0.46, -radius * 0.18), Color.WHITE, 1.5)


func _draw_obstacle(center: Vector2) -> void:
	var points := _star_points(center, radius, radius * 0.62, 8)
	draw_colored_polygon(points, OBSTACLE_COLOR)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, OBSTACLE_OUTLINE, 2.0)
	draw_circle(center, radius * 0.42, OBSTACLE_INNER)


func _star_points(center: Vector2, outer_radius: float, inner_radius: float, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var step := PI / float(count)
	for index in count * 2:
		var angle := -PI * 0.5 + step * float(index)
		var current_radius := outer_radius if index % 2 == 0 else inner_radius
		points.append(center + Vector2(cos(angle), sin(angle)) * current_radius)
	return points
