class_name JourneyDecor
extends Control

## Kritzeleien am Wegrand der Führerschein-Reise (1280×720-Bühne), bewusst
## dünner und blasser als die handgezeichneten Stationen:
## - Medien („Medienstadt“): Stadt-Silhouette mit Funkturm und Kino,
##   eingeklebte Zeitungsschnipsel, Sprechblasen, Litfaßsäule, Filmstreifen.
## - Code („Roboterland“): Zahnräder, Klammern, Pfeil-Befehle, Roboter,
##   Schaltkreis-Bäume, Bahnsignal, Lineal und Bleistift-Notizen.
## Freie Flächen: zwischen Kopfzeile und Weg sowie unten rechts neben dem Zettel.

const PENCIL := Color(0.36, 0.30, 0.22, 0.55)
const INK := Color(0.23, 0.20, 0.15, 0.6)

var scheme_id := "medien":
	set(value):
		scheme_id = value
		queue_redraw()
var accent := Color("#6C5CE7"):
	set(value):
		accent = value
		queue_redraw()
## 0…1, lässt die Funkwellen pulsieren (bei reduzierter Bewegung fest).
var pulse := 0.5:
	set(value):
		pulse = value
		queue_redraw()
var _pulse_tween: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not SaveManager.is_reduced_motion():
		_pulse_tween = create_tween().set_loops()
		_pulse_tween.tween_property(self, "pulse", 1.0, 1.1).set_trans(Tween.TRANS_SINE)
		_pulse_tween.tween_property(self, "pulse", 0.0, 1.1).set_trans(Tween.TRANS_SINE)


func _exit_tree() -> void:
	if _pulse_tween != null and _pulse_tween.is_valid():
		_pulse_tween.kill()


func _draw() -> void:
	if scheme_id == "code":
		_draw_code()
	else:
		_draw_media()


func _font() -> Font:
	return FillTheme.regular_font()


func _note(text: String, at: Vector2, font_size: int, color: Color, angle: float = 0.0) -> void:
	draw_set_transform(at, angle, Vector2.ONE)
	draw_string(_font(), Vector2.ZERO, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _box(rect: Rect2, fill: Color, line: Color, seed_value: int, width: float = 2.0) -> void:
	draw_colored_polygon(PaperDraw.torn_rect(rect, seed_value, 0.6), fill)
	PaperDraw.marker(self, PaperDraw.wobble_rect(rect, seed_value + 1, 0.7, 4.0), line, width)


func _tape(at: Vector2, angle: float, color: Color, seed_value: int, tape_size := Vector2(56, 18)) -> void:
	draw_set_transform(at, angle, Vector2.ONE)
	var shifted := PackedVector2Array()
	for point in PaperDraw.tape_polygon(tape_size, seed_value):
		shifted.append(point - tape_size * 0.5)
	draw_colored_polygon(shifted, Color(color, 0.55))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# --- Medienstadt -------------------------------------------------------------

func _draw_media() -> void:
	var soft := Color(accent.lightened(0.55), 0.55)
	var rose := Color("#F6C9D2", 0.6)
	var sky := Color("#D6ECFA", 0.7)
	# Stadt-Silhouette über dem Weg, rechts neben der Führerscheinkarte.
	var ground := 262.0
	PaperDraw.marker(self, PaperDraw.wobble_line(Vector2(770, ground), Vector2(1250, ground), 3, 1.0), PENCIL, 1.8)
	_house(Rect2(785, ground - 62, 58, 62), sky, 11, "antenna")
	_house(Rect2(850, ground - 92, 46, 92), rose, 12, "windows")
	_radio_tower(Vector2(935, ground))
	_cinema(Rect2(985, ground - 78, 116, 78))
	_house(Rect2(1110, ground - 58, 52, 58), soft, 14, "dish")
	_house(Rect2(1170, ground - 86, 60, 86), sky, 15, "windows")
	# Eingeklebte Schnipsel links oben.
	_newspaper(Rect2(258, 108, 132, 86), -0.07, 21)
	_bubble(Rect2(410, 120, 104, 58), "Hallo!", 22, false)
	_wifi(Vector2(330, 246), 26.0)
	_star(Vector2(470, 228), 10.0, Color("#F2A33A"))
	# Unten rechts: Litfaßsäule, Filmstreifen, Kamera, Noten.
	_advert_pillar(Vector2(612, 612))
	_film_strip(Rect2(700, 640, 230, 46), 0.03, 31)
	_bubble(Rect2(745, 520, 86, 52), "?", 32, true)
	_camera(Vector2(1010, 560))
	_notes(Vector2(1120, 520))
	_newspaper(Rect2(1105, 600, 120, 78), 0.06, 33)
	_star(Vector2(905, 545), 8.0, Color("#E57B8C"))


func _house(rect: Rect2, fill: Color, seed_value: int, extra: String) -> void:
	_box(rect, fill, INK, seed_value)
	var roof := PackedVector2Array([rect.position + Vector2(-4, 0), Vector2(rect.get_center().x, rect.position.y - 16), Vector2(rect.end.x + 4, rect.position.y)])
	PaperDraw.marker(self, roof, INK, 2.0)
	var wy := rect.position.y + 12.0
	while wy < rect.end.y - 16.0:
		var wx := rect.position.x + 9.0
		while wx < rect.end.x - 12.0:
			draw_rect(Rect2(wx, wy, 9, 9), Color(1, 1, 1, 0.7))
			draw_rect(Rect2(wx, wy, 9, 9), Color(INK, 0.45), false, 1.2)
			wx += 16.0
		wy += 18.0
	var top := Vector2(rect.get_center().x, rect.position.y - 16)
	match extra:
		"antenna":
			draw_line(top, top + Vector2(0, -16), INK, 1.8, true)
			draw_line(top + Vector2(-8, -12), top + Vector2(8, -12), INK, 1.8, true)
			draw_line(top + Vector2(-5, -6), top + Vector2(5, -6), INK, 1.8, true)
		"dish":
			draw_arc(top + Vector2(10, -6), 8.0, 0.4, PI - 0.2, 10, INK, 1.8, true)
			draw_line(top + Vector2(10, -6), top + Vector2(10, 4), INK, 1.6, true)


func _radio_tower(base: Vector2) -> void:
	var top := base + Vector2(0, -168)
	PaperDraw.marker(self, PackedVector2Array([base + Vector2(-18, 0), top]), INK, 2.0)
	PaperDraw.marker(self, PackedVector2Array([base + Vector2(18, 0), top]), INK, 2.0)
	var y := 20.0
	while y < 160.0:
		var w := 18.0 * (1.0 - y / 168.0)
		draw_line(base + Vector2(-w, -y), base + Vector2(w, -y - 14.0), Color(INK, 0.5), 1.3, true)
		y += 22.0
	draw_circle(top, 5.0, Color("#E57B8C"))
	for ring in 3:
		var radius := 14.0 + ring * 11.0 + pulse * 4.0
		var alpha := (0.65 - ring * 0.18) * (0.6 + pulse * 0.4)
		draw_arc(top, radius, -PI * 0.85, -PI * 0.55, 10, Color(accent, alpha), 2.0, true)
		draw_arc(top, radius, -PI * 0.45, -PI * 0.15, 10, Color(accent, alpha), 2.0, true)


func _cinema(rect: Rect2) -> void:
	_box(rect, Color("#FFE7A8", 0.7), INK, 41)
	var sign_rect := Rect2(rect.position + Vector2(14, 10), Vector2(rect.size.x - 28, 26))
	_box(sign_rect, Color("#E05A4F", 0.85), INK, 42, 1.6)
	_note("KINO", sign_rect.position + Vector2(22, 20), 18, Color(1, 1, 1, 0.95))
	var door := Rect2(rect.get_center().x - 12, rect.end.y - 30, 24, 30)
	draw_rect(door, Color(accent, 0.35))
	draw_rect(door, Color(INK, 0.6), false, 1.4)
	# Kleine Lämpchen über dem Schild.
	for index in 6:
		draw_circle(Vector2(rect.position.x + 14 + index * 18, rect.position.y + 4), 2.6, Color("#F2A33A", 0.6 + pulse * 0.4))


func _newspaper(rect: Rect2, angle: float, seed_value: int) -> void:
	var center := rect.get_center()
	draw_set_transform(center, angle, Vector2.ONE)
	var local := Rect2(-rect.size * 0.5, rect.size)
	var outline := PaperDraw.torn_rect(local, seed_value, 1.4)
	var shadow := PackedVector2Array()
	for point in outline:
		shadow.append(point + Vector2(2, 4))
	draw_colored_polygon(shadow, Color(0.12, 0.08, 0.03, 0.14))
	draw_colored_polygon(outline, Color("#F4F1EA"))
	draw_rect(Rect2(local.position + Vector2(10, 10), Vector2(local.size.x * 0.6, 7)), Color(INK, 0.55))
	var y := local.position.y + 26.0
	var column := 0
	while y < local.end.y - 8.0:
		var half := (local.size.x - 30.0) * 0.5
		for col in 2:
			var x0 := local.position.x + 10.0 + col * (half + 10.0)
			draw_line(Vector2(x0, y), Vector2(x0 + half * (0.7 if (column + col) % 3 == 0 else 1.0), y), Color(PENCIL, 0.45), 1.4)
		y += 8.0
		column += 1
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_tape(rect.position + Vector2(rect.size.x * 0.5, 2), angle - 0.1, Color("#F6C945"), seed_value)


func _bubble(rect: Rect2, text: String, seed_value: int, tail_left: bool) -> void:
	var outline := PaperDraw.wobble_rect(rect, seed_value, 0.8, 18.0)
	draw_colored_polygon(PaperDraw.torn_rect(rect, seed_value, 0.8), Color(1, 1, 1, 0.85))
	PaperDraw.marker(self, outline, Color(accent, 0.7), 2.2)
	var base_x := rect.position.x + (18.0 if tail_left else rect.size.x - 34.0)
	var tail := PackedVector2Array([Vector2(base_x, rect.end.y - 1), Vector2(base_x + (-8.0 if tail_left else 22.0), rect.end.y + 16), Vector2(base_x + 16, rect.end.y - 1)])
	draw_colored_polygon(tail, Color(1, 1, 1, 0.85))
	PaperDraw.marker(self, tail, Color(accent, 0.7), 2.0)
	var font := _font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
	draw_string(font, Vector2(rect.get_center().x - width * 0.5, rect.get_center().y + 7), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(accent.darkened(0.25), 0.9))


func _wifi(center: Vector2, size_value: float) -> void:
	draw_circle(center, 3.5, Color(accent, 0.8))
	for ring in 3:
		var radius := size_value * (0.35 + ring * 0.3)
		draw_arc(center, radius, -PI * 0.78, -PI * 0.22, 12, Color(accent, 0.75 - ring * 0.15), 2.4, true)


func _star(center: Vector2, radius: float, color: Color) -> void:
	var points := PaperDraw.star_points(center, radius)
	draw_colored_polygon(points, Color(color, 0.25))
	PaperDraw.marker(self, points, Color(color, 0.75), 1.8)


func _advert_pillar(base: Vector2) -> void:
	var rect := Rect2(base + Vector2(-24, -112), Vector2(48, 112))
	_box(rect, Color("#EFE6D2", 0.85), INK, 51)
	draw_arc(Vector2(base.x, rect.position.y), 28.0, PI, TAU, 14, INK, 2.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(base.x - 6, rect.position.y - 28), Vector2(base.x + 6, rect.position.y - 28), Vector2(base.x, rect.position.y - 38)]), Color(accent, 0.6))
	_box(Rect2(rect.position + Vector2(6, 14), Vector2(36, 34)), Color(accent.lightened(0.4), 0.8), Color(INK, 0.5), 52, 1.4)
	_box(Rect2(rect.position + Vector2(8, 56), Vector2(32, 40)), Color("#F6C9D2", 0.9), Color(INK, 0.5), 53, 1.4)
	_star(rect.position + Vector2(24, 31), 7.0, Color("#F2A33A"))


func _film_strip(rect: Rect2, angle: float, seed_value: int) -> void:
	var center := rect.get_center()
	draw_set_transform(center, angle, Vector2.ONE)
	var local := Rect2(-rect.size * 0.5, rect.size)
	draw_colored_polygon(PaperDraw.torn_rect(local, seed_value, 0.8), Color(0.25, 0.22, 0.2, 0.75))
	var x := local.position.x + 6.0
	while x < local.end.x - 8.0:
		draw_rect(Rect2(x, local.position.y + 4, 6, 5), Color(1, 1, 1, 0.85))
		draw_rect(Rect2(x, local.end.y - 9, 6, 5), Color(1, 1, 1, 0.85))
		x += 13.0
	var frame_w := (local.size.x - 24.0) / 4.0
	var colors := [Color("#D6ECFA"), Color("#F6C9D2"), Color("#FFE7A8"), Color(accent.lightened(0.5))]
	for index in 4:
		var frame := Rect2(local.position.x + 6.0 + index * (frame_w + 4.0), local.position.y + 12, frame_w, local.size.y - 24)
		draw_rect(frame, Color(colors[index], 0.9))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_tape(rect.position + Vector2(8, rect.size.y * 0.5), 1.4, Color("#B39DDB"), seed_value)


func _camera(center: Vector2) -> void:
	var body := Rect2(center + Vector2(-36, -22), Vector2(72, 46))
	_box(body, Color(accent.lightened(0.5), 0.8), INK, 61)
	draw_rect(Rect2(center + Vector2(-14, -32), Vector2(24, 11)), Color(INK, 0.45))
	draw_circle(center + Vector2(0, 2), 15.0, Color(1, 1, 1, 0.9))
	PaperDraw.marker(self, PaperDraw.circle_points(center + Vector2(0, 2), 15.0, 62), INK, 2.0)
	PaperDraw.marker(self, PaperDraw.circle_points(center + Vector2(0, 2), 8.0, 63), Color(accent, 0.8), 2.0)
	draw_circle(center + Vector2(26, -14), 3.0, Color("#E05A4F", 0.5 + pulse * 0.5))


func _notes(at: Vector2) -> void:
	for index in 2:
		var p := at + Vector2(index * 34.0, index * -10.0)
		draw_circle(p, 6.0, Color(accent, 0.6))
		draw_line(p + Vector2(5, 0), p + Vector2(5, -26), Color(accent, 0.7), 2.0, true)
		draw_line(p + Vector2(5, -26), p + Vector2(14, -20), Color(accent, 0.7), 2.0, true)


# --- Roboterland --------------------------------------------------------------

func _draw_code() -> void:
	var blue := Color(accent, 0.65)
	var green := Color("#4FA37A", 0.7)
	# Links oben: Zahnräder, Klammern und Pfeil-Befehle.
	_gear(Vector2(292, 150), 30.0, 10, blue)
	_gear(Vector2(338, 196), 20.0, 8, green)
	_note("{   }", Vector2(390, 172), 54, Color(accent, 0.45))
	_command_row(Vector2(372, 220), ["↑", "→", "↻"])
	# Rechts oben: Roboter, Schaltkreis-Bäume, Notiz.
	_robot(Vector2(830, 170))
	_circuit_tree(Vector2(950, 250), 120.0, green, 71)
	_note("wiederhole 3 ×", Vector2(1000, 128), 20, PENCIL, -0.05)
	_note("↻", Vector2(1150, 112), 30, Color(accent, 0.55))
	# Unten rechts: Bahnsignal, Notiz, Zahnrad, Lineal.
	_signal(Vector2(615, 640))
	_note("wenn Weg frei, dann fahr los", Vector2(680, 560), 18, PENCIL, -0.03)
	_command_row(Vector2(690, 590), ["→", "→", "↓", "→"])
	_gear(Vector2(1010, 600), 26.0, 9, blue)
	_robot_arm(Vector2(1120, 610))
	_circuit_tree(Vector2(1222, 668), 110.0, blue, 72)
	_ruler(Rect2(560, 676, 680, 28))


func _gear(center: Vector2, radius: float, teeth: int, color: Color) -> void:
	var points := PackedVector2Array()
	var steps := teeth * 4
	for index in steps + 1:
		var angle := TAU * float(index) / float(steps)
		var r := radius if (index % 4) < 2 else radius * 0.78
		points.append(center + Vector2(cos(angle), sin(angle)) * r)
	draw_colored_polygon(points, Color(color, 0.18))
	PaperDraw.marker(self, points, color, 2.0)
	PaperDraw.marker(self, PaperDraw.circle_points(center, radius * 0.32, teeth), color, 2.0)


func _command_row(at: Vector2, symbols: Array) -> void:
	var font := _font()
	for index in symbols.size():
		var rect := Rect2(at + Vector2(index * 40.0, 0), Vector2(34, 34))
		_box(rect, Color(1, 1, 1, 0.75), Color(accent, 0.6), 80 + index, 1.8)
		var text := str(symbols[index])
		var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		draw_string(font, Vector2(rect.get_center().x - width * 0.5, rect.get_center().y + 8), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(accent.darkened(0.2), 0.85))


func _robot(at: Vector2) -> void:
	var head := Rect2(at + Vector2(-26, -44), Vector2(52, 38))
	var body := Rect2(at + Vector2(-32, 0), Vector2(64, 54))
	_box(body, Color(accent.lightened(0.5), 0.7), INK, 91)
	_box(head, Color("#E8F4EE", 0.9), INK, 92)
	draw_line(head.position + Vector2(26, 0), head.position + Vector2(26, -14), INK, 2.0, true)
	draw_circle(head.position + Vector2(26, -16), 4.0, Color("#E05A4F", 0.5 + pulse * 0.5))
	draw_circle(head.position + Vector2(16, 18), 5.0, Color(INK, 0.8))
	draw_circle(head.position + Vector2(36, 18), 5.0, Color(INK, 0.8))
	draw_arc(head.position + Vector2(26, 26), 8.0, 0.3, PI - 0.3, 8, Color(INK, 0.8), 1.8, true)
	for index in 3:
		draw_rect(Rect2(body.position + Vector2(12 + index * 14, 14), Vector2(9, 9)), [Color("#F2A33A"), Color("#4FA37A"), Color("#E57B8C")][index])
	PaperDraw.marker(self, PackedVector2Array([body.position + Vector2(0, 12), body.position + Vector2(-18, 30), body.position + Vector2(-12, 44)]), INK, 2.0)
	PaperDraw.marker(self, PackedVector2Array([body.position + Vector2(64, 12), body.position + Vector2(82, 0), body.position + Vector2(88, -14)]), INK, 2.0)


func _circuit_tree(base: Vector2, height: float, color: Color, seed_value: int) -> void:
	var trunk_top := base + Vector2(0, -height)
	PaperDraw.marker(self, PaperDraw.wobble_line(base, trunk_top, seed_value, 0.6), color, 2.4)
	var generator := PaperDraw.rng(seed_value)
	var y := height * 0.3
	var side := 1.0
	while y < height:
		var start := base + Vector2(0, -y)
		var reach := generator.randf_range(18.0, 34.0) * side
		var rise := generator.randf_range(10.0, 22.0)
		var bend := start + Vector2(reach, 0)
		var tip := bend + Vector2(0, -rise)
		PaperDraw.marker(self, PackedVector2Array([start, bend, tip]), color, 2.0)
		draw_circle(tip, 4.0, Color(color, 0.9))
		draw_circle(tip, 1.8, Color(1, 1, 1, 0.9))
		y += generator.randf_range(14.0, 22.0)
		side = -side
	draw_circle(trunk_top, 5.0, Color(color, 0.9))


func _signal(base: Vector2) -> void:
	PaperDraw.marker(self, PackedVector2Array([base, base + Vector2(0, -96)]), INK, 2.4)
	var head := Rect2(base + Vector2(-13, -126), Vector2(26, 46))
	_box(head, Color(0.25, 0.22, 0.2, 0.8), INK, 101, 1.6)
	draw_circle(head.position + Vector2(13, 12), 7.0, Color("#E05A4F", 0.35))
	draw_circle(head.position + Vector2(13, 33), 7.0, Color("#5FD08A", 0.55 + pulse * 0.45))
	draw_line(base + Vector2(-16, 0), base + Vector2(16, 0), INK, 2.4, true)


func _robot_arm(base: Vector2) -> void:
	var joint := base + Vector2(-20, -46)
	var hand := joint + Vector2(44, -14)
	_box(Rect2(base + Vector2(-34, -10), Vector2(40, 14)), Color(accent.lightened(0.5), 0.7), INK, 111, 1.8)
	PaperDraw.marker(self, PackedVector2Array([base + Vector2(-14, -10), joint, hand]), Color(accent, 0.75), 5.0)
	draw_circle(joint, 6.0, Color("#F2A33A", 0.9))
	draw_line(hand, hand + Vector2(10, -8), INK, 2.0, true)
	draw_line(hand, hand + Vector2(12, 6), INK, 2.0, true)


func _ruler(rect: Rect2) -> void:
	_box(rect, Color("#FFE7A8", 0.75), Color(INK, 0.55), 121, 1.8)
	var x := rect.position.x + 10.0
	var index := 0
	while x < rect.end.x - 6.0:
		var long := index % 5 == 0
		draw_line(Vector2(x, rect.position.y), Vector2(x, rect.position.y + (12.0 if long else 6.0)), Color(INK, 0.6), 1.2)
		if index % 10 == 0:
			draw_string(_font(), Vector2(x - 4, rect.end.y - 2), str(index / 10), HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(INK, 0.55))
		x += 8.0
		index += 1
