class_name GameSun
extends Control

## Freundliche, gezeichnete Sonne für die Mini-Game-Hintergründe.
## Ersetzt die alte Zitronen-Grafik, damit der Himmel wie Himmel wirkt.

var sun_color := Color("#FFE36E")
var core_color := Color("#FFF6C4")
var ray_color := Color(1.0, 0.9, 0.45, 0.55)
var ray_count := 12
var ray_width := 4.0
var glow_strength := 0.16

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(140, 140)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	if radius <= 2.0:
		return
	# Weicher Lichthof
	for index in 3:
		var glow_radius := radius * (0.82 + float(index) * 0.18)
		var glow_alpha := glow_strength * (1.0 - float(index) * 0.28)
		draw_circle(center, glow_radius, Color(1.0, 0.92, 0.55, glow_alpha))
	# Langsam drehende Strahlen
	var spin := _time * 0.16
	for index in ray_count:
		var angle := spin + TAU * float(index) / float(ray_count)
		var direction := Vector2(cos(angle), sin(angle))
		var inner := center + direction * radius * 0.60
		var outer := center + direction * radius * 0.94
		draw_line(inner, outer, ray_color, ray_width, true)
	# Sonnenscheibe
	draw_circle(center, radius * 0.52, sun_color)
	draw_circle(center + Vector2(-radius * 0.10, -radius * 0.10), radius * 0.30, core_color)
	draw_arc(center, radius * 0.52, 0.0, TAU, 48, Color(0.95, 0.70, 0.15, 0.35), 2.0, true)
