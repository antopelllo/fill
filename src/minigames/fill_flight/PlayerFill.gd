class_name PlayerFill
extends Sprite2D

const GRAVITY := 1500.0
const FLAP_VELOCITY := -520.0
const MAX_FALL_SPEED := 900.0
const CEILING := 32.0

var velocity_y := 0.0
var alive := true
var floor_y := 610.0


func reset(start_position: Vector2, floor_position: float) -> void:
	position = start_position
	floor_y = floor_position
	velocity_y = 0.0
	alive = true
	rotation = 0.0
	visible = true
	modulate = Color.WHITE


func flap() -> void:
	if not alive:
		return
	velocity_y = FLAP_VELOCITY
	SFXManager.play("jump")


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
		return true
	return false


func get_collision_rect() -> Rect2:
	return Rect2(position - Vector2(26, 26), Vector2(52, 52))
