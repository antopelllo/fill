class_name HeartArt
extends Control

var filled := true


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(24, 22)


func _draw() -> void:
	var color := Color("#E54B5F") if filled else Color("#C9D5D9")
	var dark := color.darkened(0.22)
	var center := size * 0.5
	var left := center + Vector2(-5.0, -3.0)
	var right := center + Vector2(5.0, -3.0)
	draw_circle(left, 6.0, color)
	draw_circle(right, 6.0, color)
	draw_colored_polygon(PackedVector2Array([
		Vector2(center.x - 10.2, center.y - 2.0),
		Vector2(center.x + 10.2, center.y - 2.0),
		Vector2(center.x, center.y + 10.5),
	]), color)
	draw_arc(center + Vector2(0, 0.5), 10.0, 0.0, TAU, 28, dark, 1.5, true)
