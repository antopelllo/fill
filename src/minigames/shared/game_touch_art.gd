class_name GameTouchArt
extends Control

## Kleine, animierte Touch-Illustration für die "So geht's"-Karten.
## mode: "tap" (Finger tippt), "hold" (linke/rechte Taste halten),
##       "drag" (Finger zieht waagerecht), "tilt" (Gerät neigen).

var mode := "tap"

var _time := 0.0

const SKIN := Color("#FFD2A8")
const SKIN_OUTLINE := Color("#C77A3A")
const TEAL := Color("#0F6E78")
const AQUA := Color("#C9EFF1")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(112, 112)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	var radius := minf(size.x, size.y) * 0.5
	if radius <= 2.0:
		return
	var pulse := 0.5 + 0.5 * sin(_time * 2.8)

	draw_circle(center, radius * 0.94, Color("#EAF9F9"))
	draw_arc(center, radius * 0.88, 0.0, TAU, 56, Color("#BCE8EA"), 2.5, true)
	draw_circle(center + Vector2(0, radius * 0.70), radius * 0.54, Color(0.02, 0.22, 0.25, 0.06))

	match mode:
		"hold":
			_draw_hold(center, radius, pulse)
		"drag":
			_draw_drag(center, radius, pulse)
		"tilt":
			_draw_tilt(center, radius, pulse)
		_:
			_draw_tap(center, radius, pulse)


func _draw_tap(center: Vector2, radius: float, pulse: float) -> void:
	var tip := center + Vector2(0.0, -radius * 0.18)
	var ring_radius := radius * (0.34 + pulse * 0.12)
	draw_arc(tip, ring_radius, 0.0, TAU, 40, Color(0.10, 0.55, 0.60, 0.42 * (1.0 - pulse)), 3.0, true)
	_draw_finger(center, tip)
	draw_circle(tip, radius * 0.055, Color(1, 1, 1, 0.65 + pulse * 0.25))


func _draw_hold(center: Vector2, radius: float, pulse: float) -> void:
	var offset := radius * 0.34
	var left := center + Vector2(-offset, radius * 0.14)
	var right := center + Vector2(offset, radius * 0.14)
	var button_radius := radius * 0.25
	_draw_round_button(left, button_radius, pulse, -1.0)
	_draw_round_button(right, button_radius, 1.0 - pulse, 1.0)
	# Ein Daumen liegt auf der linken Taste.
	var fingertip := left + Vector2(-radius * 0.03, -radius * 0.16)
	draw_circle(fingertip, radius * 0.08, SKIN)
	draw_arc(fingertip, radius * 0.08, 0.0, TAU, 20, SKIN_OUTLINE, 2.0, true)


func _draw_tilt(center: Vector2, radius: float, pulse: float) -> void:
	var angle := sin(_time * 1.9) * 0.20
	draw_set_transform(center, angle, Vector2.ONE)
	var width := radius * 0.58
	var height := radius * 1.02
	var phone := StyleBoxFlat.new()
	phone.bg_color = Color(1, 1, 1, 0.98)
	phone.border_color = TEAL
	phone.border_width_left = 2
	phone.border_width_right = 2
	phone.border_width_top = 2
	phone.border_width_bottom = 2
	phone.corner_radius_top_left = int(radius * 0.10)
	phone.corner_radius_top_right = int(radius * 0.10)
	phone.corner_radius_bottom_left = int(radius * 0.10)
	phone.corner_radius_bottom_right = int(radius * 0.10)
	draw_style_box(phone, Rect2(-width * 0.5, -height * 0.5, width, height))
	draw_rect(Rect2(-width * 0.36, -height * 0.30, width * 0.72, height * 0.50), Color("#DDF4F7"), true)
	draw_circle(Vector2(0.0, height * 0.38), radius * 0.035, TEAL)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	var arrow_color := Color(0.10, 0.45, 0.50, 0.52)
	var arc_center := center + Vector2(0.0, radius * 0.14)
	draw_arc(arc_center, radius * 0.74, deg_to_rad(202.0), deg_to_rad(248.0), 18, arrow_color, 2.5, true)
	draw_arc(arc_center, radius * 0.74, deg_to_rad(292.0), deg_to_rad(338.0), 18, arrow_color, 2.5, true)
	var left_tip := arc_center + Vector2(cos(deg_to_rad(202.0)), sin(deg_to_rad(202.0))) * radius * 0.74
	var right_tip := arc_center + Vector2(cos(deg_to_rad(338.0)), sin(deg_to_rad(338.0))) * radius * 0.74
	draw_line(left_tip, left_tip + Vector2(radius * 0.10, -radius * 0.02), arrow_color, 2.5, true)
	draw_line(left_tip, left_tip + Vector2(-radius * 0.02, radius * 0.10), arrow_color, 2.5, true)
	draw_line(right_tip, right_tip + Vector2(-radius * 0.10, -radius * 0.02), arrow_color, 2.5, true)
	draw_line(right_tip, right_tip + Vector2(radius * 0.02, radius * 0.10), arrow_color, 2.5, true)
	draw_circle(center + Vector2(sin(_time * 2.2) * radius * 0.10, -radius * 0.02), radius * 0.045, Color(1, 1, 1, 0.72 + pulse * 0.2))


func _draw_drag(center: Vector2, radius: float, pulse: float) -> void:
	var y := center.y + radius * 0.08
	var left := center + Vector2(-radius * 0.70, 0.0)
	var right := center + Vector2(radius * 0.70, 0.0)
	var segments := 7
	for index in segments:
		var from_x := lerpf(left.x, right.x, float(index) / float(segments))
		var to_x := lerpf(left.x, right.x, (float(index) + 0.45) / float(segments))
		draw_line(Vector2(from_x, y + radius * 0.24), Vector2(to_x, y + radius * 0.24), Color(0.08, 0.45, 0.50, 0.35), 2.0, true)
	_draw_chevron(Vector2(left.x + radius * 0.05, y + radius * 0.24), radius * 0.16, -1.0)
	_draw_chevron(Vector2(right.x - radius * 0.05, y + radius * 0.24), radius * 0.16, 1.0)
	var tip := center + Vector2(sin(_time * 2.2) * radius * 0.32, -radius * 0.10)
	draw_arc(tip, radius * (0.30 + pulse * 0.06), 0.0, TAU, 36, Color(0.10, 0.55, 0.60, 0.35), 3.0, true)
	_draw_finger(center, tip)


func _draw_finger(center: Vector2, tip: Vector2) -> void:
	var direction := (tip - center).normalized()
	if direction.length() < 0.1:
		direction = Vector2.DOWN
	var base := center + Vector2(0.0, minf(custom_minimum_size.y * 0.30, size.y * 0.30))
	var side := Vector2(-direction.y, direction.x) * size.y * 0.075
	var fingertip := tip
	var outline_width := 2.0
	draw_line(base, fingertip, SKIN_OUTLINE, size.y * 0.17, true)
	draw_line(base, fingertip, SKIN, size.y * 0.13, true)
	draw_circle(base, size.y * 0.095, SKIN)
	draw_circle(fingertip, size.y * 0.095, SKIN)
	draw_arc(fingertip, size.y * 0.095, 0.0, TAU, 24, SKIN_OUTLINE, outline_width, true)
	draw_line(fingertip - side, fingertip + side, Color(1, 1, 1, 0.35), 2.0, true)


func _draw_round_button(center: Vector2, radius: float, pulse: float, direction: float) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(1, 1, 1, 0.96)
	box.corner_radius_top_left = int(radius * 0.46)
	box.corner_radius_top_right = int(radius * 0.46)
	box.corner_radius_bottom_left = int(radius * 0.46)
	box.corner_radius_bottom_right = int(radius * 0.46)
	box.border_width_left = 2
	box.border_width_right = 2
	box.border_width_top = 2
	box.border_width_bottom = 2
	box.border_color = Color(0.07, 0.38, 0.43, 0.55)
	draw_circle(center + Vector2(0, 2), radius * (1.0 + pulse * 0.05), Color(0.11, 0.45, 0.50, 0.10))
	draw_style_box(box, Rect2(center.x - radius, center.y - radius * 1.10, radius * 2.0, radius * 2.20))
	_draw_arrow(center, radius * 0.58, direction)


func _draw_arrow(center: Vector2, size_value: float, direction: float) -> void:
	var direction_vector := Vector2(direction, 0.0)
	draw_line(center - direction_vector * size_value * 0.45, center + direction_vector * size_value * 0.30, TEAL, 3.0, true)
	draw_line(center + direction_vector * size_value * 0.30, center + direction_vector * size_value * 0.02 + Vector2(-direction * size_value * 0.30, -size_value * 0.30), TEAL, 3.0, true)
	draw_line(center + direction_vector * size_value * 0.30, center + direction_vector * size_value * 0.02 + Vector2(-direction * size_value * 0.30, size_value * 0.30), TEAL, 3.0, true)


func _draw_chevron(center: Vector2, size_value: float, direction: float) -> void:
	draw_line(center + Vector2(direction * size_value * 0.5, 0.0), center, Color(0.08, 0.45, 0.50, 0.55), 2.5, true)
	draw_line(center, center + Vector2(direction * size_value * 0.5, -size_value * 0.6), Color(0.08, 0.45, 0.50, 0.55), 2.5, true)
	draw_line(center, center + Vector2(direction * size_value * 0.5, size_value * 0.6), Color(0.08, 0.45, 0.50, 0.55), 2.5, true)
