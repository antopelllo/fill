class_name JumpPlatform
extends AnimatableBody2D

const STATIC_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_static.png")
const MOVING_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_moving.png")
const BREAKABLE_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_breakable.png")
const SPRING_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_spring.png")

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
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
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
	SFXManager.play("mg_break")
	if _shape != null:
		_shape.set_deferred("disabled", true)
	var tween := create_tween()
	tween.tween_property(self, "rotation", 0.45, 0.28)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.32)
	tween.tween_callback(queue_free)


func _draw() -> void:
	# Sanfter Bodenschatten unter der Plattform
	var shadow_points := PackedVector2Array()
	for index in 16:
		var angle := TAU * float(index) / 16.0
		shadow_points.append(Vector2(cos(angle) * platform_width * 0.42, 10.0 + sin(angle) * 4.0))
	draw_colored_polygon(shadow_points, Color(0.0, 0.0, 0.0, 0.10))
	match platform_type:
		"moving":
			# Wolkenplattform (schwingt horizontal, ist begehbar)
			var draw_width := platform_width + 16.0
			var draw_height := draw_width / (512.0 / 92.0)
			draw_texture_rect(
				MOVING_TEXTURE,
				Rect2(-draw_width * 0.5, -draw_height * 0.5, draw_width, draw_height),
				false
			)
		"breakable":
			# Angerissene Grasplattform, bricht nach einem Sprung
			var draw_width := platform_width + 14.0
			var draw_height := draw_width / (512.0 / 100.0)
			var top := -platform_height * 0.5 - draw_height * 0.40
			draw_texture_rect(
				BREAKABLE_TEXTURE,
				Rect2(-draw_width * 0.5, top, draw_width, draw_height),
				false
			)
		"spring":
			# Gebogene rosa Trampolin-/Federplattform
			var draw_width := platform_width + 10.0
			var draw_height := (draw_width / 512.0) * 149.0 * 0.68
			var top := -platform_height * 0.5 - draw_height * 0.63
			draw_texture_rect(
				SPRING_TEXTURE,
				Rect2(-draw_width * 0.5, top, draw_width, draw_height),
				false
			)
		_:
			# Gras-/Wiesenplattform
			var draw_width := platform_width + 14.0
			var draw_height := draw_width / (512.0 / 103.0)
			var top := -platform_height * 0.5 - draw_height * 0.40
			draw_texture_rect(
				STATIC_TEXTURE,
				Rect2(-draw_width * 0.5, top, draw_width, draw_height),
				false
			)
