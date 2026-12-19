class_name PickupStar
extends Node2D

const TEXTURE := preload("res://assets/ui/minigames/sprites/star_pickup.png")
const SIZE := Vector2(38.0, 46.0)
const GLOW_COLOR := Color(1.0, 0.88, 0.35, 0.18)

var _time := 0.0
var _base_y := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_base_y = position.y
	_time = randf() * TAU
	z_index = 6


func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * 3.0) * 4.0
	rotation = sin(_time * 1.4) * 0.14


func _draw() -> void:
	draw_circle(Vector2.ZERO, 24.0, GLOW_COLOR)
	draw_texture_rect(TEXTURE, Rect2(-SIZE * 0.5, SIZE), false)
