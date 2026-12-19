class_name PlayerFill
extends Sprite2D

const GRAVITY := 1500.0
const FLAP_VELOCITY := -520.0
const MAX_FALL_SPEED := 900.0
const CEILING := 32.0
const BASE_SCALE := Vector2(0.32, 0.32)

var velocity_y := 0.0
var alive := true
var floor_y := 610.0

var _fx_root: Node2D
var _flame: Polygon2D
var _flame_inner: Polygon2D
var _smoke: CPUParticles2D
var _burst: CPUParticles2D
var _fx_time := 0.0
var _flame_boost := 0.0
var _squash_tween: Tween


func _ready() -> void:
	_build_jetpack_fx()


func _process(delta: float) -> void:
	_fx_time += delta
	_flame_boost = move_toward(_flame_boost, 0.0, delta * 5.0)
	if _flame == null:
		return
	var flicker := 0.92 + sin(_fx_time * 34.0) * 0.07 + sin(_fx_time * 19.0) * 0.04
	var strength := (1.0 + _flame_boost) * flicker
	_flame.scale = Vector2(strength * 0.72, strength * 0.88)
	_flame.modulate.a = clampf(0.72 + _flame_boost * 0.25, 0.0, 1.0)
	if _flame_inner != null:
		_flame_inner.scale = Vector2(strength * 0.62, strength * 0.76)
		_flame_inner.modulate.a = clampf(0.75 + _flame_boost * 0.25, 0.0, 1.0)


func reset(start_position: Vector2, floor_position: float) -> void:
	position = start_position
	floor_y = floor_position
	velocity_y = 0.0
	alive = true
	rotation = 0.0
	scale = BASE_SCALE
	visible = true
	modulate = Color.WHITE
	_set_fx_alive(true)
	_flame_boost = 0.0
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()


func flap() -> void:
	if not alive:
		return
	velocity_y = FLAP_VELOCITY
	SFXManager.play("mg_flap")
	_flame_boost = 1.0
	if _burst != null:
		_burst.restart()
		_burst.emitting = true
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()
	scale = BASE_SCALE * Vector2(1.10, 0.90)
	_squash_tween = create_tween()
	_squash_tween.tween_property(self, "scale", BASE_SCALE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func update_player(delta: float) -> bool:
	if not alive:
		return true
	velocity_y = minf(velocity_y + GRAVITY * delta, MAX_FALL_SPEED)
	position.y += velocity_y * delta
	rotation = clampf(velocity_y / 700.0, -0.5, 0.7)
	if position.y < CEILING:
		position.y = CEILING
		velocity_y = 0.0
	if position.y >= floor_y:
		position.y = floor_y
		alive = false
		_set_fx_alive(false)
		return true
	return false


func stop_fx() -> void:
	alive = false
	_set_fx_alive(false)


func get_collision_rect() -> Rect2:
	return Rect2(position - Vector2(26, 26), Vector2(52, 52))


func _build_jetpack_fx() -> void:
	var shadow := Sprite2D.new()
	shadow.name = "DropShadow"
	shadow.texture = texture
	shadow.centered = true
	shadow.offset = Vector2(4, 7)
	shadow.modulate = Color(0.10, 0.05, 0.02, 0.18)
	shadow.z_index = -4
	shadow.show_behind_parent = true
	add_child(shadow)

	_fx_root = Node2D.new()
	_fx_root.name = "JetpackFx"
	_fx_root.position = Vector2(-54, 110)
	_fx_root.z_index = 2
	add_child(_fx_root)

	_flame = Polygon2D.new()
	_flame.name = "Flame"
	_flame.polygon = PackedVector2Array([
		Vector2(-12, -34), Vector2(12, -34), Vector2(16, -8),
		Vector2(10, 14), Vector2(0, 34), Vector2(-10, 14), Vector2(-16, -8),
	])
	_flame.color = Color("#FF9F2E")
	_flame.z_index = 2
	_fx_root.add_child(_flame)

	_flame_inner = Polygon2D.new()
	_flame_inner.name = "FlameInner"
	_flame_inner.polygon = PackedVector2Array([
		Vector2(-6, -28), Vector2(6, -28), Vector2(8, -6),
		Vector2(5, 8), Vector2(0, 22), Vector2(-5, 8), Vector2(-8, -6),
	])
	_flame_inner.color = Color("#FFE36E")
	_flame_inner.z_index = 3
	_fx_root.add_child(_flame_inner)

	_smoke = CPUParticles2D.new()
	_smoke.name = "Smoke"
	_smoke.texture = GameFx.dot_texture()
	_smoke.amount = 10
	_smoke.lifetime = 0.45
	_smoke.local_coords = false
	_smoke.emitting = true
	_smoke.direction = Vector2(-1.0, 0.35)
	_smoke.spread = 28.0
	_smoke.gravity = Vector2(0.0, -20.0)
	_smoke.initial_velocity_min = 35.0
	_smoke.initial_velocity_max = 70.0
	_smoke.scale_amount_min = 2.5
	_smoke.scale_amount_max = 5.0
	_smoke.color = Color(0.9, 0.87, 0.82, 0.30)
	_smoke.z_index = 0
	_fx_root.add_child(_smoke)

	_burst = CPUParticles2D.new()
	_burst.name = "SmokeBurst"
	_burst.texture = GameFx.dot_texture()
	_burst.amount = 8
	_burst.lifetime = 0.45
	_burst.one_shot = true
	_burst.explosiveness = 1.0
	_burst.emitting = false
	_burst.local_coords = false
	_burst.direction = Vector2(-1.0, 0.2)
	_burst.spread = 35.0
	_burst.gravity = Vector2(0.0, -12.0)
	_burst.initial_velocity_min = 35.0
	_burst.initial_velocity_max = 90.0
	_burst.scale_amount_min = 3.0
	_burst.scale_amount_max = 7.0
	_burst.color = Color(0.95, 0.92, 0.86, 0.34)
	_burst.z_index = 1
	_fx_root.add_child(_burst)


func _set_fx_alive(value: bool) -> void:
	if _fx_root == null:
		return
	_fx_root.visible = value
	if _smoke != null:
		_smoke.emitting = value
	if _burst != null and not value:
		_burst.emitting = false
