extends RefCounted

## Handgemachte Bauteile des Stickerbuchs. Jedes Bauteil zeichnet sich selbst
## (Filzstift, Klebeband, Tonpapier …). Gibt es dafür eine gezeichnete Datei
## (`StickerbookArt.custom(...)`), wird stattdessen die Datei gezeigt.


## Klebeplatz: gestrichelter Filzstift-Rahmen, nach dem Einkleben zarter.
class MarkerFrame extends Control:
	var color := Color("#8A7350")
	var filled := false
	var seed_value := 1

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var custom := StickerbookArt.custom("slot_filled" if filled else "slot_empty")
		if custom != null:
			draw_texture_rect(custom, rect, false, Color(1, 1, 1, 0.9))
			return
		var outline := PaperDraw.wobble_rect(rect.grow(-3.0), seed_value, 1.3, 12.0)
		draw_colored_polygon(outline, Color(color, 0.05 if filled else 0.08))
		if filled:
			PaperDraw.marker(self, outline, Color(color, 0.32), 2.0)
		else:
			PaperDraw.dashed(self, outline, Color(color, 0.75), 2.4, 9.0, 6.0)


## Kleine Nummer im Filzstift-Kreis (wie in einem Sammelalbum).
class NumberBadge extends Control:
	var number := 0
	var color := Color("#8A7350")

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 1.5
		draw_circle(center, radius, Color("#FFFDF5"))
		PaperDraw.marker(self, PaperDraw.circle_points(center, radius, number * 7), Color(color, 0.8), 1.6)
		var font := FillTheme.bold_font()
		var text := str(number)
		var font_size := 11 if number < 100 else 9
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		draw_string(font, Vector2(center.x - width * 0.5, center.y + font_size * 0.36), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color.darkened(0.2))


## Klebeband-Streifen mit gerissenen Enden und feinen Streifen.
class TapeStrip extends Control:
	var color := Color("#F6C945")
	var seed_value := 3
	var variant := 1

	func _draw() -> void:
		var custom := StickerbookArt.custom("tape_%d" % variant)
		if custom != null:
			draw_texture_rect(custom, Rect2(Vector2.ZERO, size), false, Color(color.lightened(0.35), 0.95))
			return
		var polygon := PaperDraw.tape_polygon(size, seed_value)
		draw_colored_polygon(polygon, Color(color, 0.62))
		# Washi-Muster: schräge, helle Streifen bzw. Punkte.
		var stripe := Color(1, 1, 1, 0.28)
		if variant == 2:
			var y := 5.0
			while y < size.y:
				var x := 8.0 + fmod(y, 10.0)
				while x < size.x - 6.0:
					draw_circle(Vector2(x, y), 1.6, stripe)
					x += 12.0
				y += 7.0
		else:
			var x := -size.y
			while x < size.x:
				var from := Vector2(maxf(x, 4.0), clampf(size.y - (maxf(x, 4.0) - x), 0.0, size.y))
				var to := Vector2(minf(x + size.y, size.x - 4.0), clampf(size.y - (minf(x + size.y, size.x - 4.0) - x), 0.0, size.y))
				if from.x < to.x:
					draw_line(from, to, stripe, 3.0, true)
				x += 14.0
		draw_polyline(polygon + PackedVector2Array([polygon[0]]), Color(color.darkened(0.25), 0.25), 1.0, true)


## Überschrift auf Klebeband: Das Band liegt hinter dem Text.
class TapeTitle extends MarginContainer:
	var color := Color("#F6C945")
	var seed_value := 5

	func _init() -> void:
		add_theme_constant_override("margin_left", 18)
		add_theme_constant_override("margin_right", 18)
		add_theme_constant_override("margin_top", 4)
		add_theme_constant_override("margin_bottom", 4)

	func _draw() -> void:
		var custom := StickerbookArt.custom("tape_1")
		if custom != null:
			draw_texture_rect(custom, Rect2(Vector2.ZERO, size), false, Color(color.lightened(0.3), 0.95))
			return
		var polygon := PaperDraw.tape_polygon(size, seed_value)
		draw_colored_polygon(polygon, Color(color, 0.6))
		var x := -size.y
		while x < size.x:
			var a := Vector2(maxf(x, 3.0), size.y - (maxf(x, 3.0) - x))
			var b := Vector2(minf(x + size.y, size.x - 3.0), size.y - (minf(x + size.y, size.x - 3.0) - x))
			if a.x < b.x:
				draw_line(a, b, Color(1, 1, 1, 0.2), 4.0, true)
			x += 16.0


## Stempel mit Doppelring, z. B. „Seite voll!“ oder „5/6“.
class Stamp extends Control:
	var lines: Array[String] = []
	var color := Color("#C24E4E")
	var seed_value := 11
	var use_custom := false

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 3.0
		if use_custom:
			var custom := StickerbookArt.custom("stamp_complete")
			if custom != null:
				draw_texture_rect(custom, Rect2(Vector2.ZERO, size), false)
				return
		var ink := Color(color, 0.78)
		PaperDraw.marker(self, PaperDraw.circle_points(center, radius, seed_value, 1.2), ink, maxf(2.0, radius * 0.06))
		PaperDraw.marker(self, PaperDraw.circle_points(center, radius * 0.82, seed_value + 3, 0.9), ink, maxf(1.2, radius * 0.03))
		var font := FillTheme.bold_font()
		var font_size := int(clampf(radius * 0.5, 11.0, 30.0))
		if lines.size() >= 2:
			font_size = int(clampf(radius * 0.28, 9.0, 26.0))
		var total_h := font_size * 1.05 * lines.size()
		var y := center.y - total_h * 0.5 + font_size * 0.85
		for line in lines:
			var width := font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			draw_string(font, Vector2(center.x - width * 0.5, y), line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ink)
			y += font_size * 1.05
		if radius > 30.0:
			for side in [-1.0, 1.0]:
				draw_colored_polygon(PaperDraw.star_points(center + Vector2(side * radius * 0.66, 0.0), radius * 0.09), ink)


## Kritzelei am Seitenrand: Stern, Herz, Spirale, Sonne, Blume oder Pfeil.
class Doodle extends Control:
	var kind := "star"
	var color := Color("#F2A33A")
	var seed_value := 7

	func _draw() -> void:
		var custom := StickerbookArt.custom("doodle_" + kind)
		if custom != null:
			draw_texture_rect(custom, Rect2(Vector2.ZERO, size), false)
			return
		var center := size * 0.5
		var s := minf(size.x, size.y)
		var ink := Color(color, 0.85)
		match kind:
			"star":
				var star := PaperDraw.star_points(center, s * 0.46)
				draw_colored_polygon(star, Color(color, 0.25))
				PaperDraw.marker(self, star, ink, 2.2)
			"heart":
				var heart := PaperDraw.heart_points(center + Vector2(0, s * 0.04), s * 0.9)
				draw_colored_polygon(heart, Color(color, 0.3))
				PaperDraw.marker(self, heart, ink, 2.2)
			"spiral":
				PaperDraw.marker(self, PaperDraw.spiral_points(center, s * 0.95), ink, 2.0)
			"sun":
				PaperDraw.marker(self, PaperDraw.circle_points(center, s * 0.2, seed_value), ink, 2.2)
				draw_circle(center, s * 0.18, Color(color, 0.3))
				for index in 9:
					var angle := TAU * index / 9.0 + 0.2
					var dir := Vector2(cos(angle), sin(angle))
					draw_line(center + dir * s * 0.29, center + dir * s * 0.45, ink, 2.0, true)
			"flower":
				for index in 5:
					var angle := TAU * index / 5.0
					var petal := center + Vector2(cos(angle), sin(angle)) * s * 0.24
					PaperDraw.marker(self, PaperDraw.circle_points(petal, s * 0.15, seed_value + index), ink, 1.8)
				draw_circle(center, s * 0.1, Color("#F6C945", 0.9))
			"arrow":
				var points := PackedVector2Array()
				for index in 13:
					var t := float(index) / 12.0
					points.append(Vector2(s * 0.08 + t * s * 0.8, s * 0.65 - sin(t * PI) * s * 0.35))
				PaperDraw.marker(self, points, ink, 2.2)
				var tip := points[points.size() - 1]
				draw_line(tip, tip + Vector2(-s * 0.18, -s * 0.04), ink, 2.2, true)
				draw_line(tip, tip + Vector2(-s * 0.06, -s * 0.18), ink, 2.2, true)


## Register-Reiter aus Tonpapier mit einem Stück Klebeband.
class PaperTab extends Control:
	var color := Color("#F6C945")
	var active := false
	var seed_value := 13

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size)
		var fill := color if active else color.lerp(Color("#E8DCC2"), 0.3)
		var custom := StickerbookArt.custom("tab")
		if custom != null:
			draw_texture_rect(custom, rect, false, fill)
		else:
			var polygon := PaperDraw.torn_rect(Rect2(0, 0, size.x - 2.0, size.y), seed_value, 1.2)
			draw_colored_polygon(polygon + PackedVector2Array(), Color(0, 0, 0, 0.12))
			var shifted := PackedVector2Array()
			for point in polygon:
				shifted.append(point - Vector2(1.5, 1.5))
			draw_colored_polygon(shifted, fill)
			PaperDraw.marker(self, shifted + PackedVector2Array([shifted[0]]), Color(fill.darkened(0.35), 0.55), 1.4)


## Spiralbindung in der Buchmitte.
class Spiral extends Control:
	var rings := 12

	func _draw() -> void:
		var step := size.y / float(rings)
		var mid := size.x * 0.5
		for index in rings:
			var y := step * (index + 0.5)
			var hole_l := Vector2(mid - 15.0, y)
			var hole_r := Vector2(mid + 15.0, y)
			draw_circle(hole_l, 4.2, Color("#3A2E22", 0.75))
			draw_circle(hole_r, 4.2, Color("#3A2E22", 0.75))
			var arc := PackedVector2Array()
			for k in 13:
				var t := float(k) / 12.0
				arc.append(Vector2(lerpf(hole_l.x, hole_r.x, t), y - sin(t * PI) * 9.0 - 1.0))
			draw_polyline(arc, Color("#5D646B"), 4.0, true)
			var shine := PackedVector2Array()
			for point in arc:
				shine.append(point + Vector2(0.0, -1.0))
			draw_polyline(shine.slice(2, 9), Color("#E6ECEF", 0.9), 1.4, true)


## Fortschritt als Wachsmalstift-Schraffur in einem Filzstift-Rahmen.
class CrayonBar extends Control:
	var fraction := 0.0
	var color := Color("#6DB57E")
	var seed_value := 17

	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size).grow(-2.0)
		var outline := PaperDraw.wobble_rect(rect, seed_value, 1.0, size.y * 0.45)
		draw_colored_polygon(outline, Color("#FFFDF5"))
		var fill_w := rect.size.x * clampf(fraction, 0.0, 1.0)
		if fill_w > 2.0:
			var generator := PaperDraw.rng(seed_value)
			var x := rect.position.x + 3.0
			while x < rect.position.x + fill_w - 1.0:
				var top := Vector2(x + generator.randf_range(-1.0, 1.0), rect.position.y + 3.0)
				var bottom := Vector2(x - 5.0 + generator.randf_range(-1.0, 1.0), rect.end.y - 3.0)
				draw_line(top, bottom, Color(color, 0.85), 3.2, true)
				x += 3.4
		PaperDraw.marker(self, outline, Color(PaperDraw.INK, 0.65), 2.0)


## Eselsohr in der unteren Seitenecke.
class Fold extends Control:
	var left_side := false

	func _draw() -> void:
		var s := size.x
		var shadow := Color(0.3, 0.2, 0.08, 0.18)
		var flap := Color("#F3EAD6")
		var under := Color("#DCD2BC")
		var edge := Color(0.36, 0.3, 0.22, 0.55)
		if left_side:
			draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s, s), Vector2(0, s)]), under)
			draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s, s), Vector2(s + 3, 3)]), shadow)
			draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s, s), Vector2(s, 0)]), flap)
			PaperDraw.marker(self, PackedVector2Array([Vector2(0, 0), Vector2(s, 0), Vector2(s, s), Vector2(0, 0)]), edge, 1.4)
		else:
			draw_colored_polygon(PackedVector2Array([Vector2(s, 0), Vector2(s, s), Vector2(0, s)]), under)
			draw_colored_polygon(PackedVector2Array([Vector2(s, 0), Vector2(0, s), Vector2(-3, 3)]), shadow)
			draw_colored_polygon(PackedVector2Array([Vector2(s, 0), Vector2(0, s), Vector2(0, 0)]), flap)
			PaperDraw.marker(self, PackedVector2Array([Vector2(s, 0), Vector2(0, 0), Vector2(0, s), Vector2(s, 0)]), edge, 1.4)


## Filzstift-Verzierung auf dem Pappeinband.
class CoverDoodle extends Control:
	func _draw() -> void:
		var rect := Rect2(Vector2.ZERO, size).grow(-9.0)
		var ink := Color("#FFF4D6", 0.7)
		PaperDraw.dashed(self, PaperDraw.wobble_rect(rect, 99, 1.2, 18.0), ink, 2.4, 12.0, 7.0)
		var corners := [rect.position + Vector2(18, 18), Vector2(rect.end.x - 18, rect.position.y + 18), rect.end - Vector2(18, 18), Vector2(rect.position.x + 18, rect.end.y - 18)]
		for corner in corners:
			PaperDraw.marker(self, PaperDraw.star_points(corner, 8.0), Color("#F6C945", 0.85), 1.8)


## Papierschnipsel-Konfetti, das beim Einkleben aufspringt.
class Confetti extends Control:
	const COLORS := [Color("#F6C945"), Color("#F28B6B"), Color("#6FC3DF"), Color("#6DB57E"), Color("#9B8BE8"), Color("#D9718A")]
	var _parts: Array[Dictionary] = []
	var _age := 0.0
	var origin := Vector2.ZERO
	var amount := 18

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		var generator := RandomNumberGenerator.new()
		generator.randomize()
		for index in amount:
			var angle := generator.randf_range(-PI, 0.0) if index % 3 != 0 else generator.randf_range(0.0, PI)
			var speed := generator.randf_range(120.0, 300.0)
			_parts.append({
				"pos": origin,
				"vel": Vector2(cos(angle), sin(angle)) * speed + Vector2(0, -80.0),
				"rot": generator.randf() * TAU,
				"spin": generator.randf_range(-9.0, 9.0),
				"color": COLORS[index % COLORS.size()],
				"star": index % 4 == 0,
				"size": generator.randf_range(5.0, 9.0),
			})
		set_process(true)

	func _process(delta: float) -> void:
		_age += delta
		for part in _parts:
			part["vel"] = (part["vel"] as Vector2) * (1.0 - delta * 1.8) + Vector2(0, 520.0 * delta)
			part["pos"] = (part["pos"] as Vector2) + (part["vel"] as Vector2) * delta
			part["rot"] = float(part["rot"]) + float(part["spin"]) * delta
		queue_redraw()
		if _age > 1.1:
			queue_free()

	func _draw() -> void:
		var alpha := clampf(1.4 - _age * 1.3, 0.0, 1.0)
		for part in _parts:
			var color := Color(part["color"] as Color, alpha)
			var pos := part["pos"] as Vector2
			var s := float(part["size"])
			if bool(part["star"]):
				draw_colored_polygon(PaperDraw.star_points(pos, s * 0.9, 0.45, 5, float(part["rot"])), color)
			else:
				draw_set_transform(pos, float(part["rot"]), Vector2.ONE)
				draw_rect(Rect2(Vector2(-s * 0.5, -s * 0.3), Vector2(s, s * 0.6)), color, true)
				draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
