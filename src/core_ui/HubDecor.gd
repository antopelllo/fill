class_name HubDecor
extends Control

## Sanfter, heller Hintergrund für die Mini-Spiele-Auswahl.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color("#F6F8FA"))
	draw_circle(Vector2(size.x * 0.04, size.y * 0.10), size.y * 0.42, Color(0.45, 0.90, 0.88, 0.18))
	draw_circle(Vector2(size.x * 0.97, size.y * 0.86), size.y * 0.55, Color(1.0, 0.88, 0.36, 0.20))
	draw_circle(Vector2(size.x * 0.90, size.y * 0.04), size.y * 0.24, Color(1.0, 0.92, 0.60, 0.18))
	# Ein paar sehr leichte Punkte als Konfetti
	var points := [
		Vector2(0.18, 0.16), Vector2(0.30, 0.09), Vector2(0.55, 0.12),
		Vector2(0.80, 0.18), Vector2(0.14, 0.82), Vector2(0.42, 0.90),
		Vector2(0.72, 0.86), Vector2(0.90, 0.76),
	]
	for point in points:
		draw_circle(Vector2(size.x * point.x, size.y * point.y), 8.0, Color(0.10, 0.48, 0.52, 0.06))
