class_name GardenGrowth
extends Control

const FLOWERS := [
	{"pos": Vector2(118, 598), "color": Color("#FF8A65"), "size": 1.0},
	{"pos": Vector2(162, 622), "color": Color("#FFD93D"), "size": 0.9},
	{"pos": Vector2(286, 646), "color": Color("#FFFFFF"), "size": 0.8},
	{"pos": Vector2(1006, 606), "color": Color("#C94F6D"), "size": 0.9},
	{"pos": Vector2(1052, 632), "color": Color("#FFD93D"), "size": 1.0},
	{"pos": Vector2(936, 660), "color": Color("#FF8A65"), "size": 0.8},
	{"pos": Vector2(356, 690), "color": Color("#FFD93D"), "size": 0.8},
	{"pos": Vector2(902, 694), "color": Color("#FFFFFF"), "size": 0.8},
	{"pos": Vector2(232, 680), "color": Color("#C94F6D"), "size": 0.7},
	{"pos": Vector2(1118, 684), "color": Color("#FFD93D"), "size": 0.8}
]

var growth := 0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_growth(value: int) -> void:
	growth = maxi(0, value)
	queue_redraw()


func _draw() -> void:
	var visible_count := 2
	if growth >= 1:
		visible_count = 4
	if growth >= 5:
		visible_count = 6
	if growth >= 15:
		visible_count = 8
	if growth >= 30:
		visible_count = FLOWERS.size()
	for index in mini(visible_count, FLOWERS.size()):
		_draw_flower(FLOWERS[index]["pos"] as Vector2, FLOWERS[index]["color"] as Color, float(FLOWERS[index]["size"]))
	if growth >= 5:
		_draw_sprout(Vector2(392, 614), 1.0)
		_draw_sprout(Vector2(884, 620), 1.0)
	if growth >= 15:
		_draw_sprout(Vector2(428, 644), 1.2)
		_draw_sprout(Vector2(850, 650), 1.2)
	if growth >= 30:
		_draw_butterfly(Vector2(320, 470), Color("#FF8A65"))
		_draw_butterfly(Vector2(958, 448), Color("#FFD93D"))


func _draw_flower(position: Vector2, color: Color, scale_factor: float) -> void:
	var stem_height := 18.0 * scale_factor
	draw_line(position, position + Vector2(0, -stem_height), Color("#26703F"), 3.0)
	draw_circle(position + Vector2(-7, -stem_height + 3), 5.0 * scale_factor, Color("#3E8E5A"))
	draw_circle(position + Vector2(7, -stem_height + 6), 5.0 * scale_factor, Color("#3E8E5A"))
	var center := position + Vector2(0, -stem_height - 2)
	draw_circle(center, 7.0 * scale_factor, color)
	draw_circle(center + Vector2(-5, -3) * scale_factor, 4.0 * scale_factor, color.lightened(0.12))
	draw_circle(center + Vector2(5, -2) * scale_factor, 4.0 * scale_factor, color.lightened(0.12))
	draw_circle(center, 3.0 * scale_factor, Color("#D99A00"))


func _draw_sprout(position: Vector2, scale_factor: float) -> void:
	draw_line(position, position + Vector2(0, -20 * scale_factor), Color("#26703F"), 3.0)
	draw_circle(position + Vector2(-8, -18) * scale_factor, 7.0 * scale_factor, Color("#3E8E5A"))
	draw_circle(position + Vector2(8, -22) * scale_factor, 7.0 * scale_factor, Color("#7CC47B"))


func _draw_butterfly(position: Vector2, color: Color) -> void:
	draw_circle(position + Vector2(-5, -3), 5.0, color)
	draw_circle(position + Vector2(5, -3), 5.0, color)
	draw_circle(position + Vector2(-4, 4), 4.0, color.lightened(0.15))
	draw_circle(position + Vector2(4, 4), 4.0, color.lightened(0.15))
	draw_line(position + Vector2(0, -6), position + Vector2(0, 7), Color("#0F4A54"), 2.0)
