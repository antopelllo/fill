class_name PaperGround
extends Control

## Boden-Streifen im Filzstift-Stil, endlos wiederholt und verschiebbar.
##
## `kind = "grass"`: Wiese mit Erde (Fill Flight, hier prallt Fill auf).
## `kind = "counter"`: Holztheke (Fill Catcher).
## Die Oberkante des Bodens liegt `surface` Pixel unter der Oberkante dieses
## Controls; darüber ragen nur Grashalme und Blumen.
##
## Zeichnung: `flight_ground.png` bzw. `catcher_counter.png` (MinigameArt)
## ersetzt die Code-Fassung und wird waagerecht gekachelt.

const TILE := 512.0
const GRASS := Color("#7CC36A")
const GRASS_DARK := Color("#3F8A45")
const EARTH := Color("#C89A69")
const EARTH_DARK := Color("#8F6440")
const FLOWERS := [Color("#F6A6B8"), Color("#FFD54F"), Color("#8ED8E8")]
const WOOD_TOP := Color("#E3B27A")
const WOOD := Color("#C38955")
const WOOD_DARK := Color("#7E5232")

@export var kind := "grass"
@export var surface := 22.0
## Waagerechte Verschiebung in Pixeln (wächst mit der Spielbewegung).
var scroll := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clip_contents = false


func set_scroll(value: float) -> void:
	scroll = value
	queue_redraw()


func art_slot() -> String:
	return "flight_ground" if kind == "grass" else "catcher_counter"


func _draw() -> void:
	if size.x < 4.0 or size.y < 4.0:
		return
	var custom := MinigameArt.custom(art_slot())
	if custom != null:
		_draw_custom(custom)
		return
	var shift := fposmod(scroll, TILE)
	var x := -shift - TILE
	while x < size.x + TILE:
		if kind == "grass":
			_draw_grass_tile(x)
		else:
			_draw_counter_tile(x)
		x += TILE


func _draw_custom(texture: Texture2D) -> void:
	# Die Zeichnung deckt das ganze Control ab (inkl. Grashalmen über `surface`).
	var height := size.y
	var width := height * float(texture.get_width()) / maxf(1.0, float(texture.get_height()))
	if width < 8.0:
		return
	var x := -fposmod(scroll, width)
	while x < size.x:
		draw_texture_rect(texture, Rect2(x, 0.0, width + 1.0, height), false)
		x += width


func _draw_grass_tile(x0: float) -> void:
	var top := surface
	# Erde mit welliger Grasnarbe; erster und letzter Punkt gleich hoch,
	# damit die Kacheln nahtlos aneinander passen.
	var ground := PackedVector2Array()
	var steps := 32
	for index in steps + 1:
		var t := float(index) / float(steps)
		ground.append(Vector2(x0 + t * TILE, top + sin(t * TAU * 3.0) * 2.0 + sin(t * TAU * 7.0) * 1.0))
	var earth := ground.duplicate()
	earth.append(Vector2(x0 + TILE, size.y + 2.0))
	earth.append(Vector2(x0, size.y + 2.0))
	draw_colored_polygon(earth, EARTH)
	# Buntstift-Schraffur in der Erde.
	var generator := PaperDraw.rng(9001)
	for index in 26:
		var hx := x0 + generator.randf_range(6.0, TILE - 18.0)
		var hy := generator.randf_range(top + 22.0, size.y - 8.0)
		draw_line(Vector2(hx, hy), Vector2(hx + 10.0, hy - 4.0), Color(EARTH_DARK, 0.35), 2.0, true)
	for index in 7:
		var stone := Vector2(x0 + generator.randf_range(20.0, TILE - 20.0), generator.randf_range(top + 26.0, size.y - 12.0))
		draw_circle(stone, generator.randf_range(3.0, 5.5), Color(EARTH_DARK, 0.45))
	# Grasband.
	var band := ground.duplicate()
	for index in range(steps, -1, -1):
		var t := float(index) / float(steps)
		band.append(Vector2(x0 + t * TILE, top + 15.0 + sin(t * TAU * 4.0) * 1.5))
	draw_colored_polygon(band, GRASS)
	PaperDraw.marker(self, ground, GRASS_DARK, 2.6)
	# Grashalme und ein paar Blumen ragen über die Kante.
	for index in 22:
		var gx := x0 + 10.0 + float(index) * (TILE - 20.0) / 21.0 + generator.randf_range(-6.0, 6.0)
		var height := generator.randf_range(8.0, 18.0)
		var lean := generator.randf_range(-4.0, 4.0)
		draw_line(Vector2(gx, top + 4.0), Vector2(gx + lean, top - height), GRASS_DARK, 2.2, true)
		draw_line(Vector2(gx + 4.0, top + 4.0), Vector2(gx + 4.0 + lean * 0.5, top - height * 0.6), GRASS_DARK, 1.8, true)
	for index in 3:
		var fx := x0 + 70.0 + float(index) * 170.0 + generator.randf_range(-20.0, 20.0)
		var center := Vector2(fx, top - 14.0)
		draw_line(Vector2(fx, top + 4.0), center, GRASS_DARK, 2.0, true)
		var petal: Color = FLOWERS[index % FLOWERS.size()]
		for leaf in 5:
			var angle := TAU * float(leaf) / 5.0
			draw_circle(center + Vector2(cos(angle), sin(angle)) * 5.0, 4.2, petal)
		draw_circle(center, 3.2, Color("#FFF3B0"))


func _draw_counter_tile(x0: float) -> void:
	var top := surface
	var board := 16.0
	# Thekenplatte und Front aus Holzbrettern.
	draw_rect(Rect2(x0, top, TILE + 1.0, board), WOOD_TOP)
	draw_rect(Rect2(x0, top + board, TILE + 1.0, size.y - top - board + 2.0), WOOD)
	draw_rect(Rect2(x0, top + board, TILE + 1.0, 5.0), Color(WOOD_DARK, 0.3))
	PaperDraw.marker(self, PaperDraw.wobble_line(Vector2(x0, top), Vector2(x0 + TILE, top), 77, 0.8), WOOD_DARK, 2.6)
	PaperDraw.marker(self, PaperDraw.wobble_line(Vector2(x0, top + board), Vector2(x0 + TILE, top + board), 78, 0.8), WOOD_DARK, 2.2)
	var generator := PaperDraw.rng(3131)
	for plank in 4:
		var px := x0 + float(plank) * TILE / 4.0
		PaperDraw.marker(self, PaperDraw.wobble_line(Vector2(px, top + board + 2.0), Vector2(px, size.y), 90 + plank, 0.9), Color(WOOD_DARK, 0.7), 2.0)
		# Holzmaserung.
		for grain in 3:
			var gy := top + board + generator.randf_range(14.0, maxf(16.0, size.y - top - board - 10.0))
			var gx := px + generator.randf_range(14.0, TILE / 4.0 - 50.0)
			draw_arc(Vector2(gx + 18.0, gy), 18.0, PI * 1.1, PI * 1.9, 8, Color(WOOD_DARK, 0.35), 1.6, true)
