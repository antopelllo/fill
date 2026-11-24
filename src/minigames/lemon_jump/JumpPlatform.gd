class_name JumpPlatform
extends AnimatableBody2D

const STATIC_COLOR := Color("#7BD389")
const STATIC_OUTLINE := Color("#2E7D32")
const MOVING_COLOR := Color("#63C7FF")
const MOVING_OUTLINE := Color("#1769E0")
const BREAKABLE_COLOR := Color("#F0B45A")
const BREAKABLE_OUTLINE := Color("#8A5A00")
const SPRING_COLOR := Color("#FF8A65")
const SPRING_OUTLINE := Color("#8D3B00")

var platform_type := "static"
var platform_width := 168.0
var platform_height := 24.0

var _origin_x := 0.0
var _time := 0.0
var _phase := 0.0
var _move_range := 80.0
var _move_speed := 1.2
var _broken := false
var _shape: CollisionShape2D


func setup(type_name: String, width_value: float, height_value: float, rng: RandomNumberGenerator) -> void:
	platform_type = type_name
	platform_width = width_value
	platform_height = height_value
	_phase = rng.randf_range(0.0, TAU)
	_move_range = rng.randf_range(60.0, 110.0)
	_move_speed = rng.randf_range(1.0, 1.8)
	sync_to_physics = true
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(platform_width, platform_height)
	var collision := CollisionShape2D.new()
	collision.shape = rectangle
	collision.one_way_collision = true
	collision.one_way_collision_margin = 14.0
	add_child(collision)
	_shape = collision
	set_physics_process(platform_type == "moving")
	queue_redraw()


func _ready() -> void:
	_origin_x = position.x
	queue_redraw()


func _physics_process(delta: float) -> void:
	if platform_type != "moving" or _broken:
		return
	_time += delta * _move_speed
	position.x = _origin_x + sin(_time + _phase) * _move_range


func on_player_landed() -> void:
	if platform_type != "breakable" or _broken:
		return
	_broken = true
	SFXManager.play("break")
	if _shape != null:
		_shape.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(self, "rotation", 0.45, 0.28)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.32)
	tween.tween_callback(queue_free)


func _draw() -> void:
	var rect := Rect2(-platform_width * 0.5, -platform_height * 0.5, platform_width, platform_height)
	var base := _base_color()
	var outline := _outline_color()
	draw_rect(Rect2(rect.position + Vector2(0.0, 7.0), rect.size), Color(0.0, 0.0, 0.0, 0.12))
	var box := StyleBoxFlat.new()
	box.bg_color = base
	box.corner_radius_top_left = 12
	box.corner_radius_top_right = 12
	box.corner_radius_bottom_left = 12
	box.corner_radius_bottom_right = 12
	box.border_width_left = 2
	box.border_width_right = 2
	box.border_width_top = 2
	box.border_width_bottom = 2
	box.border_color = outline
	draw_style_box(box, rect)
	draw_rect(Rect2(rect.position + Vector2(4.0, 4.0), Vector2(platform_width - 8.0, 6.0)), base.lightened(0.32))
	draw_rect(Rect2(Vector2(rect.position.x + 4.0, rect.end.y - 8.0), Vector2(platform_width - 8.0, 4.0)), base.darkened(0.2))
	if platform_type == "static":
		for blade in 4:
			var blade_x := -platform_width * 0.32 + float(blade) * platform_width * 0.18
			draw_line(Vector2(blade_x, rect.position.y + 2.0), Vector2(blade_x + 3.0, rect.position.y - 7.0), Color("#2E7D32"), 2.0)
	elif platform_type == "moving":
		draw_line(Vector2(-22.0, 0.0), Vector2(-10.0, 0.0), outline, 2.0)
		draw_line(Vector2(-22.0, 0.0), Vector2(-16.0, -6.0), outline, 2.0)
		draw_line(Vector2(-22.0, 0.0), Vector2(-16.0, 6.0), outline, 2.0)
		draw_line(Vector2(10.0, 0.0), Vector2(22.0, 0.0), outline, 2.0)
		draw_line(Vector2(22.0, 0.0), Vector2(16.0, -6.0), outline, 2.0)
		draw_line(Vector2(22.0, 0.0), Vector2(16.0, 6.0), outline, 2.0)
	elif platform_type == "breakable":
		draw_line(Vector2(0.0, -platform_height * 0.4), Vector2(-7.0, 0.0), outline, 2.0)
		draw_line(Vector2(-7.0, 0.0), Vector2(3.0, 4.0), outline, 2.0)
		draw_line(Vector2(3.0, 4.0), Vector2(-2.0, platform_height * 0.4), outline, 2.0)
	elif platform_type == "spring":
		for coil in 3:
			var coil_x := -platform_width * 0.22 + float(coil) * platform_width * 0.22
			draw_polyline(PackedVector2Array([
				Vector2(coil_x - 9.0, 2.0), Vector2(coil_x - 3.0, -6.0),
				Vector2(coil_x + 3.0, 2.0), Vector2(coil_x + 9.0, -6.0)
			]), outline, 2.0)


func _base_color() -> Color:
	match platform_type:
		"moving":
			return MOVING_COLOR
		"breakable":
			return BREAKABLE_COLOR
		"spring":
			return SPRING_COLOR
		_:
			return STATIC_COLOR


func _outline_color() -> Color:
	match platform_type:
		"moving":
			return MOVING_OUTLINE
		"breakable":
			return BREAKABLE_OUTLINE
		"spring":
			return SPRING_OUTLINE
		_:
			return STATIC_OUTLINE
