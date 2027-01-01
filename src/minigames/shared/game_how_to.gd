class_name GameHowTo
extends Control

## Kleine, animierte Vorschau eines Mini-Games für „So geht's“ und den
## Hinweis beim Spielstart: Ein Karopapier-Fenster zeigt das Spiel mit den
## gezeichneten Sprites, dazu die Bedienung im Filzstift-Stil.
##
## game: "flight" (Fill fliegt durch eine Röhre, Tippen lässt sie steigen),
##       "jump" (Fill hüpft und wandert nach links/rechts),
##       "catcher" (Fill fängt fallende Zitronen und Sterne).
## mode: "tap", "hold" (Pfeile halten), "drag" (Finger ziehen),
##       "tilt" (Gerät neigen) – bestimmt das Bedien-Zeichen.

const FILL_FLIGHT := preload("res://assets/mascot/fill_flight.png")
const FILL_JUMP := preload("res://assets/mascot/fill_jump_side.png")
const FILL_CATCH := preload("res://assets/mascot/fill_catch.png")
const PIPE_BODY := preload("res://assets/ui/minigames/sprites/pipe_body.png")
const PIPE_CAP := preload("res://assets/ui/minigames/sprites/pipe_cap.png")
const PLATFORM := preload("res://assets/ui/minigames/sprites/platform_static.png")
const LEMON := preload("res://assets/ui/minigames/sprites/item_lemon.png")
const STAR := preload("res://assets/ui/minigames/sprites/item_star.png")
const CLOUD := preload("res://assets/ui/minigames/sprites/cloud_1.png")

const PAPER := Color("#FFFCF2")
const GRID := Color(0.47, 0.62, 0.80, 0.25)
const INK := Color("#3B3226")
const PRINT := Color("#7A6446")
const GRASS := Color("#7CC36A")
const GRASS_DARK := Color("#3F8A45")
const EARTH := Color("#C89A69")
const WOOD := Color("#C38955")
const WOOD_DARK := Color("#7E5232")
const HIGHLIGHT := Color("#FFD94A")
const TAP_RED := Color("#E0675A")

const FLAP_TIME := 0.55
const BOUNCE_TIME := 0.8
const CATCH_TIME := 1.4
const CATCH_SPOTS := [0.28, 0.72, 0.46, 0.8, 0.22]

var game := "flight"
var mode := "tap"
var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if custom_minimum_size == Vector2.ZERO:
		custom_minimum_size = Vector2(176, 124)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


## Für Tests: Animation auf einen Zeitpunkt setzen.
func set_time(value: float) -> void:
	_time = value
	queue_redraw()


func _draw() -> void:
	if size.x < 40.0 or size.y < 30.0:
		return
	var window := Rect2(Vector2(3, 3), size - Vector2(8, 9))
	_draw_paper(window)
	match game:
		"jump":
			_draw_jump(window)
		"catcher":
			_draw_catcher(window)
		_:
			_draw_flight(window)
	PaperDraw.marker(self, PaperDraw.wobble_rect(window, 41, 0.9, 10.0), Color(PRINT, 0.8), 2.2)
	_draw_control_hint(window)


func _draw_paper(window: Rect2) -> void:
	var shadow := PaperDraw.torn_rect(Rect2(window.position + Vector2(3, 4), window.size), 40, 0.8)
	draw_colored_polygon(shadow, Color(0.2, 0.13, 0.05, 0.18))
	draw_colored_polygon(PaperDraw.torn_rect(window, 41, 0.9), PAPER)
	var cell := 12.0
	var x := window.position.x + cell
	while x < window.end.x - 2.0:
		draw_line(Vector2(x, window.position.y + 2.0), Vector2(x, window.end.y - 2.0), GRID, 1.0)
		x += cell
	var y := window.position.y + cell
	while y < window.end.y - 2.0:
		draw_line(Vector2(window.position.x + 2.0, y), Vector2(window.end.x - 2.0, y), GRID, 1.0)
		y += cell


func _sprite(texture: Texture2D, center: Vector2, height: float, flip := false, angle := 0.0, alpha := 1.0) -> void:
	var aspect := float(texture.get_width()) / maxf(1.0, float(texture.get_height()))
	var sprite_size := Vector2(height * aspect, height)
	draw_set_transform(center, angle, Vector2(-1.0 if flip else 1.0, 1.0))
	draw_texture_rect(texture, Rect2(-sprite_size * 0.5, sprite_size), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# --- Fill Flight -------------------------------------------------------------

func _draw_flight(window: Rect2) -> void:
	var ground_top := window.end.y - 16.0
	_sprite(CLOUD, window.position + Vector2(window.size.x * 0.62, 20.0), 18.0, false, 0.0, 0.85)
	# Zwei Röhrenpaare wandern von rechts nach links durch.
	var gap_center := window.position.y + (ground_top - window.position.y) * 0.48
	var spacing := (window.size.x + 44.0) * 0.5
	for index in 2:
		var pipe_x := window.end.x + 12.0 - fposmod(_time * 62.0 + float(index) * spacing, spacing * 2.0)
		_draw_pipe(window, pipe_x, gap_center + (7.0 if index == 0 else -7.0), ground_top)
	# Wiese am Boden.
	var ground := Rect2(window.position.x + 2.0, ground_top, window.size.x - 4.0, window.end.y - ground_top - 2.0)
	draw_rect(ground, EARTH)
	draw_rect(Rect2(ground.position, Vector2(ground.size.x, 5.0)), GRASS)
	PaperDraw.marker(self, PaperDraw.wobble_line(ground.position, Vector2(ground.end.x, ground.position.y), 7, 0.7, 6.0), GRASS_DARK, 1.8)
	var blade := ground.position.x + 4.0
	while blade < ground.end.x - 4.0:
		draw_line(Vector2(blade, ground_top + 1.0), Vector2(blade + 1.5, ground_top - 4.0), GRASS_DARK, 1.2, true)
		blade += 7.0
	# Fill: kurzer Hüpfer bei jedem Tippen, dazwischen fällt sie wieder.
	var tau := fposmod(_time, FLAP_TIME)
	var bob := -90.0 * tau + 164.0 * tau * tau
	var fill_center := Vector2(window.position.x + window.size.x * 0.3, gap_center + 6.0 + bob)
	_sprite(FILL_FLIGHT, fill_center, 40.0, false, clampf((-90.0 + 328.0 * tau) / 400.0, -0.35, 0.35))
	# Tipp-Kreise an der Stelle, an die der Finger tippt.
	if tau < 0.3:
		var spot := Vector2(window.end.x - 26.0, window.end.y - 30.0)
		var grow := tau / 0.3
		for ring in 2:
			var radius := 6.0 + grow * 12.0 + float(ring) * 6.0
			PaperDraw.marker(self, PaperDraw.circle_points(spot, radius, 70 + ring, 0.6), Color(TAP_RED, (1.0 - grow) * (0.9 - float(ring) * 0.35)), 2.0)
		draw_circle(spot, 4.0, Color(TAP_RED, 1.0 - grow * 0.6))


func _draw_pipe(window: Rect2, pipe_x: float, gap_center: float, ground_top: float) -> void:
	var gap := 42.0
	var pipe_w := 22.0
	var cap := Vector2(29.0, 12.0)
	var cap_x := pipe_x - (cap.x - pipe_w) * 0.5
	if cap_x > window.end.x - 2.0 or cap_x + cap.x < window.position.x + 2.0:
		return
	var left := maxf(pipe_x, window.position.x + 2.0)
	var right := minf(pipe_x + pipe_w, window.end.x - 2.0)
	if right > left:
		var top_end := gap_center - gap * 0.5 - cap.y + 3.0
		if top_end > window.position.y + 3.0:
			draw_texture_rect(PIPE_BODY, Rect2(left, window.position.y + 2.0, right - left, top_end - window.position.y - 2.0), false)
		var bottom_start := gap_center + gap * 0.5 + cap.y - 3.0
		if ground_top > bottom_start:
			draw_texture_rect(PIPE_BODY, Rect2(left, bottom_start, right - left, ground_top - bottom_start + 2.0), false)
	# Kappen nur ganz im Fenster, damit nichts über den Rand ragt.
	if cap_x > window.position.x + 1.0 and cap_x + cap.x < window.end.x - 1.0:
		draw_set_transform(Vector2(cap_x + cap.x * 0.5, gap_center - gap * 0.5 - cap.y * 0.5), PI, Vector2.ONE)
		draw_texture_rect(PIPE_CAP, Rect2(-cap * 0.5, cap), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_texture_rect(PIPE_CAP, Rect2(cap_x, gap_center + gap * 0.5, cap.x, cap.y), false)


# --- Lemon Jump --------------------------------------------------------------

func _draw_jump(window: Rect2) -> void:
	var base_y := window.end.y - 22.0
	var platform_h := 10.0
	_sprite(PLATFORM, Vector2(window.position.x + window.size.x * 0.24, window.position.y + 30.0), platform_h * 0.85)
	_sprite(PLATFORM, Vector2(window.position.x + window.size.x * 0.76, window.position.y + 52.0), platform_h * 0.85)
	var twinkle := 0.85 + sin(_time * 4.0) * 0.15
	_sprite(STAR, Vector2(window.position.x + window.size.x * 0.24, window.position.y + 18.0), 16.0 * twinkle)
	# Breite Plattform unten, Fill hüpft darauf und wandert hin und her.
	var platform_w := window.size.x * 0.72
	draw_texture_rect(PLATFORM, Rect2(window.position.x + (window.size.x - platform_w) * 0.5, base_y, platform_w, platform_h * 1.4), false)
	var sway := sin(_time * 1.7)
	var tau := fposmod(_time, BOUNCE_TIME) / BOUNCE_TIME
	var hop := 4.0 * tau * (1.0 - tau) * 42.0
	var fill_x := window.position.x + window.size.x * 0.5 + sway * platform_w * 0.34
	var fill_center := Vector2(fill_x, base_y - 17.0 - hop)
	var moving_left := cos(_time * 1.7) < 0.0
	_sprite(FILL_JUMP, fill_center, 38.0, moving_left)
	# Sprungstaub beim Aufkommen.
	if tau < 0.15 or tau > 0.95:
		for side in [-1.0, 1.0]:
			draw_circle(Vector2(fill_x + side * 12.0, base_y + 1.0), 2.4, Color(PRINT, 0.35))


# --- Fill Catcher ------------------------------------------------------------

func _draw_catcher(window: Rect2) -> void:
	var counter_top := window.end.y - 14.0
	draw_rect(Rect2(window.position.x + 2.0, counter_top, window.size.x - 4.0, window.end.y - counter_top - 2.0), WOOD)
	PaperDraw.marker(self, PaperDraw.wobble_line(Vector2(window.position.x + 2.0, counter_top), Vector2(window.end.x - 2.0, counter_top), 9, 0.6, 6.0), WOOD_DARK, 1.8)
	var plank := window.position.x + window.size.x * 0.25
	while plank < window.end.x - 4.0:
		draw_line(Vector2(plank, counter_top + 2.0), Vector2(plank, window.end.y - 3.0), Color(WOOD_DARK, 0.6), 1.2)
		plank += window.size.x * 0.25
	var cycle := int(floor(_time / CATCH_TIME))
	var tau := fposmod(_time, CATCH_TIME) / CATCH_TIME
	var spot_now: float = CATCH_SPOTS[cycle % CATCH_SPOTS.size()]
	var spot_before: float = CATCH_SPOTS[(cycle + CATCH_SPOTS.size() - 1) % CATCH_SPOTS.size()]
	var catch_y := counter_top - 30.0
	# Fallender Gegenstand: abwechselnd Zitrone und Stern.
	var item_x := window.position.x + window.size.x * spot_now
	var item_y := lerpf(window.position.y + 8.0, catch_y, tau)
	if cycle % 2 == 0:
		_sprite(LEMON, Vector2(item_x, item_y), 22.0, false, sin(_time * 3.0) * 0.4)
	else:
		_sprite(STAR, Vector2(item_x, item_y), 20.0, false, _time * 1.5)
	# Fill läuft rechtzeitig unter den Gegenstand.
	var move := smoothstep(0.0, 0.6, tau)
	var fill_x := window.position.x + window.size.x * lerpf(spot_before, spot_now, move)
	var fill_center := Vector2(fill_x, counter_top - 18.0)
	_sprite(FILL_CATCH, fill_center, 38.0, spot_now < spot_before)
	# Funkeln beim Fangen.
	if tau < 0.22 and cycle > 0:
		var catch_x := window.position.x + window.size.x * spot_before
		var burst := tau / 0.22
		for index in 5:
			var angle := -PI * 0.9 + PI * 0.8 * float(index) / 4.0
			var at := Vector2(catch_x, catch_y) + Vector2(cos(angle), sin(angle)) * (8.0 + burst * 14.0)
			draw_colored_polygon(PaperDraw.star_points(at, 3.6, 0.45, 4), Color(HIGHLIGHT.darkened(0.1), 1.0 - burst))
	if mode == "drag":
		# Doppelpfeil unter Fill: „ziehen“.
		var arrow_y := counter_top + 6.0
		var from := Vector2(fill_x - 22.0, arrow_y)
		var to := Vector2(fill_x + 22.0, arrow_y)
		PaperDraw.marker(self, PaperDraw.wobble_line(from, to, 13, 0.4, 5.0), PAPER, 2.0)
		for tip in [[from, 1.0], [to, -1.0]]:
			var point: Vector2 = tip[0]
			var direction: float = tip[1]
			draw_line(point, point + Vector2(direction * 5.0, -4.0), PAPER, 2.0, true)
			draw_line(point, point + Vector2(direction * 5.0, 4.0), PAPER, 2.0, true)


# --- Bedien-Zeichen ----------------------------------------------------------

func _draw_control_hint(window: Rect2) -> void:
	match mode:
		"hold":
			# Zwei Papier-Pfeiltasten; die passende leuchtet, solange Fill dorthin wandert.
			var left_on := cos(_time * 1.7) < 0.0
			_draw_key(Rect2(window.position.x + 6.0, window.end.y - 24.0, 22.0, 18.0), "←", left_on)
			_draw_key(Rect2(window.end.x - 28.0, window.end.y - 24.0, 22.0, 18.0), "→", not left_on)
		"tilt":
			_draw_phone(Vector2(window.end.x - 20.0, window.position.y + 24.0), -sin(_time * 1.7) * 0.35)


func _draw_key(rect: Rect2, glyph: String, active: bool) -> void:
	var fill := HIGHLIGHT if active else PAPER
	var offset := Vector2(0, 1.5) if active else Vector2.ZERO
	var body := Rect2(rect.position + offset, rect.size)
	if not active:
		draw_rect(Rect2(rect.position + Vector2(1, 2), rect.size), Color(0.2, 0.13, 0.05, 0.2))
	draw_colored_polygon(PaperDraw.torn_rect(body, 5, 0.5), fill)
	PaperDraw.marker(self, PaperDraw.wobble_rect(body, 6, 0.5, 4.0), Color(PRINT, 0.9), 1.6)
	var font := FillTheme.bold_font()
	var text_size := font.get_string_size(glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 11)
	draw_string(font, body.get_center() + Vector2(-text_size.x * 0.5, 4.0), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK)


func _draw_phone(center: Vector2, angle: float) -> void:
	draw_set_transform(center, angle, Vector2.ONE)
	var body := Rect2(Vector2(-10, -16), Vector2(20, 32))
	draw_colored_polygon(PaperDraw.torn_rect(body, 8, 0.4), Color("#E8F1F8"))
	PaperDraw.marker(self, PaperDraw.wobble_rect(body, 9, 0.4, 4.0), INK, 1.8)
	draw_circle(Vector2(0, 11), 1.6, INK)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Schwung-Bogen über dem Gerät.
	draw_arc(center, 22.0, -PI * 0.5 - 0.5, -PI * 0.5 + 0.5, 10, Color(PRINT, 0.6), 1.6, true)
