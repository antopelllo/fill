class_name ClockFace
extends Control

var hour := 12
var minute := 0
var show_24h := false


func _ready() -> void:
	custom_minimum_size = Vector2(260, 260)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_time(new_hour: int, new_minute: int) -> void:
	hour = posmod(new_hour, 24)
	minute = clampi(new_minute, 0, 59)
	queue_redraw()


func set_show_24h(enabled: bool) -> void:
	show_24h = enabled
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.44
	draw_circle(center, radius, Color("#FFFFFF"))
	draw_arc(center, radius, 0.0, TAU, 64, FillTheme.TEAL_DEEP, 4.0, true)
	var font := FillTheme.bold_font()
	var font_size := 22
	# Baseline-Korrektur: draw_string setzt die Grundlinie, nicht die
	# Textmitte. Ohne diesen Ausgleich sitzen alle Ziffern zu hoch und die
	# Uhr wirkt schief (3/9 über der Mittellinie, 12/6 zu nah am Rand).
	var baseline_offset := (font.get_ascent(font_size) - font.get_descent(font_size)) * 0.5
	for index in 12:
		var angle := deg_to_rad(float(index) * 30.0 - 90.0)
		var direction := Vector2(cos(angle), sin(angle))
		var outer := center + direction * (radius - 8.0)
		var inner := center + direction * (radius - 22.0)
		draw_line(inner, outer, FillTheme.TEAL_DEEP, 3.0 if index % 3 == 0 else 1.5)
		var number := str(12 if index == 0 else index)
		var text_size := font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
		# Jede Ziffer bekommt denselben Abstand zur Innenkante der Skalenstriche.
		# Die halbe Ausdehnung hängt von der Richtung ab (12/6 sind hoch, 3/9 breit).
		var radial_half := absf(direction.x) * text_size.x * 0.5 + absf(direction.y) * text_size.y * 0.5
		var text_center := center + direction * (radius - 30.0 - radial_half)
		var text_pos := Vector2(text_center.x - text_size.x * 0.5, text_center.y + baseline_offset)
		draw_string(font, text_pos, number, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, FillTheme.TEAL_DEEP)
	if show_24h:
		var inner_font_size := 14
		var inner_baseline_offset := (font.get_ascent(inner_font_size) - font.get_descent(inner_font_size)) * 0.5
		for index in 12:
			var angle := deg_to_rad(float(index) * 30.0 - 90.0)
			var direction := Vector2(cos(angle), sin(angle))
			var number := str(24 if index == 0 else index + 12)
			var text_size := font.get_string_size(number, HORIZONTAL_ALIGNMENT_LEFT, -1, inner_font_size)
			var radial_half := absf(direction.x) * text_size.x * 0.5 + absf(direction.y) * text_size.y * 0.5
			var text_center := center + direction * (radius - 52.0 - radial_half)
			var text_pos := Vector2(text_center.x - text_size.x * 0.5, text_center.y + inner_baseline_offset)
			draw_string(font, text_pos, number, HORIZONTAL_ALIGNMENT_LEFT, -1, inner_font_size, FillTheme.MUTED)
	var minute_angle := deg_to_rad(float(minute) * 6.0 - 90.0)
	var hour_angle := deg_to_rad(float(hour % 12) * 30.0 + float(minute) * 0.5 - 90.0)
	var hour_end := center + Vector2(cos(hour_angle), sin(hour_angle)) * radius * 0.42
	var minute_end := center + Vector2(cos(minute_angle), sin(minute_angle)) * radius * 0.58
	draw_line(center, hour_end, FillTheme.INK, 9.0, true)
	draw_line(center, minute_end, FillTheme.TEAL, 6.0, true)
	draw_circle(center, 8.0, FillTheme.TEAL_DEEP)
