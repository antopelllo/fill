class_name CodeStarRow
extends Control

## Drei Bewertungssterne für kurze Programme (gefüllt = erreicht).

const STAR_COLOR := Color("#FFC21A")
const STAR_EDGE := Color("#B87800")
const EMPTY_COLOR := Color(1, 1, 1, 0.55)
const EMPTY_EDGE := Color("#9DB2B9")

var filled := 0
var total := 3
var pop := 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(180, 56)


func set_filled(value: int) -> void:
	filled = clampi(value, 0, total)
	queue_redraw()


## Lässt die Sterne nacheinander aufploppen (bei reduzierter Bewegung sofort).
func animate_in(motion: bool) -> void:
	if not motion or not is_inside_tree():
		pop = 1.0
		queue_redraw()
		return
	pop = 0.0
	var tween := create_tween()
	tween.tween_method(func(value: float) -> void:
		pop = value
		queue_redraw()
	, 0.0, 1.0, 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	var slot := minf(size.y, size.x / float(total))
	var start_x := (size.x - slot * total) * 0.5
	for index in total:
		var center := Vector2(start_x + slot * (index + 0.5), size.y * 0.5)
		var local_pop := clampf(pop * float(total) - float(index) * 0.6, 0.0, 1.0)
		var radius := slot * 0.46 * (0.6 + 0.4 * local_pop)
		var is_filled := index < filled
		_draw_star(center, radius, STAR_COLOR if is_filled else EMPTY_COLOR, STAR_EDGE if is_filled else EMPTY_EDGE)


func _draw_star(center: Vector2, radius: float, fill: Color, edge: Color) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var angle := -PI * 0.5 + PI / 5.0 * index
		var r := radius if index % 2 == 0 else radius * 0.5
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, edge, 3.0, true)
