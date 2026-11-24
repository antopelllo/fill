class_name DailyRing
extends Control

var value: float = 0.0
var max_value: float = 3.0
var ring_color: Color = FillTheme.TEAL_STRONG
var track_color: Color = Color("#DDF4F7")
var ring_width: float = 14.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(150, 150)


func set_progress(new_value: float, new_max: float = -1.0) -> void:
	if new_max > 0.0:
		max_value = new_max
	value = clampf(new_value, 0.0, max_value)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5 - ring_width * 0.5 - 2.0
	if radius <= 4.0:
		return
	draw_arc(center, radius, 0.0, TAU, 96, track_color, ring_width, true)
	if max_value <= 0.0:
		return
	var ratio := clampf(value / max_value, 0.0, 1.0)
	if ratio <= 0.0:
		return
	var start := -PI * 0.5
	var end := start + TAU * ratio
	draw_arc(center, radius, start, end, 96, ring_color, ring_width, true)
