class_name GardenPaths
extends Control

var _paths: Array[Dictionary] = []
var _stones: Array[Vector2] = []


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_paths(paths: Array[Dictionary]) -> void:
	_paths = paths.duplicate(true)
	_stones.clear()
	for entry in _paths:
		var from: Vector2 = entry.get("from", Vector2.ZERO)
		var to: Vector2 = entry.get("to", Vector2.ZERO)
		var distance := from.distance_to(to)
		var steps := maxi(1, int(distance / 26.0))
		for index in range(0, steps + 1):
			var t := float(index) / float(steps)
			var side := sin(t * PI) * 12.0
			var point := from.lerp(to, t) + Vector2(0, -side)
			_stones.append(point)
	queue_redraw()


func _draw() -> void:
	for point in _stones:
		draw_circle(point + Vector2(0, 3), 7.0, Color(0.20, 0.40, 0.30, 0.18))
		draw_circle(point, 6.0, Color("#E6D4A4"))
		draw_circle(point + Vector2(-1, -1), 3.0, Color("#F3E5BE"))
