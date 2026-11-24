class_name CatcherDecor
extends Control

## Bühne für Fill Catcher: Marktstand mit Zeltdach, Korb und Gläsern.
## Wird hinter dem GameArea gezeichnet und nimmt keine Eingaben an.

const PINK := Color("#F3A9BA")
const CREAM := Color("#FFF5E8")
const WOOD := Color("#8A5A3B")
const WOOD_LIGHT := Color("#C98B5C")
const GLASS := Color(0.78, 0.95, 0.94, 0.30)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x < 20.0 or size.y < 20.0:
		return
	_draw_awning()
	_draw_jars()
	_draw_basket()


func _draw_awning() -> void:
	var stripe := 86.0
	var count := int(ceil(size.x / stripe))
	for index in count:
		var x := float(index) * stripe
		var color := PINK if index % 2 == 0 else CREAM
		draw_rect(Rect2(x, 0, stripe + 1.0, 29.0), color)
		draw_circle(Vector2(x + stripe * 0.5, 29.0), stripe * 0.5, color)
		draw_rect(Rect2(x, 26.0, stripe + 1.0, 3.0), Color(0.22, 0.10, 0.06, 0.10))
	draw_rect(Rect2(0, 0, size.x, 3.0), Color(1, 1, 1, 0.26))
	# Kleine Lichterkette unter dem Zeltdach
	for index in 7:
		var x := size.x * (0.10 + float(index) * 0.135)
		draw_circle(Vector2(x, 43.0), 4.0, Color(1.0, 0.92, 0.55, 0.55))


func _draw_jars() -> void:
	_draw_jar(Vector2(72.0, 190.0))
	_draw_jar(Vector2(size.x - 142.0, 246.0))
	_draw_jar(Vector2(size.x - 104.0, 360.0))


func _draw_jar(at: Vector2) -> void:
	var jar := Rect2(at.x, at.y, 70.0, 104.0)
	draw_rect(jar, GLASS)
	draw_rect(jar, Color(1, 1, 1, 0.42), false, 2.0)
	draw_rect(Rect2(jar.position.x - 5.0, jar.position.y - 10.0, jar.size.x + 10.0, 12.0), WOOD)
	draw_rect(Rect2(jar.position.x + 6.0, jar.position.y + 8.0, jar.size.x - 12.0, 8.0), Color(1, 1, 1, 0.25))
	var candy := PackedVector2Array()
	var center := jar.get_center()
	for index in 10:
		var angle := -PI * 0.5 + PI * float(index) / 5.0
		var radius := 15.0 if index % 2 == 0 else 7.0
		candy.append(center + Vector2(cos(angle), sin(angle)) * radius)
	draw_colored_polygon(candy, Color("#FFD54F"))


func _draw_basket() -> void:
	var width := minf(300.0, size.x * 0.28)
	var basket := Rect2(size.x * 0.5 - width * 0.5, size.y - 106.0, width, 54.0)
	# Schatten
	var shadow := PackedVector2Array()
	for index in 24:
		var angle := TAU * float(index) / 24.0
		shadow.append(Vector2(
			size.x * 0.5 + cos(angle) * width * 0.50,
			size.y - 37.0 + sin(angle) * width * 0.11
		))
	draw_colored_polygon(shadow, Color(0.0, 0.0, 0.0, 0.17))
	# Korb
	var bowl := PackedVector2Array([
		Vector2(basket.position.x + 8.0, basket.position.y),
		Vector2(basket.end.x - 8.0, basket.position.y),
		Vector2(basket.end.x - 22.0, basket.end.y),
		Vector2(basket.position.x + 22.0, basket.end.y),
	])
	draw_colored_polygon(bowl, WOOD)
	for index in 6:
		var t := float(index) / 5.0
		var top := Vector2(lerpf(basket.position.x + 10.0, basket.end.x - 10.0, t), basket.position.y + 1.0)
		var bottom := Vector2(lerpf(basket.position.x + 24.0, basket.end.x - 24.0, t), basket.end.y - 1.0)
		draw_line(top, bottom, Color(0.36, 0.18, 0.09, 0.35), 2.0, true)
	draw_rect(Rect2(basket.position.x, basket.position.y - 7.0, basket.size.x, 9.0), WOOD_LIGHT)
	draw_rect(Rect2(basket.position.x, basket.position.y - 7.0, basket.size.x, 9.0), Color(0.35, 0.17, 0.08, 0.35), false, 2.0)
