class_name FlightObstacleSpawner
extends Node2D

signal scored(score: int)
signal bonus_collected(at_position: Vector2)

const LEMON_TEXTURE := preload("res://assets/ui/icon_lemon.png")
const PIPE_WIDTH := 88.0
const CAP_WIDTH := 104.0
const CAP_HEIGHT := 16.0

var _screen_size := Vector2(1280, 720)
var _ground_top := 646.0
var _pipes: Array[Pipe] = []
var _active := false
var _time := 0.0
var _spawn_timer := 0.0
var _score := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func setup(screen_size: Vector2, ground_top: float) -> void:
	_screen_size = screen_size
	_ground_top = ground_top


func reset() -> void:
	for pipe in _pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()
	_pipes.clear()
	_time = 0.0
	_spawn_timer = 0.6
	_score = 0
	_active = true


func stop() -> void:
	_active = false


func get_score() -> int:
	return _score


func update_game(delta: float, player_rect: Rect2) -> bool:
	if not _active:
		return false
	_time += delta
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_pipe()
		_spawn_timer = maxf(1.35, 2.0 - float(_score) * 0.045)
	var speed := minf(410.0, 235.0 + float(_score) * 8.0)
	var amplitude := 0.0 if _score < 5 else minf(80.0, 10.0 + float(_score) * 4.0)
	var frequency := 1.2 + float(_score) * 0.03
	for index in range(_pipes.size() - 1, -1, -1):
		var pipe := _pipes[index]
		if not is_instance_valid(pipe):
			_pipes.remove_at(index)
			continue
		pipe.position.x -= speed * delta
		pipe.position.y = sin(_time * frequency + pipe.phase) * amplitude
		for collision_rect in pipe.get_collision_rects():
			if player_rect.intersects(collision_rect):
				return true
		if pipe.lemon != null and is_instance_valid(pipe.lemon):
			pipe.lemon.rotation += delta * float(pipe.lemon.get_meta("spin", 2.0))
			var base_y := float(pipe.lemon.get_meta("base_y", 0.0))
			pipe.lemon.position.y = base_y + sin(_time * 4.0 + pipe.phase) * 6.0
			var bonus_center := pipe.global_position + pipe.lemon.position
			if player_rect.intersects(Rect2(bonus_center - Vector2(22, 22), Vector2(44, 44))):
				pipe.lemon.queue_free()
				pipe.lemon = null
				_score += 1
				bonus_collected.emit(bonus_center)
				scored.emit(_score)
		if not pipe.scored and pipe.position.x + PIPE_WIDTH < player_rect.position.x:
			pipe.scored = true
			_score += 1
			scored.emit(_score)
		if pipe.position.x < -180.0:
			pipe.queue_free()
			_pipes.remove_at(index)
	return false


func _spawn_pipe() -> void:
	var pipe := Pipe.new()
	var gap_height := maxf(165.0, 235.0 - float(_score) * 6.0)
	var gap_center := _rng.randf_range(260.0, 420.0)
	pipe.gap_height = gap_height
	pipe.gap_center = gap_center
	pipe.phase = _rng.randf_range(0.0, TAU)
	pipe.ground_top = _ground_top
	pipe.screen_height = _screen_size.y
	pipe.position = Vector2(_screen_size.x + 60.0, 0.0)
	add_child(pipe)
	if _rng.randf() < 0.55:
		var lemon := Sprite2D.new()
		lemon.texture = LEMON_TEXTURE
		lemon.scale = Vector2(0.4, 0.4)
		lemon.position = Vector2(PIPE_WIDTH * 0.5, gap_center + _rng.randf_range(-gap_height * 0.22, gap_height * 0.22))
		lemon.set_meta("base_y", lemon.position.y)
		lemon.set_meta("spin", _rng.randf_range(1.2, 2.4))
		pipe.add_child(lemon)
		pipe.lemon = lemon
	_pipes.append(pipe)


class Pipe:
	extends Node2D

	var gap_center := 340.0
	var gap_height := 220.0
	var phase := 0.0
	var scored := false
	var lemon: Sprite2D = null
	var screen_height := 720.0
	var ground_top := 646.0

	const BODY_WIDTH := 88.0
	const CAP_W := 104.0
	const CAP_H := 16.0

	const BODY_COLOR := Color("#4CB85C")
	const LIGHT_COLOR := Color("#7BE08A")
	const DARK_COLOR := Color("#2E7D3A")
	const OUTLINE_COLOR := Color("#1E5A2A")


	func _draw() -> void:
		var top_bottom := gap_center - gap_height * 0.5
		var bottom_top := gap_center + gap_height * 0.5
		_draw_segment(-200.0, top_bottom, top_bottom, true)
		_draw_segment(bottom_top, ground_top + 20.0, bottom_top, false)
		var cap_top := Rect2(-8.0, top_bottom - CAP_H, CAP_W, CAP_H)
		var cap_bottom := Rect2(-8.0, bottom_top, CAP_W, CAP_H)
		draw_rect(cap_top, BODY_COLOR)
		draw_rect(Rect2(cap_top.position, Vector2(9.0, cap_top.size.y)), LIGHT_COLOR)
		draw_rect(Rect2(Vector2(cap_top.end.x - 9.0, cap_top.position.y), Vector2(9.0, cap_top.size.y)), DARK_COLOR)
		draw_rect(cap_top, OUTLINE_COLOR, false, 2.0)
		draw_rect(cap_bottom, BODY_COLOR)
		draw_rect(Rect2(cap_bottom.position, Vector2(9.0, cap_bottom.size.y)), LIGHT_COLOR)
		draw_rect(Rect2(Vector2(cap_bottom.end.x - 9.0, cap_bottom.position.y), Vector2(9.0, cap_bottom.size.y)), DARK_COLOR)
		draw_rect(cap_bottom, OUTLINE_COLOR, false, 2.0)


	func _draw_segment(top: float, bottom: float, _cap_edge: float, _is_top: bool) -> void:
		if bottom <= top:
			return
		var body := Rect2(0.0, top, BODY_WIDTH, bottom - top)
		draw_rect(body, BODY_COLOR)
		draw_rect(Rect2(0.0, top, 8.0, bottom - top), LIGHT_COLOR)
		draw_rect(Rect2(BODY_WIDTH - 8.0, top, 8.0, bottom - top), DARK_COLOR)
		draw_rect(body, OUTLINE_COLOR, false, 2.0)


	func get_collision_rects() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		var top_bottom := global_position.y + gap_center - gap_height * 0.5
		var bottom_top := global_position.y + gap_center + gap_height * 0.5
		rects.append(Rect2(global_position.x, -200.0, BODY_WIDTH, top_bottom + 200.0))
		rects.append(Rect2(global_position.x, bottom_top, BODY_WIDTH, ground_top - bottom_top))
		return rects
