class_name CodeBoardArt
extends RefCounted

## Zeichnungen für das FillCode-Spielfeld im Heft-Look: Buntstift-Felder,
## Filzstift-Konturen, Garten und Winter. Alles wird im Code gezeichnet
## (MIT); nur Zitrone, Schlüssel und Fill sind eingescannte Handzeichnungen.
## Jede Funktion bekommt die Zelle (`rect`) und die Zellgröße (`cs`).

const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const PAPER := Color("#FFFCF2")

const GRASS := [Color("#E2F0CD"), Color("#D6EABE")]
const GRASS_HATCH := Color(0.49, 0.71, 0.36, 0.40)
const SNOW := [Color("#F4F8FC"), Color("#E7F0F8")]
const SNOW_HATCH := Color(0.55, 0.70, 0.84, 0.35)
const SNOW_DOT := Color("#9DB8D2")

const BUSH := Color("#8FCB7F")
const BUSH_WINTER := Color("#A3C4AC")
const BUSH_LINE := Color("#3E7A4A")
const ROCK := Color("#C7C0B4")
const ROCK_WINTER := Color("#C9D0DA")
const WATER := Color("#9DD5EF")
const WATER_LINE := Color("#2F7FA8")
const ICE := Color("#E2F4FC")
const ICE_LINE := Color("#6FAED4")
const LEMONADE := Color("#FFE680")
const WOOD := Color("#D2A56C")
const WOOD_DARK := Color("#8A6034")
const FOX := Color("#FBFDFF")
const FOX_LINE := Color("#55779E")


static func width(cs: float) -> float:
	return clampf(cs * 0.03, 2.0, 3.4)


# ------------------------------------------------------------ Grundformen

static func ellipse_points(center: Vector2, radii: Vector2, seed_value: int = 1, amplitude: float = 0.03, rotation: float = 0.0) -> PackedVector2Array:
	var points := PackedVector2Array()
	var generator := PaperDraw.rng(seed_value)
	var phase := generator.randf() * TAU
	var wobble := amplitude * minf(radii.x, radii.y)
	for index in 40:
		var angle := TAU * float(index) / 40.0
		var r := 1.0 + sin(phase + angle * 3.0) * amplitude * 0.6
		var local := Vector2(cos(angle) * radii.x * r, sin(angle) * radii.y * r)
		local += Vector2(cos(angle), sin(angle)) * sin(phase * 2.0 + angle * 5.0) * wobble * 0.3
		points.append(center + local.rotated(rotation))
	return points


static func closed(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	if not result.is_empty():
		result.append(result[0])
	return result


## Gefüllte Form mit Filzstift-Rand.
static func shape(c: CanvasItem, points: PackedVector2Array, fill: Color, line: Color, line_width: float) -> void:
	if points.size() < 3:
		return
	# Verdrehte Formen nur umranden statt eine Fehlermeldung zu werfen.
	if not Geometry2D.triangulate_polygon(points).is_empty():
		c.draw_colored_polygon(points, fill)
	PaperDraw.marker(c, closed(points), line, line_width)


static func shadow(c: CanvasItem, center: Vector2, radii: Vector2) -> void:
	c.draw_colored_polygon(ellipse_points(center, radii, 3, 0.0), Color(0.23, 0.17, 0.08, 0.13))


## Buntstift-Schraffur (45°) in einem Rechteck.
static func hatch_rect(c: CanvasItem, rect: Rect2, color: Color, spacing: float, line_width: float = 1.4) -> void:
	var h := rect.size.y
	var t := spacing * 0.5
	while t < rect.size.x + h:
		var a := Vector2(rect.position.x + t, rect.position.y)
		var b := Vector2(rect.position.x + t - h, rect.end.y)
		if a.x > rect.end.x:
			a = Vector2(rect.end.x, rect.position.y + (a.x - rect.end.x))
		if b.x < rect.position.x:
			b = Vector2(rect.position.x, rect.end.y - (rect.position.x - b.x))
		if a.y < b.y:
			c.draw_line(a, b, color, line_width, true)
		t += spacing


## Buntstift-Schraffur in einer Ellipse.
static func hatch_ellipse(c: CanvasItem, center: Vector2, radii: Vector2, color: Color, spacing: float, line_width: float = 1.4) -> void:
	var direction := Vector2(1, -1).normalized()
	var normal := Vector2(1, 1).normalized()
	var reach := maxf(radii.x, radii.y)
	var d := -reach + spacing * 0.5
	while d < reach:
		# Schnitt der Linie center + normal*d + direction*s mit der Ellipse.
		var p := normal * d
		var qa := pow(direction.x / radii.x, 2) + pow(direction.y / radii.y, 2)
		var qb := 2.0 * (p.x * direction.x / (radii.x * radii.x) + p.y * direction.y / (radii.y * radii.y))
		var qc := pow(p.x / radii.x, 2) + pow(p.y / radii.y, 2) - 0.92
		var disc := qb * qb - 4.0 * qa * qc
		if disc > 0.0:
			var root := sqrt(disc)
			var s1 := (-qb - root) / (2.0 * qa)
			var s2 := (-qb + root) / (2.0 * qa)
			c.draw_line(center + p + direction * s1, center + p + direction * s2, color, line_width, true)
		d += spacing


# ------------------------------------------------------------ Brett

## Eingeklebtes Blatt unter dem Spielfeld.
static func board_sheet(c: CanvasItem, board_rect: Rect2, winter: bool) -> void:
	var outline := PaperDraw.torn_rect(board_rect, 17, 1.3)
	var drop := PackedVector2Array()
	for point in outline:
		drop.append(point + Vector2(4, 6))
	c.draw_colored_polygon(drop, Color(0.12, 0.08, 0.03, 0.24))
	c.draw_colored_polygon(outline, PAPER)


static func board_frame(c: CanvasItem, board_rect: Rect2, grid_rect: Rect2, cs: float, cells: int, winter: bool) -> void:
	var pencil := Color(PRINT, 0.42)
	for index in range(1, cells):
		var x := grid_rect.position.x + cs * index
		PaperDraw.marker(c, PaperDraw.wobble_line(Vector2(x, grid_rect.position.y + 2.0), Vector2(x, grid_rect.end.y - 2.0), 300 + index, 0.9, 12.0), pencil, 1.6)
		var y := grid_rect.position.y + cs * index
		PaperDraw.marker(c, PaperDraw.wobble_line(Vector2(grid_rect.position.x + 2.0, y), Vector2(grid_rect.end.x - 2.0, y), 400 + index, 0.9, 12.0), pencil, 1.6)
	PaperDraw.marker(c, PaperDraw.wobble_rect(grid_rect, 23, 1.0, 6.0), Color(INK, 0.7), 2.4)
	PaperDraw.marker(c, PaperDraw.wobble_rect(board_rect, 29, 1.2, 10.0), Color(PRINT, 0.55), 2.0)
	var tape := CodeStyle.TAPE_BLUE if winter else CodeStyle.TAPE_TEAL
	_tape(c, board_rect.position + Vector2(16, 4), -0.62, tape, 3)
	_tape(c, Vector2(board_rect.end.x - 16, board_rect.position.y + 4), 0.62, tape, 4)


static func _tape(c: CanvasItem, at: Vector2, angle: float, color: Color, seed_value: int) -> void:
	var tape_size := Vector2(78, 24)
	c.draw_set_transform(at, angle, Vector2.ONE)
	var polygon := PaperDraw.tape_polygon(tape_size, seed_value)
	var shifted := PackedVector2Array()
	for point in polygon:
		shifted.append(point - tape_size * 0.5)
	c.draw_colored_polygon(shifted, Color(color, 0.62))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Buntstift-Feld: Wiese oder Schnee.
static func ground(c: CanvasItem, rect: Rect2, cell: Vector2i, cs: float, winter: bool) -> void:
	var even := (cell.x + cell.y) % 2 == 0
	var base: Color = (SNOW if winter else GRASS)[0 if even else 1]
	var inner := rect.grow(-cs * 0.025)
	c.draw_rect(inner, base)
	hatch_rect(c, inner.grow(-cs * 0.02), SNOW_HATCH if winter else GRASS_HATCH, maxf(6.0, cs * 0.13), 1.3)
	var generator := PaperDraw.rng(cell.x * 31 + cell.y * 17 + (7 if winter else 0))
	for _index in 3:
		var at := inner.position + Vector2(generator.randf_range(0.18, 0.82), generator.randf_range(0.2, 0.85)) * inner.size
		if winter:
			c.draw_circle(at, maxf(1.6, cs * 0.018), SNOW_DOT)
		elif _index == 0 and (cell.x * 7 + cell.y * 3) % 3 != 1:
			# Kleine Gänseblume.
			var r := cs * 0.03
			for petal in 5:
				var angle := TAU * float(petal) / 5.0
				c.draw_circle(at + Vector2(cos(angle), sin(angle)) * r, r * 0.8, Color(1, 1, 1, 0.95))
			c.draw_circle(at, r * 0.7, Color("#F6C945"))


static func footprints(c: CanvasItem, center: Vector2, cs: float, alpha: float) -> void:
	var step := cs * 0.11
	var color := Color(PRINT, 0.45 * alpha)
	for side in [-1.0, 1.0]:
		var at: Vector2 = center + Vector2(step * side, step * 0.4 * -side)
		c.draw_colored_polygon(ellipse_points(at, Vector2(step * 0.42, step * 0.6), 5, 0.0), color)


# ------------------------------------------------------------ Hindernisse

static func bush(c: CanvasItem, rect: Rect2, cs: float, winter: bool, seed_value: int) -> void:
	var base := rect.position + Vector2(0.5, 0.60) * cs
	var w := width(cs)
	var fill := BUSH_WINTER if winter else BUSH
	shadow(c, base + Vector2(0, 0.26) * cs, Vector2(0.38, 0.08) * cs)
	var blobs := [
		[Vector2(0.0, -0.14), 0.25], [Vector2(-0.23, 0.02), 0.20], [Vector2(0.23, 0.02), 0.20],
		[Vector2(-0.10, 0.12), 0.19], [Vector2(0.12, 0.12), 0.19],
	]
	for index in blobs.size():
		var entry: Array = blobs[index]
		var center: Vector2 = base + (entry[0] as Vector2) * cs
		var radius: float = float(entry[1]) * cs
		shape(c, ellipse_points(center, Vector2(radius, radius * 0.92), seed_value + index * 7), fill, BUSH_LINE, w)
	hatch_ellipse(c, base + Vector2(0.0, -0.10) * cs, Vector2(0.16, 0.12) * cs, Color(BUSH_LINE, 0.25), cs * 0.07, 1.2)
	if winter:
		var cap := ellipse_points(base + Vector2(0.0, -0.30) * cs, Vector2(0.19, 0.08) * cs, seed_value + 3)
		shape(c, cap, Color.WHITE, ICE_LINE, w * 0.7)
		shape(c, ellipse_points(base + Vector2(-0.25, -0.12) * cs, Vector2(0.11, 0.05) * cs, seed_value + 4), Color.WHITE, ICE_LINE, w * 0.6)
	else:
		for dot in [Vector2(-0.16, -0.02), Vector2(0.10, -0.16), Vector2(0.20, 0.08)]:
			c.draw_circle(base + (dot as Vector2) * cs, cs * 0.035, Color("#E0605A"))


static func rock(c: CanvasItem, rect: Rect2, cs: float, winter: bool, seed_value: int) -> void:
	var center := rect.position + Vector2(0.5, 0.62) * cs
	var w := width(cs)
	shadow(c, center + Vector2(0, 0.22) * cs, Vector2(0.38, 0.08) * cs)
	var generator := PaperDraw.rng(seed_value)
	var points := PackedVector2Array()
	for index in 10:
		var angle := PI + TAU * float(index) / 10.0
		var rx := generator.randf_range(0.32, 0.38) * cs
		var ry := generator.randf_range(0.26, 0.32) * cs
		var point := center + Vector2(cos(angle) * rx, sin(angle) * ry)
		point.y = minf(point.y, center.y + 0.2 * cs)
		points.append(point)
	shape(c, points, ROCK_WINTER if winter else ROCK, INK, w)
	c.draw_colored_polygon(ellipse_points(center + Vector2(-0.12, -0.10) * cs, Vector2(0.09, 0.05) * cs, seed_value + 2, 0.0, -0.3), Color(1, 1, 1, 0.45))
	PaperDraw.marker(c, PackedVector2Array([center + Vector2(0.08, -0.22) * cs, center + Vector2(0.02, -0.08) * cs, center + Vector2(0.12, 0.02) * cs]), Color(INK, 0.55), w * 0.7)
	if winter:
		var cap := PackedVector2Array()
		for index in 7:
			var t := float(index) / 6.0
			cap.append(center + Vector2(lerpf(-0.26, 0.26, t), -0.25 - sin(t * PI) * 0.06) * cs)
		for index in 7:
			var t := 1.0 - float(index) / 6.0
			cap.append(center + Vector2(lerpf(-0.24, 0.24, t), -0.17 + (0.03 if index % 2 == 0 else -0.01)) * cs)
		shape(c, cap, Color.WHITE, ICE_LINE, w * 0.7)
	else:
		for dot in [Vector2(-0.22, 0.10), Vector2(-0.16, 0.14), Vector2(0.20, 0.12)]:
			c.draw_circle(center + (dot as Vector2) * cs, cs * 0.025, Color("#7FB663"))


static func water(c: CanvasItem, rect: Rect2, cs: float, is_ice: bool, seed_value: int, winter: bool = false) -> void:
	var center := rect.get_center() + Vector2(0, 0.02) * cs
	var radii := Vector2(0.43, 0.32) * cs
	var w := width(cs)
	var points := ellipse_points(center, radii, seed_value, 0.05)
	if is_ice:
		shape(c, points, ICE, ICE_LINE, w)
		hatch_ellipse(c, center, radii * 0.9, Color(ICE_LINE, 0.25), cs * 0.09, 1.2)
		var white := Color(1, 1, 1, 0.95)
		c.draw_polyline(PackedVector2Array([center + Vector2(-0.24, 0.10) * cs, center + Vector2(-0.06, -0.02) * cs, center + Vector2(0.02, -0.18) * cs]), white, w, true)
		c.draw_polyline(PackedVector2Array([center + Vector2(-0.06, -0.02) * cs, center + Vector2(0.14, 0.04) * cs, center + Vector2(0.26, -0.04) * cs]), white, w * 0.8, true)
		PaperDraw.marker(c, PackedVector2Array([center + Vector2(-0.24, 0.10) * cs, center + Vector2(-0.06, -0.02) * cs, center + Vector2(0.14, 0.04) * cs]), Color(ICE_LINE, 0.6), 1.2)
		_sparkle(c, center + Vector2(0.22, -0.16) * cs, cs * 0.07, Color.WHITE, ICE_LINE)
		return
	shape(c, points, WATER, WATER_LINE, w)
	c.draw_colored_polygon(ellipse_points(center + Vector2(-0.06, -0.04) * cs, radii * Vector2(0.62, 0.5), seed_value + 1, 0.04), Color(1, 1, 1, 0.22))
	for row in 2:
		var y := center.y + (row - 0.3) * cs * 0.16
		var x := center.x - cs * (0.22 - row * 0.08)
		var wave := PackedVector2Array()
		for index in 9:
			var t := float(index) / 8.0
			wave.append(Vector2(x + t * cs * 0.24, y + sin(t * TAU) * cs * 0.018))
		c.draw_polyline(wave, Color(1, 1, 1, 0.9), w * 0.8, true)
	if winter:
		# Kleine Eisscholle statt Seerose.
		shape(c, ellipse_points(center + Vector2(0.18, 0.10) * cs, Vector2(0.09, 0.05) * cs, seed_value + 5, 0.08), Color.WHITE, ICE_LINE, w * 0.7)
		return
	# Seerose mit Kerbe und Blüte.
	var pad_center := center + Vector2(0.20, 0.10) * cs
	var pad := PackedVector2Array([pad_center])
	for index in 17:
		var angle := 0.5 + (TAU - 0.9) * float(index) / 16.0
		pad.append(pad_center + Vector2(cos(angle), sin(angle) * 0.7) * cs * 0.11)
	shape(c, pad, Color("#7CC38C"), BUSH_LINE, w * 0.7)
	c.draw_circle(pad_center + Vector2(-0.02, -0.03) * cs, cs * 0.035, Color("#F4A3C0"))


static func jump_stone(c: CanvasItem, rect: Rect2, cs: float) -> void:
	var center := rect.get_center() + Vector2(0, 0.06) * cs
	var w := width(cs)
	shadow(c, center + Vector2(0, 0.16) * cs, Vector2(0.36, 0.08) * cs)
	shape(c, ellipse_points(center, Vector2(0.36, 0.25) * cs, 41, 0.05), CodeStyle.BUTTON_YELLOW, INK, w)
	hatch_ellipse(c, center + Vector2(0.06, 0.06) * cs, Vector2(0.22, 0.14) * cs, Color("#D99A00", 0.35), cs * 0.07, 1.2)
	var arrow := PackedVector2Array([
		center + Vector2(0.0, -0.19) * cs, center + Vector2(0.14, -0.03) * cs, center + Vector2(0.05, -0.03) * cs,
		center + Vector2(0.05, 0.13) * cs, center + Vector2(-0.05, 0.13) * cs, center + Vector2(-0.05, -0.03) * cs,
		center + Vector2(-0.14, -0.03) * cs,
	])
	shape(c, arrow, Color("#E07A2E"), INK, w * 0.8)


# ------------------------------------------------------------ Ziel, Start, Sammeln

static func lemonade(c: CanvasItem, rect: Rect2, cs: float, pulse: float, active: bool) -> void:
	var w := width(cs)
	var foot := Vector2(rect.get_center().x, rect.end.y - 0.10 * cs)
	var height := 0.62 * cs * pulse
	var top_half := 0.23 * cs * pulse
	var bottom_half := 0.16 * cs * pulse
	var glow := Color(1.0, 0.92, 0.45, 0.45 if active else 0.28)
	c.draw_colored_polygon(ellipse_points(foot + Vector2(0, -height * 0.5), Vector2(0.42, 0.42) * cs * pulse, 9, 0.02), glow)
	shadow(c, foot + Vector2(0, 0.02) * cs, Vector2(0.24, 0.05) * cs)
	var glass := PackedVector2Array([
		foot + Vector2(-top_half, -height), foot + Vector2(top_half, -height),
		foot + Vector2(bottom_half, 0), foot + Vector2(-bottom_half, 0),
	])
	# Strohhalm hinter dem Glas.
	var straw_from := foot + Vector2(0.02 * cs, -height * 0.4)
	var straw_to := foot + Vector2(0.20 * cs, -height - 0.20 * cs)
	c.draw_line(straw_from, straw_to, INK, w * 2.6, true)
	c.draw_line(straw_from, straw_to, Color.WHITE, w * 1.6, true)
	for index in 4:
		var t := 0.25 + 0.2 * index
		c.draw_line(straw_from.lerp(straw_to, t), straw_from.lerp(straw_to, t + 0.08), Color("#E0605A"), w * 1.6, true)
	c.draw_colored_polygon(glass, Color(1, 1, 1, 0.72))
	var level := 0.24
	var drink := PackedVector2Array([
		glass[0].lerp(glass[3], level), glass[1].lerp(glass[2], level), glass[2], glass[3],
	])
	c.draw_colored_polygon(drink, LEMONADE)
	hatch_rect(c, Rect2(glass[3] + Vector2(0, -height * 0.7), Vector2(bottom_half * 2.0, height * 0.66)), Color("#E8B500", 0.28), cs * 0.07, 1.2)
	for bubble in [Vector2(-0.06, -0.22), Vector2(0.05, -0.34), Vector2(-0.02, -0.44)]:
		c.draw_arc(foot + (bubble as Vector2) * cs * pulse, cs * 0.028, 0.0, TAU, 12, Color(1, 1, 1, 0.95), 1.6, true)
	PaperDraw.marker(c, closed(glass), INK, w)
	# Zitronenscheibe am Rand.
	var slice := foot + Vector2(-top_half + 0.02 * cs, -height + 0.02 * cs)
	var slice_r := 0.10 * cs * pulse
	shape(c, ellipse_points(slice, Vector2(slice_r, slice_r), 13, 0.0), Color("#FFD94A"), INK, w * 0.8)
	c.draw_arc(slice, slice_r * 0.72, 0.0, TAU, 20, Color(1, 1, 1, 0.85), 1.4, true)
	for index in 4:
		var angle := TAU * float(index) / 4.0 + 0.4
		c.draw_line(slice, slice + Vector2(cos(angle), sin(angle)) * slice_r * 0.72, Color("#E8B500"), 1.4, true)


## Startfähnchen oben links in der Startzelle.
static func start_flag(c: CanvasItem, rect: Rect2, cs: float) -> void:
	var w := width(cs)
	var foot := rect.position + Vector2(0.14, 0.50) * cs
	var top := foot + Vector2(0, -0.40) * cs
	c.draw_line(foot, top, WOOD_DARK, w * 1.2, true)
	var flag := PackedVector2Array([top, top + Vector2(0.24, 0.07) * cs, top + Vector2(0.0, 0.15) * cs])
	shape(c, flag, Color("#7FC8C0"), INK, w * 0.7)
	c.draw_circle(foot, w * 1.2, Color(PRINT, 0.6))


static func counter_pill(c: CanvasItem, pill: Rect2, lemon: Texture2D, label: String, font: Font) -> void:
	c.draw_style_box(CodeStyle.paper(8, 0, 0, CodeStyle.NOTE), pill)
	var icon := Rect2(pill.position + Vector2(8, 4), Vector2(24, pill.size.y - 8))
	if lemon != null:
		var tex_size := lemon.get_size()
		var factor := minf(icon.size.x / tex_size.x, icon.size.y / tex_size.y)
		var draw_size := tex_size * factor
		c.draw_texture_rect(lemon, Rect2(icon.get_center() - draw_size * 0.5, draw_size), false)
	else:
		c.draw_circle(icon.get_center(), 10.0, Color("#FFD93D"))
	c.draw_string(font, pill.position + Vector2(38, pill.size.y * 0.5 + 7), label, HORIZONTAL_ALIGNMENT_LEFT, pill.size.x - 40, 20, INK)


static func lemon_fallback(c: CanvasItem, center: Vector2, cs: float) -> void:
	var w := width(cs)
	shape(c, ellipse_points(center, Vector2(0.17, 0.22) * cs, 19, 0.04), Color("#FFE14D"), INK, w)
	PaperDraw.marker(c, PackedVector2Array([center + Vector2(0, -0.22) * cs, center + Vector2(0.03, -0.30) * cs]), BUSH_LINE, w)


# ------------------------------------------------------------ Winter-Welt

static func door(c: CanvasItem, rect: Rect2, cs: float, open: bool) -> void:
	var w := width(cs)
	var bottom := rect.end.y - 0.10 * cs
	var left := rect.position.x + 0.22 * cs
	var right := rect.end.x - 0.22 * cs
	var top := rect.position.y + 0.22 * cs
	var arch := _arch(left, right, top, bottom)
	# Steinrahmen
	shape(c, _arch(left - 0.07 * cs, right + 0.07 * cs, top - 0.07 * cs, bottom), ROCK_WINTER, INK, w)
	if not open:
		shape(c, arch, WOOD, INK, w)
		for index in range(1, 3):
			var x := lerpf(left, right, float(index) / 3.0)
			c.draw_line(Vector2(x, top + 0.10 * cs), Vector2(x, bottom - 0.03 * cs), Color(WOOD_DARK, 0.7), 1.6, true)
		var lock := Vector2(right - 0.10 * cs, lerpf(top, bottom, 0.6))
		c.draw_circle(lock, cs * 0.045, Color("#F2C200"))
		c.draw_circle(lock + Vector2(0, -0.005) * cs, cs * 0.014, INK)
		return
	c.draw_colored_polygon(arch, Color("#5B4A3A"))
	PaperDraw.marker(c, closed(arch), INK, w)
	# Aufgeklappte Tür rechts.
	var leaf := PackedVector2Array([
		Vector2(right, top + 0.06 * cs), Vector2(right + 0.13 * cs, top + 0.12 * cs),
		Vector2(right + 0.13 * cs, bottom + 0.02 * cs), Vector2(right, bottom),
	])
	shape(c, leaf, WOOD, INK, w * 0.8)
	_sparkle(c, Vector2(lerpf(left, right, 0.5), lerpf(top, bottom, 0.55)), cs * 0.07, Color("#FFE680"), Color("#D99A00"))


static func _arch(left: float, right: float, top: float, bottom: float) -> PackedVector2Array:
	var points := PackedVector2Array([Vector2(left, bottom)])
	var center := Vector2((left + right) * 0.5, top + (right - left) * 0.5)
	var radius := (right - left) * 0.5
	for index in 13:
		var angle := PI + PI * float(index) / 12.0
		points.append(center + Vector2(cos(angle), sin(angle)) * radius)
	points.append(Vector2(right, bottom))
	return points


static func lever(c: CanvasItem, rect: Rect2, cs: float, switched: bool) -> void:
	var w := width(cs)
	var base := Rect2(rect.position + Vector2(0.24, 0.62) * cs, Vector2(0.52, 0.20) * cs)
	shadow(c, base.get_center() + Vector2(0, 0.10) * cs, Vector2(0.30, 0.05) * cs)
	var pivot := Vector2(base.get_center().x, base.position.y + 0.03 * cs)
	var tip := pivot + Vector2(0.20 if switched else -0.20, -0.32) * cs
	c.draw_line(pivot, tip, INK, w * 2.2, true)
	c.draw_line(pivot, tip, Color("#B8B3AA"), w * 1.1, true)
	shape(c, ellipse_points(tip, Vector2(0.075, 0.075) * cs, 23, 0.0), Color("#6FBF73") if switched else Color("#E0605A"), INK, w * 0.8)
	shape(c, PaperDraw.torn_rect(base, 31, 0.8), ROCK_WINTER, INK, w)
	c.draw_circle(pivot + Vector2(0, 0.06) * cs, cs * 0.03, INK)


static func bridge(c: CanvasItem, rect: Rect2, cs: float) -> void:
	var w := width(cs)
	water(c, rect, cs, false, 77, true)
	var deck := Rect2(rect.position + Vector2(0.02, 0.26) * cs, Vector2(0.96, 0.48) * cs)
	for index in 6:
		var plank := Rect2(Vector2(deck.position.x + deck.size.x * index / 6.0 + 1.0, deck.position.y + (index % 2) * 0.01 * cs), Vector2(deck.size.x / 6.0 - 2.0, deck.size.y))
		shape(c, PaperDraw.torn_rect(plank, 50 + index, 0.6), WOOD if index % 2 == 0 else WOOD.darkened(0.06), INK, w * 0.6)
	for y in [deck.position.y + 0.02 * cs, deck.end.y - 0.02 * cs]:
		PaperDraw.marker(c, PaperDraw.wobble_line(Vector2(deck.position.x - 0.02 * cs, y), Vector2(deck.end.x + 0.02 * cs, y), int(y), 1.2, 10.0), WOOD_DARK, w * 1.1)


static func fox(c: CanvasItem, rect: Rect2, cs: float, flip: bool) -> void:
	var w := width(cs)
	if flip:
		c.draw_set_transform(Vector2(rect.position.x * 2.0 + rect.size.x, 0.0), 0.0, Vector2(-1, 1))
	var p := rect.position
	shadow(c, p + Vector2(0.50, 0.84) * cs, Vector2(0.32, 0.06) * cs)
	# Buschiger Schwanz, nach oben gebogen, mit blauer Spitze.
	shape(c, ellipse_points(p + Vector2(0.22, 0.52) * cs, Vector2(0.20, 0.10) * cs, 61, 0.06, -1.0), FOX, FOX_LINE, w)
	c.draw_colored_polygon(ellipse_points(p + Vector2(0.13, 0.38) * cs, Vector2(0.07, 0.05) * cs, 62, 0.0, -1.0), Color("#CFE0F2"))
	# Beine
	for x in [0.38, 0.47, 0.58, 0.66]:
		c.draw_line(p + Vector2(x, 0.72) * cs, p + Vector2(x, 0.81) * cs, FOX_LINE, w, true)
	# Körper
	shape(c, ellipse_points(p + Vector2(0.52, 0.66) * cs, Vector2(0.21, 0.12) * cs, 63, 0.04), FOX, FOX_LINE, w)
	hatch_ellipse(c, p + Vector2(0.52, 0.70) * cs, Vector2(0.14, 0.06) * cs, Color(FOX_LINE, 0.22), cs * 0.05, 1.1)
	# Kopf mit Ohren und spitzer Schnauze
	var head := p + Vector2(0.72, 0.48) * cs
	for ear in [[Vector2(-0.10, -0.05), Vector2(-0.08, -0.20), Vector2(-0.01, -0.09)], [Vector2(0.0, -0.09), Vector2(0.05, -0.21), Vector2(0.09, -0.05)]]:
		var tri := PackedVector2Array()
		for corner in ear:
			tri.append(head + (corner as Vector2) * cs)
		shape(c, tri, FOX, FOX_LINE, w * 0.8)
	var face := PackedVector2Array()
	for index in 15:
		var angle := PI * 0.3 + PI * 1.4 * float(index) / 14.0
		face.append(head + Vector2(cos(angle) * 0.12, sin(angle) * 0.11) * cs)
	face.append(head + Vector2(0.23, 0.03) * cs)
	shape(c, face, FOX, FOX_LINE, w)
	c.draw_circle(head + Vector2(0.23, 0.03) * cs, cs * 0.024, INK)
	c.draw_circle(head + Vector2(0.04, -0.02) * cs, cs * 0.022, INK)
	c.draw_circle(head + Vector2(0.05, -0.03) * cs, cs * 0.007, Color.WHITE)
	c.draw_circle(head + Vector2(-0.01, 0.05) * cs, cs * 0.026, Color("#F4A3C0", 0.7))
	if flip:
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _sparkle(c: CanvasItem, center: Vector2, radius: float, fill: Color, line: Color) -> void:
	var star := PaperDraw.star_points(center, radius, 0.35, 4, 0.0)
	c.draw_colored_polygon(star, fill)
	PaperDraw.marker(c, star, line, 1.4)
