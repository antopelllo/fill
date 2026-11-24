class_name FlightDecor
extends Control

## Himmel-Deko für Fill Flight: Heißluftballon und ein paar Vögel.
## Bewusst ruhig, damit die Röhren und Fill die Hauptrolle behalten.

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	_draw_balloon(Vector2(size.x * 0.86, size.y * 0.25 + sin(_time * 0.55) * 7.0))
	_draw_bird(Vector2(size.x * 0.24, size.y * 0.16 + sin(_time * 0.9) * 2.0), 0.8)
	_draw_bird(Vector2(size.x * 0.31, size.y * 0.21 + sin(_time * 0.7 + 1.0) * 2.0), 0.55)
	_draw_bird(Vector2(size.x * 0.68, size.y * 0.12 + sin(_time * 0.8 + 2.0) * 2.0), 0.45)


func _draw_balloon(center: Vector2) -> void:
	var radius := 46.0
	var envelope := PackedVector2Array()
	for index in 24:
		var angle := TAU * float(index) / 24.0
		var x := cos(angle) * radius
		var y := sin(angle) * radius * 1.10
		if y > radius * 0.45:
			y = radius * 0.45 + (y - radius * 0.45) * 0.60
		envelope.append(center + Vector2(x, y))
	draw_colored_polygon(envelope, Color("#F6A6B8"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-radius, radius * 0.25),
		center + Vector2(0, radius * 0.50),
		center + Vector2(0, -radius * 1.10),
		center + Vector2(-radius * 0.72, -radius * 0.65),
	]), Color("#FFE36E"))
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(radius, radius * 0.25),
		center + Vector2(0, radius * 0.50),
		center + Vector2(0, -radius * 1.10),
		center + Vector2(radius * 0.72, -radius * 0.65),
	]), Color("#C95C6E"))
	draw_arc(center, radius * 1.02, 0.0, TAU, 36, Color(0.35, 0.12, 0.08, 0.25), 2.0, true)
	# Korb und Seile
	var basket_y := center.y + radius * 1.25
	draw_line(center + Vector2(-radius * 0.44, radius * 0.55), Vector2(center.x - 15, basket_y), Color(0.30, 0.18, 0.08, 0.8), 2.0, true)
	draw_line(center + Vector2(radius * 0.44, radius * 0.55), Vector2(center.x + 15, basket_y), Color(0.30, 0.18, 0.08, 0.8), 2.0, true)
	draw_rect(Rect2(center.x - 18, basket_y, 36, 21), Color("#8A5A3B"))
	draw_rect(Rect2(center.x - 18, basket_y, 36, 5), Color("#C98B5C"))
	draw_rect(Rect2(center.x - 18, basket_y, 36, 21), Color(0.35, 0.17, 0.08, 0.5), false, 2.0)


func _draw_bird(center: Vector2, scale_value: float) -> void:
	var size_value := 16.0 * scale_value
	var color := Color(0.16, 0.38, 0.42, 0.48)
	draw_arc(center + Vector2(-size_value * 0.5, 0), size_value * 0.55, PI * 0.15, PI * 0.95, 12, color, 2.0, true)
	draw_arc(center + Vector2(size_value * 0.5, 0), size_value * 0.55, PI * 0.05, PI * 0.85, 12, color, 2.0, true)
