class_name FallingItem
extends Control

enum Kind { LEMON, STAR, COIN, GOLDEN, OBSTACLE }

const COIN_TEXTURE := preload("res://assets/ui/minigames/sprites/item_coin.png")
const OBSTACLE_TEXTURE := preload("res://assets/ui/minigames/sprites/item_obstacle.png")
const GOLDEN_TEXTURE := preload("res://assets/ui/minigames/sprites/item_golden.png")
const LEMON_COLOR := Color("#FFE14D")
const LEMON_OUTLINE := Color("#C99A00")
const LEMON_LEAF := Color("#4CAF50")
const STAR_COLOR := Color("#FFD54F")
const STAR_OUTLINE := Color("#B8860B")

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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	rotation = sin(_time * 2.2) * 0.12


func _draw() -> void:
	var center := size * 0.5
	var glow := Color(1.0, 0.92, 0.55, 0.12)
	if kind == Kind.OBSTACLE:
		glow = Color(1.0, 0.2, 0.2, 0.10)
	elif kind == Kind.GOLDEN:
		glow = Color(1.0, 0.85, 0.25, 0.20)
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
	# Handgezeichnete Münze des Projektauftraggebers (Assets unter
	# assets/ui/minigames/sprites/); etwas größer als der Kollisionsradius,
	# damit sie wie die frühere Münze mit Rand wirkt.
	var draw_size := radius * 2.35
	draw_texture_rect(
		COIN_TEXTURE,
		Rect2(center - Vector2(draw_size, draw_size) * 0.5, Vector2(draw_size, draw_size)),
		false
	)


func _draw_golden(center: Vector2) -> void:
	# Handgezeichnete goldene Spezialzitrone mit Krone (+5 Punkte, +1 Leben).
	var draw_height := radius * 2.7
	var draw_width := draw_height * (128.0 / 161.0)
	var rect := Rect2(center - Vector2(draw_width, draw_height) * 0.5, Vector2(draw_width, draw_height))
	draw_texture_rect(GOLDEN_TEXTURE, rect, false)


func _draw_obstacle(center: Vector2) -> void:
	# Handgezeichnete Bombe des Projektauftraggebers als Hindernis.
	var draw_height := radius * 2.6
	var draw_width := draw_height * (128.0 / 176.0)
	var rect := Rect2(center - Vector2(draw_width, draw_height) * 0.5, Vector2(draw_width, draw_height))
	draw_texture_rect(OBSTACLE_TEXTURE, rect, false)


func _star_points(center: Vector2, outer_radius: float, inner_radius: float, count: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	var step := PI / float(count)
	for index in count * 2:
		var angle := -PI * 0.5 + step * float(index)
		var current_radius := outer_radius if index % 2 == 0 else inner_radius
		points.append(center + Vector2(cos(angle), sin(angle)) * current_radius)
	return points
