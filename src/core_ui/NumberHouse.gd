class_name NumberHouse
extends Control

## Kindgerechtes Zahlenhaus: Dachzahl oben, zwei Fenster unten.
## Genau eines der Fenster ist leer und zeigt ein Fragezeichen.

var roof_value := 10
var left_value := 0
var right_value := 0
var missing_side := "right"
var blank_label: Label

var _roof_label: Label
var _left_label: Label
var _right_label: Label
var _window_style: StyleBoxFlat


func _init() -> void:
	custom_minimum_size = Vector2(380, 225)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_window_style = FillTheme.rounded_style(Color.WHITE, 12, 0, 0)
	_window_style.border_color = FillTheme.TEAL_DEEP
	_window_style.border_width_left = 3
	_window_style.border_width_right = 3
	_window_style.border_width_top = 3
	_window_style.border_width_bottom = 3
	_roof_label = _make_label(0.28, 0.06, 0.72, 0.34, 38)
	_left_label = _make_label(0.13, 0.50, 0.42, 0.73, 36)
	_right_label = _make_label(0.58, 0.50, 0.87, 0.73, 36)
	add_child(_roof_label)
	add_child(_left_label)
	add_child(_right_label)


func setup(roof: int, left: int, right: int, missing: String) -> void:
	roof_value = roof
	left_value = left
	right_value = right
	missing_side = missing.to_lower()
	_refresh_labels()


func set_answer_text(text: String) -> void:
	if blank_label == null:
		return
	blank_label.text = "?" if text.strip_edges().is_empty() else text
	blank_label.add_theme_color_override("font_color", FillTheme.MUTED if text.strip_edges().is_empty() else FillTheme.TEAL_DEEP)


func _make_label(left: float, top: float, right: float, bottom: float, font_size: int) -> Label:
	var label := Label.new()
	label.anchor_left = left
	label.anchor_top = top
	label.anchor_right = right
	label.anchor_bottom = bottom
	label.offset_left = 0.0
	label.offset_top = 0.0
	label.offset_right = 0.0
	label.offset_bottom = 0.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, font_size, FillTheme.TEAL_DEEP)
	return label


func _refresh_labels() -> void:
	_roof_label.text = str(roof_value)
	var left_blank := missing_side == "left"
	var right_blank := missing_side == "right"
	_left_label.text = "?" if left_blank else str(left_value)
	_right_label.text = "?" if right_blank else str(right_value)
	_left_label.add_theme_color_override("font_color", FillTheme.MUTED if left_blank else FillTheme.TEAL_DEEP)
	_right_label.add_theme_color_override("font_color", FillTheme.MUTED if right_blank else FillTheme.TEAL_DEEP)
	blank_label = _left_label if left_blank else (_right_label if right_blank else null)


func _draw() -> void:
	var w := size.x
	var h := size.y
	var body := Rect2(w * 0.10, h * 0.44, w * 0.80, h * 0.53)

	# Schornstein (liegt hinter dem Dach)
	var chimney := Rect2(w * 0.70, h * 0.09, w * 0.09, h * 0.24)
	draw_rect(chimney, FillTheme.LEMON_DARK, true)
	draw_rect(chimney, FillTheme.TEAL_DEEP, false, 3.0)
	draw_circle(Vector2(w * 0.36, h * 0.05), 5.0, Color(1, 1, 1, 0.55))
	draw_circle(Vector2(w * 0.43, h * 0.02), 7.0, Color(1, 1, 1, 0.35))

	# Dach
	var roof_points := PackedVector2Array([
		Vector2(w * 0.02, h * 0.44),
		Vector2(w * 0.50, h * 0.02),
		Vector2(w * 0.98, h * 0.44),
	])
	draw_colored_polygon(roof_points, FillTheme.YELLOW)
	var roof_outline := PackedVector2Array([
		Vector2(w * 0.02, h * 0.44),
		Vector2(w * 0.50, h * 0.02),
		Vector2(w * 0.98, h * 0.44),
		Vector2(w * 0.02, h * 0.44),
	])
	draw_polyline(roof_outline, FillTheme.TEAL_DEEP, 4.0, true)

	# Hauskörper
	draw_rect(body, Color("#FFFDF5"), true)
	draw_rect(body, FillTheme.TEAL_DEEP, false, 4.0)

	# Fenster
	var left_window := Rect2(w * 0.13, h * 0.50, w * 0.29, h * 0.23)
	var right_window := Rect2(w * 0.58, h * 0.50, w * 0.29, h * 0.23)
	draw_style_box(_window_style, left_window)
	draw_style_box(_window_style, right_window)

	# Tür mit Griff
	var door := Rect2(w * 0.44, h * 0.72, w * 0.12, h * 0.25)
	draw_rect(door, Color("#BFE9EC"), true)
	draw_rect(door, FillTheme.TEAL_DEEP, false, 3.0)
	draw_circle(Vector2(w * 0.535, h * 0.855), 2.5, FillTheme.TEAL_DEEP)
