class_name PaperSky
extends ColorRect

## Karopapier-Himmel der Mini-Games. Die Tageszeit folgt dem Spielfortschritt:
## Morgen → Mittag → Abend → Nacht → wieder Morgen.
##
## `day` zählt in Tagen: 0.0 Morgen, 0.25 Mittag, 0.5 Abend, 0.75 Nacht,
## 1.0 wieder Morgen. Die Spiele setzen nur `day` (z. B. Punkte / 40) und
## `scroll` (Bewegung des Blatts); die Anzeige gleitet weich hinterher.
##
## Sonne, Mond und Sterne zeichnet der Code im Filzstift-Stil. Zeichnungen
## `sky_sun.png`, `sky_moon.png` und `sky_star.png` ersetzen sie (MinigameArt).

const SHADER := preload("res://assets/shaders/game_paper.gdshader")
const PHASE_NAMES := ["Morgen", "Mittag", "Abend", "Nacht"]
## Je Tageszeit: Papier oben, Papier unten, Karolinien, Deko-Tönung.
const PHASES := [
	[Color("#FFE7B5"), Color("#FFF8E8"), Color(0.47, 0.62, 0.80, 0.26), Color(1.0, 0.97, 0.9)],
	[Color("#DCEEFF"), Color("#FAFDFF"), Color(0.40, 0.60, 0.84, 0.26), Color(1.0, 1.0, 1.0)],
	[Color("#FFBE9C"), Color("#FFE4CF"), Color(0.62, 0.45, 0.70, 0.28), Color(1.0, 0.86, 0.78)],
	[Color("#364270"), Color("#56638F"), Color(0.70, 0.79, 0.98, 0.30), Color(0.66, 0.72, 0.92)],
]
## Anteil jeder Tageszeit, in dem sie ruhig stehen bleibt, bevor sie überblendet.
const HOLD := 0.35
const STAR_COUNT := 22

## Ziel-Tageszeit in Tagen (siehe oben).
var day := 0.0
## Verschiebung des Karorasters in Pixeln (Spielbewegung).
var scroll := Vector2.ZERO

var _shown := 0.0
var _material: ShaderMaterial
var _bodies: _SkyBodies


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	material = _material
	_bodies = _SkyBodies.new()
	_bodies.name = "Bodies"
	_bodies.sky = self
	_bodies.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bodies.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_bodies)
	_shown = day
	_apply()


func _process(delta: float) -> void:
	if absf(day - _shown) > 0.5:
		# Neues Spiel oder großer Sprung: sofort umschalten statt lange zu blenden.
		_shown = day
	else:
		_shown = lerpf(_shown, day, clampf(delta * 2.2, 0.0, 1.0))
	_apply()


## Sofort auf `value` springen (z. B. beim Zurücksetzen eines Spiels).
func snap_to(value: float) -> void:
	day = value
	_shown = value
	_apply()


func shown_day() -> float:
	return _shown


## Name der aktuell angezeigten Tageszeit (für Tests und Bildschirmleser).
func phase_name() -> String:
	var t := fposmod(_shown, 1.0) * 4.0
	return PHASE_NAMES[int(floor(t + 0.5)) % 4]


## 0 am Tag, 1 mitten in der Nacht.
func night_amount() -> float:
	return _night(fposmod(_shown, 1.0))


## Tönung für Deko (Wolken, Boden, Ballon): weiß am Tag, warm abends,
## bläulich gedämpft nachts.
func decor_tint() -> Color:
	return _blend(3)


func paper_colors() -> Array[Color]:
	return [_blend(0), _blend(1), _blend(2)]


func _apply() -> void:
	if _material == null:
		return
	_material.set_shader_parameter("view_size", size)
	_material.set_shader_parameter("scroll", scroll)
	_material.set_shader_parameter("paper_top", _blend(0))
	_material.set_shader_parameter("paper_bottom", _blend(1))
	_material.set_shader_parameter("grid_color", _blend(2))
	if _bodies != null:
		_bodies.queue_redraw()


func _blend(column: int) -> Color:
	var t := fposmod(_shown, 1.0) * 4.0
	var index := int(floor(t)) % 4
	var fraction := smoothstep(HOLD, 1.0, t - floor(t))
	var from: Color = PHASES[index][column]
	var to: Color = PHASES[(index + 1) % 4][column]
	return from.lerp(to, fraction)


static func _night(t: float) -> float:
	# Volle Nacht ab 0.74, solange die Nachtfarben stehen; danach weich zum Morgen.
	return smoothstep(0.62, 0.74, t) * (1.0 - smoothstep(0.86, 0.97, t))


## Sonne, Mond und Sterne: eigene Ebene, damit der Papier-Shader sie nicht
## übermalt.
class _SkyBodies:
	extends Control

	const SUN_COLOR := Color("#FFD94A")
	const SUN_LINE := Color("#E8892B")
	const MOON_COLOR := Color("#FFF3C2")
	const MOON_LINE := Color("#C9B26A")
	const STAR_COLOR := Color("#E8EEFF")

	var sky: PaperSky
	var _time := 0.0
	var _stars: Array[Vector3] = []

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		var generator := PaperDraw.rng(4711)
		for index in PaperSky.STAR_COUNT:
			_stars.append(Vector3(generator.randf_range(0.03, 0.97), generator.randf_range(0.04, 0.62), generator.randf_range(0.0, TAU)))

	func _process(delta: float) -> void:
		_time += delta

	func _draw() -> void:
		if sky == null or size.x < 40.0 or size.y < 40.0:
			return
		var t := fposmod(sky.shown_day(), 1.0)
		var night := PaperSky._night(t)
		if night > 0.01:
			_draw_stars(night)
		# Sonne: morgens schon etwas aufgegangen, mittags oben, abends rechts unten.
		var sun_arc := (t + 0.2) / 0.84
		if sun_arc > 0.0 and sun_arc < 1.0:
			_draw_sun(_arc_point(sun_arc), _fade(sun_arc))
		# Mond: in der Nacht, etwas kleiner.
		var moon_t := t if t > 0.4 else t + 1.0
		var moon_arc := (moon_t - 0.56) / 0.44
		if moon_arc > 0.0 and moon_arc < 1.0:
			_draw_moon(_arc_point(moon_arc), _fade(moon_arc))

	func _arc_point(arc: float) -> Vector2:
		# Flacher Bogen über der rechten Bildhälfte: links fliegt bzw. steht Fill
		# (gelb auf gelber Sonne wäre schlecht zu sehen); mittags unterhalb der
		# Anzeigen am oberen Rand.
		var x := lerpf(0.42, 0.95, arc)
		var y := 0.44 - sin(PI * arc) * 0.2
		return Vector2(size.x * x, size.y * y)

	func _fade(arc: float) -> float:
		return clampf(minf(arc, 1.0 - arc) / 0.1, 0.0, 1.0)

	func _draw_sun(center: Vector2, alpha: float) -> void:
		var radius := 44.0
		var custom := MinigameArt.custom("sky_sun")
		if custom != null:
			var s := radius * 3.0
			draw_texture_rect(custom, Rect2(center - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, alpha))
			return
		var spin := _time * 0.12
		for index in 12:
			var angle := spin + TAU * float(index) / 12.0
			var inner := center + Vector2(cos(angle), sin(angle)) * (radius + 9.0)
			var outer := center + Vector2(cos(angle), sin(angle)) * (radius + (24.0 if index % 2 == 0 else 17.0))
			PaperDraw.marker(self, PaperDraw.wobble_line(inner, outer, index * 7 + 3, 0.8, 5.0), Color(SUN_LINE, alpha * 0.85), 3.2)
		draw_circle(center, radius, Color(SUN_COLOR, alpha))
		PaperDraw.marker(self, PaperDraw.circle_points(center, radius, 22, 1.4), Color(SUN_LINE, alpha), 3.0)
		# Freundliches Gesicht wie in einer Kinderzeichnung.
		var eye := Color(PaperDraw.INK, alpha * 0.75)
		draw_circle(center + Vector2(-13, -6), 3.4, eye)
		draw_circle(center + Vector2(13, -6), 3.4, eye)
		draw_arc(center + Vector2(0, 4), 14.0, PI * 0.15, PI * 0.85, 12, eye, 2.6, true)

	func _draw_moon(center: Vector2, alpha: float) -> void:
		var radius := 34.0
		var custom := MinigameArt.custom("sky_moon")
		if custom != null:
			var s := radius * 3.0
			draw_texture_rect(custom, Rect2(center - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, alpha))
			return
		# Sichel: großer Kreis minus versetzter Kreis, als Polygon angenähert.
		var points := PackedVector2Array()
		for index in 25:
			var angle := -PI * 0.5 + PI * float(index) / 24.0
			points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		for index in 25:
			var angle := PI * 0.5 - PI * float(index) / 24.0
			points.append(center + Vector2(-radius * 0.35 + cos(angle) * radius * 0.62, sin(angle) * radius))
		draw_colored_polygon(points, Color(MOON_COLOR, alpha))
		var outline := points.duplicate()
		outline.append(points[0])
		PaperDraw.marker(self, outline, Color(MOON_LINE, alpha), 2.6)

	func _draw_stars(night: float) -> void:
		var custom := MinigameArt.custom("sky_star")
		for star in _stars:
			var twinkle := 0.7 + sin(_time * 1.6 + star.z) * 0.3
			var alpha := night * twinkle
			var center := Vector2(size.x * star.x, size.y * star.y)
			var radius := 4.0 + fposmod(star.z * 3.0, 3.0)
			if custom != null:
				var s := radius * 3.0
				draw_texture_rect(custom, Rect2(center - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, alpha))
				continue
			# Kleine Funkel-Sterne mit vier Zacken, blass: Sie sollen nicht wie die
			# Sterne zum Einsammeln (Lemon Jump) aussehen.
			var points := PaperDraw.star_points(center, radius, 0.32, 4, -PI / 2.0)
			draw_colored_polygon(points, Color(STAR_COLOR, alpha * 0.7))
