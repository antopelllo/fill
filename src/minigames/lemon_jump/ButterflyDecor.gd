class_name ButterflyDecor
extends Control

## Zwei handgezeichnete Schmetterlinge flattern sanft im Garten-Hintergrund
## von Lemon Jump. Sie sind reine Deko (nicht als Plattform nutzbar).

const TEXTURE := preload("res://assets/ui/minigames/sprites/butterfly.png")
const ASPECT := 192.0 / 171.0

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	set_process(true)
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	_draw_butterfly(Vector2(size.x * 0.22, size.y * 0.25), 42.0, 0.0, _time * 0.55, 7.2)
	_draw_butterfly(Vector2(size.x * 0.78, size.y * 0.34), 34.0, 1.8, _time * 0.78, 8.6)


func _draw_butterfly(base: Vector2, width: float, phase: float, t: float, flap_speed: float) -> void:
	var center := base + Vector2(sin(t + phase) * 26.0, cos(t * 1.3 + phase) * 12.0 + sin(t * 2.1 + phase) * 4.0)
	var height := width / ASPECT
	var flap := 0.55 + 0.45 * absf(sin(t * flap_speed + phase))
	var tilt := sin(t * 1.1 + phase) * 0.16
	draw_set_transform(center, tilt, Vector2(flap, 1.0))
	draw_texture_rect(TEXTURE, Rect2(-Vector2(width, height) * 0.5, Vector2(width, height)), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
