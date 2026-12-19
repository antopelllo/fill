class_name PickupLemon
extends Node2D

## Besondere Bonuszitrone (handgezeichnete Grafik), seltener als der Stern
## und +4 Punkte wert.

const TEXTURE := preload("res://assets/ui/minigames/sprites/pickup_lemon.png")
const SIZE := Vector2(28.0, 54.0)
const GLOW_COLOR := Color(1.0, 0.92, 0.45, 0.18)

var _time := 0.0
var _base_y := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_base_y = position.y
	_time = randf() * TAU
	z_index = 6


func _process(delta: float) -> void:
	_time += delta
	position.y = _base_y + sin(_time * 2.8 + 0.4) * 4.0
	rotation = sin(_time * 1.2) * 0.12


func _draw() -> void:
	draw_circle(Vector2.ZERO, 25.0, GLOW_COLOR)
	draw_texture_rect(TEXTURE, Rect2(-SIZE * 0.5, SIZE), false)
