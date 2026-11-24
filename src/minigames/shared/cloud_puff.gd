class_name CloudPuff
extends Control

var tint := Color(1, 1, 1, 0.7)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var width := maxf(size.x, 1.0)
	var height := maxf(size.y, 1.0)
	draw_circle(Vector2(width * 0.25, height * 0.60), height * 0.30, tint)
	draw_circle(Vector2(width * 0.50, height * 0.46), height * 0.42, tint)
	draw_circle(Vector2(width * 0.75, height * 0.60), height * 0.30, tint)
	draw_circle(Vector2(width * 0.38, height * 0.66), height * 0.26, tint)
	draw_circle(Vector2(width * 0.62, height * 0.66), height * 0.26, tint)
