class_name SizeTapBoard
extends Control

## Zeichnet das Vorschul-Spiel „Groß, klein, dick, dünn“.
##
## Die Formen werden nicht als Texturen, sondern direkt gezeichnet. Dadurch
## bleiben Größen und Dicken exakt und die Motive sind auf jedem Bildschirm
## scharf. Die unsichtbaren Buttons für die Eingabe legt LessonShell darüber.

const OUTLINE := Color("#453836")
const PAPER := Color("#FFFDF6")
const BORDER := Color("#DCE8EB")

var shape := "dot"
var color_name := "teal"
var items: Array[Dictionary] = []
var image_path := ""

var _image: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_PASS
	clip_contents = false


func _draw() -> void:
	_draw_paper()
	if items.is_empty():
		return
	var accent := _accent()
	var dark := accent.darkened(0.22)
	var light := accent.lightened(0.38)
	for raw_item in items:
		if not (raw_item is Dictionary):
			continue
		var item := raw_item as Dictionary
		match shape:
			"bar":
				_draw_bar(item, accent, dark, light)
			"ring":
				_draw_ring(item, accent, dark, light)
			"image":
				_draw_image(item)
			_:
				_draw_dot(item, accent, dark, light)


func _draw_paper() -> void:
	var paper := StyleBoxFlat.new()
	paper.bg_color = PAPER
	paper.border_color = BORDER
	paper.border_width_left = 2
	paper.border_width_right = 2
	paper.border_width_top = 2
	paper.border_width_bottom = 2
	paper.corner_radius_top_left = 30
	paper.corner_radius_top_right = 30
	paper.corner_radius_bottom_left = 30
	paper.corner_radius_bottom_right = 30
	draw_style_box(paper, Rect2(Vector2.ZERO, size))


func _draw_dot(item: Dictionary, accent: Color, dark: Color, light: Color) -> void:
	var center := _center(item)
	var radius := maxf(4.0, float(item.get("size", 12.0)))
	# weicher Schatten
	draw_circle(center + Vector2(0.0, 3.0), radius + 2.0, Color(0.12, 0.18, 0.20, 0.12))
	# Outline und Körper
	draw_circle(center, radius + 2.5, OUTLINE)
	draw_circle(center, radius, dark)
	draw_circle(center - Vector2(radius * 0.10, radius * 0.14), radius * 0.90, accent)
	# Glanz
	draw_circle(center - Vector2(radius * 0.34, radius * 0.40), radius * 0.26, light)
	draw_circle(center - Vector2(radius * 0.44, radius * 0.50), radius * 0.10, Color.WHITE)


func _draw_bar(item: Dictionary, accent: Color, dark: Color, light: Color) -> void:
	var center := _center(item)
	var width := maxf(20.0, float(item.get("w", 200.0)))
	var height := maxf(3.0, float(item.get("h", 10.0)))
	var rect := Rect2(center - Vector2(width * 0.5, height * 0.5), Vector2(width, height))
	# Schatten
	_draw_capsule(Rect2(rect.position + Vector2(0.0, 3.0), rect.size), Color(0.12, 0.18, 0.20, 0.12))
	# Outline
	_draw_capsule(rect.grow(2.0), OUTLINE)
	# Körper mit leichter Tiefe
	_draw_capsule(rect, dark)
	_draw_capsule(Rect2(rect.position + Vector2(0.0, -1.0), rect.size - Vector2(0.0, 2.0)), accent)
	# Lichtkante und Schattenkante
	var inset := minf(height * 0.32, 6.0)
	var line_y := rect.position.y + maxf(1.0, inset)
	draw_line(Vector2(rect.position.x + height, line_y), Vector2(rect.end.x - height, line_y), light, maxf(1.0, height * 0.12))
	var shadow_y := rect.end.y - maxf(1.0, inset)
	draw_line(Vector2(rect.position.x + height, shadow_y), Vector2(rect.end.x - height, shadow_y), dark.darkened(0.12), maxf(1.0, height * 0.10))


func _draw_ring(item: Dictionary, accent: Color, dark: Color, light: Color) -> void:
	var center := _center(item)
	var radius := maxf(10.0, float(item.get("r", 32.0)))
	var thickness := maxf(2.0, float(item.get("t", 8.0)))
	# Schatten und Outline
	draw_arc(center + Vector2(0.0, 3.0), radius, 0.0, TAU, 64, Color(0.12, 0.18, 0.20, 0.12), thickness + 3.0, true)
	draw_arc(center, radius, 0.0, TAU, 64, OUTLINE, thickness + 3.0, true)
	draw_arc(center, radius, 0.0, TAU, 64, accent, thickness, true)
	# Glanzbogen oben links
	draw_arc(center, radius, -2.55, -1.15, 18, light, maxf(1.0, thickness * 0.30), true)


func _draw_image(item: Dictionary) -> void:
	var center := _center(item)
	var side := maxf(16.0, float(item.get("size", 48.0)))
	var rect := Rect2(center - Vector2(side * 0.5, side * 0.5), Vector2(side, side))
	# Schatten
	draw_set_transform(center + Vector2(0.0, side * 0.42), 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, side * 0.34, Color(0.12, 0.18, 0.20, 0.12))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var texture := _get_image()
	if texture != null:
		draw_texture_rect(texture, rect, false)


func _draw_capsule(rect: Rect2, color: Color) -> void:
	var radius := rect.size.y * 0.5
	if rect.size.x <= rect.size.y:
		draw_circle(rect.get_center(), radius, color)
		return
	draw_circle(Vector2(rect.position.x + radius, rect.position.y + radius), radius, color)
	draw_circle(Vector2(rect.end.x - radius, rect.position.y + radius), radius, color)
	draw_rect(Rect2(rect.position.x + radius, rect.position.y, rect.size.x - radius * 2.0, rect.size.y), color)


func _center(item: Dictionary) -> Vector2:
	return Vector2(float(item.get("x", 0.0)), float(item.get("y", 0.0)))


func _get_image() -> Texture2D:
	if _image == null and not image_path.is_empty() and ResourceLoader.exists(image_path):
		_image = load(image_path) as Texture2D
	return _image


func _accent() -> Color:
	match color_name:
		"orange":
			return Color("#F0A04B")
		"purple":
			return Color("#9670B0")
		"blue":
			return Color("#5C86C8")
		"red":
			return Color("#D63C3C")
		"green":
			return Color("#5CB85C")
		_:
			return Color("#0E8C99")
