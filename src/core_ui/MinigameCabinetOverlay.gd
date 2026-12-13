class_name MinigameCabinetOverlay
extends Control

var screen_rect := Rect2()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	if screen_rect.size.x < 4.0 or screen_rect.size.y < 4.0:
		return
	var x := screen_rect.position.x
	var y := screen_rect.position.y
	var w := screen_rect.size.x
	var h := screen_rect.size.y
	# Glass reflection
	draw_colored_polygon(PackedVector2Array([
		Vector2(x + w * 0.04, y + h * 0.02),
		Vector2(x + w * 0.31, y + h * 0.02),
		Vector2(x + w * 0.11, y + h * 0.44),
		Vector2(x + w * 0.02, y + h * 0.44),
	]), Color(1, 1, 1, 0.035))
	# Very quiet scanlines; they read as glass, not as a filter.
	var line_y := y + 3.0
	while line_y < y + h - 2.0:
		draw_line(Vector2(x + 2.0, line_y), Vector2(x + w - 2.0, line_y), Color(0, 0, 0, 0.018), 1.0)
		line_y += 4.0
	# Rounded screen corners: paint small wedges in the bezel colour.
	_corner_wedge(Vector2(x, y), 0.0)
	_corner_wedge(Vector2(x + w, y), PI * 0.5)
	_corner_wedge(Vector2(x + w, y + h), PI)
	_corner_wedge(Vector2(x, y + h), PI * 1.5)
	# Inner rim
	draw_rect(Rect2(x + 1.0, y + 1.0, w - 2.0, h - 2.0), Color(0, 0, 0, 0.36), false, 2.0)
	draw_line(Vector2(x + 12.0, y + 2.0), Vector2(x + w - 12.0, y + 2.0), Color(1, 1, 1, 0.12), 1.0)


func _corner_wedge(center: Vector2, start_angle: float) -> void:
	var radius := 10.0
	var points := PackedVector2Array([center])
	for index in 9:
		var angle := start_angle + PI * 0.5 * float(index) / 8.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(points, Color("#251B21"))
