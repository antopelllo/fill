@tool
class_name HomeCard
extends Control

## Zeichnet ein Stück Papier hinter einem Hauptmenü-Knopf:
## - "index": Karteikarte mit Linien, rotem Kopfstrich und Klebestreifen
##   in der Fachfarbe (Fächer),
## - "note": großer gelber Notizzettel mit zwei Klebestreifen (Weiter lernen),
## - "postit": Haftnotiz mit Eselsohr (Wimmelwelt).
## Die Knöpfe selbst (HomeSignOverlay, HomeNameTag) liegen darüber und
## bleiben im Editor frei verschiebbar.

@export_enum("index", "note", "postit") var kind := "index":
	set(value):
		kind = value
		queue_redraw()
@export var paper_color := Color("#FFFDF6"):
	set(value):
		paper_color = value
		queue_redraw()
@export var tape_color := Color("#F6C945"):
	set(value):
		tape_color = value
		queue_redraw()
@export var tilt_degrees := 0.0:
	set(value):
		tilt_degrees = value
		queue_redraw()
@export var seed_value := 1:
	set(value):
		seed_value = value
		queue_redraw()
## Hervorhebung (z. B. „als Nächstes dran“): lila Textmarker-Hof.
@export var highlighted := false:
	set(value):
		highlighted = value
		queue_redraw()

const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const LINE_BLUE := Color(0.47, 0.62, 0.80, 0.30)
const HEAD_RED := Color(0.86, 0.36, 0.36, 0.50)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var center := size * 0.5
	draw_set_transform(center, deg_to_rad(tilt_degrees), Vector2.ONE)
	var rect := Rect2(-center, size)
	if highlighted:
		var glow := rect.grow(10.0)
		draw_style_box(_glow_style(), glow)
	var outline := PaperDraw.torn_rect(rect, seed_value, 1.0)
	var drop := PackedVector2Array()
	for point in outline:
		drop.append(point + Vector2(4, 6))
	draw_colored_polygon(drop, Color(0.18, 0.12, 0.05, 0.22))
	draw_colored_polygon(outline, paper_color)
	match kind:
		"index":
			var y := rect.position.y + 46.0
			draw_line(Vector2(rect.position.x + 6.0, y - 10.0), Vector2(rect.end.x - 6.0, y - 10.0), HEAD_RED, 2.0)
			while y < rect.end.y - 8.0:
				draw_line(Vector2(rect.position.x + 6.0, y + 14.0), Vector2(rect.end.x - 6.0, y + 14.0), LINE_BLUE, 1.2)
				y += 24.0
		"note":
			# Leicht dunklere untere Kante, wie ein angeklebter Zettel.
			draw_rect(Rect2(rect.position.x + 2.0, rect.end.y - 10.0, rect.size.x - 4.0, 8.0), Color(0.75, 0.55, 0.0, 0.10))
		"postit":
			var fold := 26.0
			var corner := PackedVector2Array([rect.end - Vector2(fold, 0.0), rect.end, rect.end - Vector2(0.0, fold)])
			draw_colored_polygon(PackedVector2Array([rect.end - Vector2(fold, 0.0), rect.end - Vector2(0.0, fold), rect.end - Vector2(fold, fold) * 0.92]), paper_color.darkened(0.12))
			draw_colored_polygon(corner, Color(0.98, 0.97, 0.93))
	PaperDraw.marker(self, PaperDraw.wobble_rect(rect, seed_value + 9, 0.9, 6.0), Color(PRINT, 0.55), 1.8)
	if kind == "note":
		_tape(rect.position + Vector2(22, 4), -0.55, 0)
		_tape(Vector2(rect.end.x - 22, rect.position.y + 4), 0.55, 1)
	else:
		_tape(Vector2(0.0, rect.position.y + 2.0), -0.04 + 0.03 * float(seed_value % 3), 0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _glow_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.55, 0.45, 0.90, 0.20)
	style.set_corner_radius_all(18)
	style.anti_aliasing = true
	return style


func _tape(at: Vector2, angle: float, index: int) -> void:
	var tape_size := Vector2(84, 24) if kind == "note" else Vector2(70, 22)
	var base := Transform2D(deg_to_rad(tilt_degrees), size * 0.5)
	draw_set_transform_matrix(base * Transform2D(angle, at))
	var polygon := PaperDraw.tape_polygon(tape_size, seed_value * 5 + index)
	var shifted := PackedVector2Array()
	for point in polygon:
		shifted.append(point - tape_size * 0.5)
	draw_colored_polygon(shifted, Color(tape_color, 0.66))
	var sx := -tape_size.x * 0.5 + 6.0
	while sx < tape_size.x * 0.5 - 10.0:
		draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 9.0, -tape_size.y * 0.5 + 2.0), Color(1, 1, 1, 0.25), 3.0, true)
		sx += 14.0
	draw_set_transform(size * 0.5, deg_to_rad(tilt_degrees), Vector2.ONE)
