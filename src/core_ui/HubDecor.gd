class_name HubDecor
extends Control

## Hintergrund der Mini-Spiele- und Klassenauswahl im Heft-Look: Karopapier mit rotem
## Heftrand und ein paar Filzstift-Kritzeleien – passend zum Karo-Himmel der
## Spiele, den Spielkarten (`GameCard`) und dem Stickerbuch.

const PAPER := Color("#FFFAEC")
const GRID := 32.0
const GRID_COLOR := Color(0.47, 0.62, 0.80, 0.24)

## Kästchengröße; 32 = Karopapier, 16 = feines Rechenpapier (Code-Reise, FillCode).
@export var grid_size := GRID
@export var grid_color := GRID_COLOR
## Die Standard-Kritzeleien (Sonne, Spirale, Herz …) zeichnen; die
## Führerschein-Reisen bringen ihre eigenen mit (`JourneyDecor`).
@export var show_doodles := true
const MARGIN_LINE := Color(0.86, 0.36, 0.36, 0.38)
## Kritzeleien: Art, relative Position, Größe, Farbe.
const DOODLES := [
	["sun", Vector2(0.62, 0.075), 40.0, Color("#F2A33A")],
	["spiral", Vector2(0.80, 0.085), 30.0, Color("#6FA8DC")],
	["star", Vector2(0.48, 0.21), 22.0, Color("#7CC08A")],
	["heart", Vector2(0.03, 0.93), 30.0, Color("#E57B8C")],
	["flower", Vector2(0.20, 0.955), 30.0, Color("#E57B8C")],
	["star", Vector2(0.975, 0.92), 28.0, Color("#F2A33A")],
]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), PAPER)
	var grid := maxf(4.0, grid_size)
	var x := fmod(size.x * 0.5, grid)
	while x < size.x:
		draw_line(Vector2(x, 0), Vector2(x, size.y), grid_color, 1.0)
		x += grid
	var y := grid * 0.5
	while y < size.y:
		draw_line(Vector2(0, y), Vector2(size.x, y), grid_color, 1.0)
		y += grid
	# Roter Heftrand links wie im Schulheft.
	draw_line(Vector2(20, 0), Vector2(20, size.y), MARGIN_LINE, 2.0)
	# Leichter Papierschatten an den Rändern.
	for index in 6:
		var alpha := 0.035 * float(6 - index) / 6.0
		var inset := float(index) * 6.0
		draw_rect(Rect2(Vector2(inset, inset), size - Vector2(inset, inset) * 2.0), Color(0.45, 0.32, 0.12, alpha), false, 6.0)
	if not show_doodles:
		return
	var index := 0
	for doodle in DOODLES:
		var at := Vector2(size.x, size.y) * (doodle[1] as Vector2)
		_draw_doodle(str(doodle[0]), at, float(doodle[2]), doodle[3] as Color, 30 + index)
		index += 1


func _draw_doodle(kind: String, center: Vector2, s: float, color: Color, seed_value: int) -> void:
	var ink := Color(color, 0.7)
	match kind:
		"star":
			var star := PaperDraw.star_points(center, s * 0.5)
			draw_colored_polygon(star, Color(color, 0.22))
			PaperDraw.marker(self, star, ink, 2.2)
		"heart":
			var heart := PaperDraw.heart_points(center, s)
			draw_colored_polygon(heart, Color(color, 0.25))
			PaperDraw.marker(self, heart, ink, 2.2)
		"spiral":
			PaperDraw.marker(self, PaperDraw.spiral_points(center, s), ink, 2.0)
		"flower":
			for petal in 5:
				var angle := TAU * petal / 5.0
				PaperDraw.marker(self, PaperDraw.circle_points(center + Vector2(cos(angle), sin(angle)) * s * 0.26, s * 0.16, seed_value + petal), ink, 1.8)
			draw_circle(center, s * 0.11, Color("#F6C945", 0.9))
		"sun":
			PaperDraw.marker(self, PaperDraw.circle_points(center, s * 0.22, seed_value), ink, 2.2)
			draw_circle(center, s * 0.2, Color(color, 0.25))
			for ray in 9:
				var angle := TAU * ray / 9.0 + 0.2
				var dir := Vector2(cos(angle), sin(angle))
				draw_line(center + dir * s * 0.32, center + dir * s * 0.48, ink, 2.0, true)


## Spiel-Foto wie ein eingeklebtes Polaroid: weißer Rand, Schatten,
## Filzstift-Kontur und ein Klebestreifen oben.
class Photo extends Control:
	var texture: Texture2D
	var tape_color := Color("#F6C945")
	var seed_value := 1
	## Breite des weißen Rands.
	const FRAME := 7.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		if size.x < 20.0 or size.y < 20.0:
			return
		var rect := Rect2(Vector2(2, 6), size - Vector2(6, 12))
		var outline := PaperDraw.torn_rect(rect, seed_value, 0.8)
		var shadow := PackedVector2Array()
		for point in outline:
			shadow.append(point + Vector2(3, 5))
		draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.22))
		draw_colored_polygon(outline, Color("#FFFFFF"))
		var inner := rect.grow(-FRAME)
		if texture != null:
			draw_texture_rect_region(texture, inner, _cover_region(texture, inner.size))
		draw_rect(inner, Color(GameCard.PRINT, 0.25), false, 1.0)
		PaperDraw.marker(self, PaperDraw.wobble_rect(rect, seed_value + 3, 0.7, 6.0), Color(GameCard.PRINT, 0.55), 1.8)
		_draw_tape(Vector2(rect.get_center().x, rect.position.y + 1.0))

	## Ausschnitt der Textur, der die Fläche füllt (wie „cover“).
	func _cover_region(tex: Texture2D, target: Vector2) -> Rect2:
		var source := Vector2(tex.get_width(), tex.get_height())
		var scale_value := maxf(target.x / source.x, target.y / source.y)
		var visible := target / scale_value
		return Rect2((source - visible) * 0.5, visible)

	func _draw_tape(at: Vector2) -> void:
		var tape_size := Vector2(84, 24)
		var angle := -0.05 if seed_value % 2 == 0 else 0.06
		draw_set_transform(at, angle, Vector2.ONE)
		var polygon := PaperDraw.tape_polygon(tape_size, seed_value * 5 + 2)
		var shifted := PackedVector2Array()
		for point in polygon:
			shifted.append(point - tape_size * 0.5)
		draw_colored_polygon(shifted, Color(tape_color, 0.62))
		var sx := -tape_size.x * 0.5 + 6.0
		while sx < tape_size.x * 0.5 - 10.0:
			draw_line(Vector2(sx, tape_size.y * 0.5 - 2.0), Vector2(sx + 10.0, -tape_size.y * 0.5 + 2.0), Color(1, 1, 1, 0.25), 3.0, true)
			sx += 15.0
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
