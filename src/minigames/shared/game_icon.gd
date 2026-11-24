class_name GameIcon
extends Control

## Spielspezifische Karten-Icons für den Mini-Spiele-Hub.
## Bewusst als kleine Vektor-Szenen, damit die drei Karten nicht
## alle dasselbe Fill-Maskottchen zeigen.

var mode := "flight"

var _time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(110, 110)
	set_process(true)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	if size.x <= 2.0 or size.y <= 2.0:
		return
	match mode:
		"jump":
			_draw_jump(bounds)
		"catch":
			_draw_catches(bounds)
		_:
			_draw_flight(bounds)


func _rounded(bounds: Rect2, color: Color, radius: int = 22) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.corner_radius_top_left = radius
	box.corner_radius_top_right = radius
	box.corner_radius_bottom_left = radius
	box.corner_radius_bottom_right = radius
	draw_style_box(box, bounds)


func _draw_flight(bounds: Rect2) -> void:
	_rounded(bounds, Color("#B8F1EA"))
	var sun_center := Vector2(bounds.size.x * 0.78, bounds.size.y * 0.20)
	draw_circle(sun_center, bounds.size.x * 0.15, Color("#FFE36E"))
	for index in 8:
		var angle := TAU * float(index) / 8.0
		draw_line(sun_center + Vector2(cos(angle), sin(angle)) * bounds.size.x * 0.17, sun_center + Vector2(cos(angle), sin(angle)) * bounds.size.x * 0.24, Color(1, 0.89, 0.42, 0.75), 2.0, true)
	_draw_cloud(Vector2(bounds.size.x * 0.25, bounds.size.y * 0.30), bounds.size.x * 0.22, Color(1, 1, 1, 0.8))
	var pipe := Rect2(bounds.size.x * 0.20, -10, bounds.size.x * 0.20, bounds.size.y * 0.65)
	draw_rect(pipe, Color("#4CB85C"))
	draw_rect(Rect2(pipe.position, Vector2(7, pipe.size.y)), Color("#7BE08A"))
	draw_rect(Rect2(Vector2(pipe.end.x - 7, pipe.position.y), Vector2(7, pipe.size.y)), Color("#2E7D3A"))
	draw_rect(Rect2(pipe.position.x - 6, pipe.end.y - 18, pipe.size.x + 12, 18), Color("#4CB85C"))
	draw_rect(Rect2(pipe.position.x - 6, pipe.end.y - 18, pipe.size.x + 12, 18), Color("#1E5A2A"), false, 2.0)
	# Zitronen-Bonus
	var lemon := Vector2(bounds.size.x * 0.67, bounds.size.y * 0.58)
	draw_circle(lemon, bounds.size.x * 0.14, Color("#FFE14D"))
	draw_circle(lemon + Vector2(-4, -5), bounds.size.x * 0.035, Color(1, 1, 1, 0.7))
	draw_circle(lemon + Vector2(5, -8), bounds.size.x * 0.045, Color("#4CAF50"))


func _draw_jump(bounds: Rect2) -> void:
	_rounded(bounds, Color("#B8F1EA"))
	var sun_center := Vector2(bounds.size.x * 0.80, bounds.size.y * 0.18)
	draw_circle(sun_center, bounds.size.x * 0.13, Color("#FFE36E"))
	# Zwei Plattformen
	_draw_platform(Vector2(bounds.size.x * 0.18, bounds.size.y * 0.67), bounds.size.x * 0.42, Color("#7BD389"), Color("#2E7D32"))
	_draw_platform(Vector2(bounds.size.x * 0.53, bounds.size.y * 0.42), bounds.size.x * 0.34, Color("#63C7FF"), Color("#1769E0"))
	draw_circle(Vector2(bounds.size.x * 0.76, bounds.size.y * 0.26), bounds.size.x * 0.055, Color("#FFD54F"))
	_draw_star(Vector2(bounds.size.x * 0.42, bounds.size.y * 0.25), bounds.size.x * 0.075, Color("#FFD54F"), Color("#B8860B"))
	# Kleine Feder
	draw_circle(Vector2(bounds.size.x * 0.76, bounds.size.y * 0.72), bounds.size.x * 0.09, Color("#FF8A65"))
	draw_arc(Vector2(bounds.size.x * 0.76, bounds.size.y * 0.72), bounds.size.x * 0.09, 0.0, TAU, 24, Color("#8D3B00"), 2.0, true)


func _draw_catches(bounds: Rect2) -> void:
	_rounded(bounds, Color("#FFF0CF"))
	# Sonne und Zuckerstangen-Deko
	draw_circle(Vector2(bounds.size.x * 0.80, bounds.size.y * 0.20), bounds.size.x * 0.12, Color("#FFD54F"))
	for index in 12:
		var angle := TAU * float(index) / 12.0
		draw_circle(Vector2(bounds.size.x * 0.80, bounds.size.y * 0.20) + Vector2(cos(angle), sin(angle)) * bounds.size.x * 0.16, 2.0, Color(0.85, 0.45, 0.15, 0.45))
	# Fallende Leckerei
	_draw_star(Vector2(bounds.size.x * 0.30, bounds.size.y * 0.25), bounds.size.x * 0.095, Color("#FFD54F"), Color("#B8860B"))
	draw_circle(Vector2(bounds.size.x * 0.66, bounds.size.y * 0.35), bounds.size.x * 0.085, Color("#FFC928"))
	draw_circle(Vector2(bounds.size.x * 0.66, bounds.size.y * 0.35), bounds.size.x * 0.045, Color("#9A6B00"), false, 2.0)
	# Korb / Theke
	var basket := Rect2(bounds.size.x * 0.15, bounds.size.y * 0.69, bounds.size.x * 0.70, bounds.size.y * 0.16)
	draw_rect(basket, Color("#8A5A3B"))
	draw_rect(Rect2(basket.position, Vector2(basket.size.x, 6)), Color("#C98B5C"))
	for index in 5:
		var x := basket.position.x + 10 + index * (basket.size.x - 20) / 5.0
		draw_line(Vector2(x, basket.position.y + 7), Vector2(x + 6, basket.end.y - 2), Color(0.35, 0.18, 0.09, 0.35), 2.0)
	draw_line(Vector2(basket.position.x - 6, basket.position.y), Vector2(basket.end.x + 6, basket.position.y), Color("#0F4A54"), 3.0, true)
	draw_circle(Vector2(bounds.size.x * 0.50, bounds.size.y * 0.57), bounds.size.x * 0.13, Color("#FFE14D"))
	draw_circle(Vector2(bounds.size.x * 0.46, bounds.size.y * 0.54), bounds.size.x * 0.035, Color(1, 1, 1, 0.7))
	draw_circle(Vector2(bounds.size.x * 0.54, bounds.size.y * 0.51), bounds.size.x * 0.045, Color("#4CAF50"))


func _draw_cloud(center: Vector2, radius: float, color: Color) -> void:
	draw_circle(center, radius * 0.65, color)
	draw_circle(center + Vector2(-radius * 0.55, radius * 0.18), radius * 0.45, color)
	draw_circle(center + Vector2(radius * 0.5, radius * 0.20), radius * 0.5, color)
	draw_circle(center + Vector2(0, radius * 0.25), radius * 0.55, color)


func _draw_platform(center: Vector2, width: float, fill: Color, outline: Color) -> void:
	var rect := Rect2(center.x - width * 0.5, center.y, width, 20)
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.corner_radius_top_left = 9
	box.corner_radius_top_right = 9
	box.corner_radius_bottom_left = 9
	box.corner_radius_bottom_right = 9
	box.border_width_left = 2
	box.border_width_right = 2
	box.border_width_top = 2
	box.border_width_bottom = 2
	box.border_color = outline
	draw_style_box(box, rect)
	draw_rect(Rect2(rect.position + Vector2(4, 4), Vector2(width - 8, 5)), fill.lightened(0.32))
	draw_rect(Rect2(rect.position, Vector2(width, 3)), Color(0, 0, 0, 0.08))


func _draw_star(center: Vector2, radius: float, fill: Color, outline: Color) -> void:
	var points := PackedVector2Array()
	for index in 10:
		var angle := -PI * 0.5 + PI * float(index) / 5.0
		var current := radius if index % 2 == 0 else radius * 0.46
		points.append(center + Vector2(cos(angle), sin(angle)) * current)
	draw_colored_polygon(points, fill)
	points.append(points[0])
	draw_polyline(points, outline, 2.0, true)
