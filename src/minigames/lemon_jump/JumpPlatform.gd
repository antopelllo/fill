class_name JumpPlatform
extends AnimatableBody2D

const STATIC_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_static.png")
const MOVING_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_moving.png")
const BREAKABLE_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_breakable.png")
const BREAKABLE_BROKEN_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_breakable_broken.png")
const BREAK_SHADER := preload("res://assets/shaders/break_dissolve.gdshader")
const SPRING_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_spring.png")
const EXTRA_PINK_TEXTURE := preload("res://assets/ui/minigames/sprites/platform_extra_pink.png")
const BREAK_HOLD_TIME := 0.24
const BREAK_DISSOLVE_TIME := 0.42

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
var _spring_pose := 0
var _spring_tween: Tween
var _break_material: ShaderMaterial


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


func get_move_range() -> float:
	return _move_range if platform_type == "moving" else 0.0


func on_player_landed() -> void:
	if platform_type == "spring":
		_play_spring_bounce()
		return
	if platform_type != "breakable" or _broken:
		return
	_broken = true
	SFXManager.play("mg_break")
	if _shape != null:
		_shape.set_deferred("disabled", true)
	# Auf das gezeichnete Bruch-Asset wechseln und die Plattform sichtbar
	# auseinanderfallen lassen, statt sie nur auszublenden.
	queue_redraw()
	_play_break_apart()


func _play_break_apart() -> void:
	_break_material = ShaderMaterial.new()
	_break_material.shader = BREAK_SHADER
	_break_material.set_shader_parameter("progress", 0.0)
	_break_material.set_shader_parameter("flash", 1.0)
	material = _break_material
	var direction := 1.0 if randf() < 0.5 else -1.0
	var hold_tilt := direction * 0.05
	var final_tilt := direction * randf_range(0.24, 0.38)
	var target_position := position + Vector2(direction * randf_range(12.0, 24.0), randf_range(95.0, 125.0))
	var tween := create_tween()
	# Bruchfassung kurz zeigen (mit kurzem Aufblitzen), dann per Shader
	# zerbröseln lassen und dabei leicht kippen und absinken.
	tween.tween_property(self, "rotation", hold_tilt, BREAK_HOLD_TIME).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_method(_set_break_flash, 1.0, 0.0, BREAK_HOLD_TIME)
	tween.tween_method(_set_break_progress, 0.0, 1.0, BREAK_DISSOLVE_TIME)
	tween.parallel().tween_property(self, "rotation", final_tilt, BREAK_DISSOLVE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "position", target_position, BREAK_DISSOLVE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)


func _set_break_progress(value: float) -> void:
	if _break_material != null:
		_break_material.set_shader_parameter("progress", value)


func _set_break_flash(value: float) -> void:
	if _break_material != null:
		_break_material.set_shader_parameter("flash", value)


func _play_spring_bounce() -> void:
	if _spring_tween != null and _spring_tween.is_valid():
		_spring_tween.kill()
	# Aufprall: Trampolin wölbt sich nach unten (platform_spring), federt in
	# die Ausgangsform (platform_extra_pink) zurück, schwingt nach oben
	# (platform_spring um 180° gedreht) und kommt wieder flach zur Ruhe.
	_set_spring_pose(1)
	_spring_tween = create_tween()
	_spring_tween.tween_interval(0.08)
	_spring_tween.tween_callback(_set_spring_pose.bind(0))
	_spring_tween.tween_interval(0.08)
	_spring_tween.tween_callback(_set_spring_pose.bind(2))
	_spring_tween.tween_interval(0.10)
	_spring_tween.tween_callback(_set_spring_pose.bind(0))


func _set_spring_pose(pose: int) -> void:
	_spring_pose = pose
	queue_redraw()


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
			# Angerissene Grasplattform; nach dem Landen die komplette
			# Bruchzeichnung (beide Hälften) in gleicher Breite, auf derselben
			# Mittelhöhe wie die ganze Plattform.
			var draw_width := platform_width + 14.0
			var intact_height := draw_width * float(BREAKABLE_TEXTURE.get_height()) / float(BREAKABLE_TEXTURE.get_width())
			var center_y := -platform_height * 0.5 - intact_height * 0.40 + intact_height * 0.5
			var texture := BREAKABLE_BROKEN_TEXTURE if _broken else BREAKABLE_TEXTURE
			var draw_height := draw_width * float(texture.get_height()) / float(texture.get_width())
			draw_texture_rect(
				texture,
				Rect2(-draw_width * 0.5, center_y - draw_height * 0.5, draw_width, draw_height),
				false
			)
		"spring":
			if _spring_pose == 1:
				_draw_spring_texture(false)
			elif _spring_pose == 2:
				_draw_spring_texture(true)
			else:
				_draw_extra_pink_texture()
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


func _draw_extra_pink_texture() -> void:
	# Gerade rosa Trampolinplattform im Ruhezustand
	var draw_width := platform_width + 14.0
	var draw_height := draw_width * (62.0 / 512.0)
	var content_top := draw_height * (4.0 / 62.0)
	var top := -platform_height * 0.5 - content_top
	draw_texture_rect(
		EXTRA_PINK_TEXTURE,
		Rect2(-draw_width * 0.5, top, draw_width, draw_height),
		false
	)


func _draw_spring_texture(rotated: bool) -> void:
	# Gebogene rosa Trampolinplattform (Aufprall) bzw. um 180° gedreht
	# (Rückschwung nach oben)
	var draw_width := platform_width + 10.0
	var draw_height := (draw_width / 512.0) * 149.0 * 0.68
	var top := -platform_height * 0.5 - draw_height * 0.63
	if rotated:
		draw_set_transform(Vector2.ZERO, PI, Vector2.ONE)
		draw_texture_rect(
			SPRING_TEXTURE,
			Rect2(-draw_width * 0.5, -(top + draw_height), draw_width, draw_height),
			false
		)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	else:
		draw_texture_rect(
			SPRING_TEXTURE,
			Rect2(-draw_width * 0.5, top, draw_width, draw_height),
			false
		)
