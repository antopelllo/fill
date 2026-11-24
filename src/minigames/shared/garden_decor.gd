class_name GardenDecor
extends Control

## Seitliche Garten-Deko für Lemon Jump. Liegt hinter der Spielfläche
## und gibt dem Endlos-Hüpfer einen eigenen, ruhigen Bilderrahmen.

const LEAF_DARK := Color("#3E9E54")
const LEAF := Color("#6FCE78")
const LEAF_LIGHT := Color("#A9E58D")
const STEM := Color("#2E7D46")
const FLOWER := Color("#F6A6B8")
const FLOWER_LIGHT := Color("#FFD3DC")
const CENTER := Color("#FFD54F")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 40.0:
		return
	_draw_side_garden(1.0)
	_draw_side_garden(-1.0)
	_draw_butterfly(Vector2(size.x * 0.22, size.y * 0.20))
	_draw_butterfly(Vector2(size.x * 0.79, size.y * 0.31))


func _draw_side_garden(direction: float) -> void:
	var x := 30.0 if direction > 0.0 else size.x - 30.0
	var stem_color := STEM
	var base_y := size.y + 20.0
	# Zwei große Blattstängel
	for index in 3:
		var offset := float(index) * 26.0
		var start := Vector2(x + direction * offset, base_y)
		var end := Vector2(x + direction * (offset + 30.0), base_y - 230.0 - float(index) * 34.0)
		draw_line(start, end, stem_color, 5.0, true)
		_draw_leaf(end + Vector2(direction * 28.0, 18.0), 56.0 - float(index) * 6.0, 24.0 - float(index) * 2.0, direction * 0.55, LEAF)
		_draw_leaf(end + Vector2(-direction * 14.0, 80.0), 48.0, 20.0, -direction * 0.55, LEAF_LIGHT)
	# Blüten am unteren Rand
	for index in 2:
		var flower_center := Vector2(x + direction * (20.0 + float(index) * 34.0), size.y - 70.0 - float(index) * 42.0)
		_draw_flower(flower_center, 20.0 - float(index) * 3.0)
	# Ein paar Grashalme
	for index in 6:
		var gx := x + direction * float(index) * 9.0
		var top := Vector2(gx + direction * 8.0, size.y - 25.0 - float(index) * 11.0)
		draw_line(Vector2(gx, size.y - 4.0), top, STEM, 2.0, true)


func _draw_leaf(center: Vector2, length: float, width: float, angle: float, color: Color) -> void:
	var points := PackedVector2Array()
	for index in 12:
		var t := float(index) / 12.0 * TAU
		var along := cos(t) * length * 0.5
		var across := sin(t) * width * 0.5
		var rotated := Vector2(along, across).rotated(angle)
		points.append(center + rotated)
	draw_colored_polygon(points, color)
	draw_line(center - Vector2(cos(angle), sin(angle)) * length * 0.5, center + Vector2(cos(angle), sin(angle)) * length * 0.5, color.darkened(0.22), 2.0, true)


func _draw_flower(center: Vector2, radius: float) -> void:
	for index in 6:
		var angle := TAU * float(index) / 6.0
		var petal := center + Vector2(cos(angle), sin(angle)) * radius * 0.55
		draw_circle(petal, radius * 0.55, FLOWER)
		draw_circle(petal + Vector2(-radius * 0.12, -radius * 0.12), radius * 0.22, FLOWER_LIGHT)
	draw_circle(center, radius * 0.42, CENTER)
	draw_circle(center + Vector2(-radius * 0.08, -radius * 0.08), radius * 0.15, Color(1, 1, 1, 0.6))


func _draw_butterfly(center: Vector2) -> void:
	draw_circle(center + Vector2(-9, -2), 8.0, Color("#F6A6B8"))
	draw_circle(center + Vector2(9, -2), 8.0, Color("#F6A6B8"))
	draw_circle(center + Vector2(-7, 6), 5.0, Color("#FFD3DC"))
	draw_circle(center + Vector2(7, 6), 5.0, Color("#FFD3DC"))
	draw_line(center + Vector2(0, -7), center + Vector2(0, 8), Color("#5A3A22"), 2.0, true)
	draw_circle(center + Vector2(-8, -3), 2.0, Color(1, 1, 1, 0.7))
	draw_circle(center + Vector2(8, -3), 2.0, Color(1, 1, 1, 0.7))
