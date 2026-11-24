class_name ClockFace
extends Control

var hour := 12
var minute := 0


func _ready() -> void:
	custom_minimum_size = Vector2(260, 260)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_time(new_hour: int, new_minute: int) -> void:
	hour = clampi(new_hour, 1, 12)
	minute = clampi(new_minute, 0, 59)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.44
	draw_circle(center, radius, Color("#FFFFFF"))
	draw_arc(center, radius, 0.0, TAU, 64, FillTheme.TEAL_DEEP, 4.0, true)
	for index in 12:
		var angle := deg_to_rad(float(index) * 30.0 - 90.0)
		var outer := center + Vector2(cos(angle), sin(angle)) * (radius - 8.0)
		var inner := center + Vector2(cos(angle), sin(angle)) * (radius - 22.0)
		draw_line(inner, outer, FillTheme.TEAL_DEEP, 3.0 if index % 3 == 0 else 1.5)
		var number := str(12 if index == 0 else index)
		var text_size := FillTheme.bold_font().get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, 22)
		var text_pos := center + Vector2(cos(angle), sin(angle)) * (radius - 46.0) - text_size * 0.5
		draw_string(FillTheme.bold_font(), text_pos, number, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, FillTheme.TEAL_DEEP)
	var minute_angle := deg_to_rad(float(minute) * 6.0 - 90.0)
	var hour_angle := deg_to_rad(float(hour % 12) * 30.0 + float(minute) * 0.5 - 90.0)
	var hour_end := center + Vector2(cos(hour_angle), sin(hour_angle)) * radius * 0.5
	var minute_end := center + Vector2(cos(minute_angle), sin(minute_angle)) * radius * 0.78
	draw_line(center, hour_end, FillTheme.INK, 9.0, true)
	draw_line(center, minute_end, FillTheme.TEAL, 6.0, true)
	draw_circle(center, 8.0, FillTheme.TEAL_DEEP)
