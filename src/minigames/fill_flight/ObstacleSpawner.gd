class_name FlightObstacleSpawner
extends Node2D

signal scored(score: int)
signal bonus_collected(at_position: Vector2)

const LEMON_TEXTURE := preload("res://assets/ui/minigames/sprites/pickup_lemon.png")
const LEMON_SCALE := 0.28
const LEMON_HITBOX := Vector2(38.0, 56.0)
const PIPE_WIDTH := 88.0
const MOVING_PIPE_INTERVAL := 5
const BEE_SPAWN_X_OFFSET := 90.0
const BEE_FIRST_DELAY := 6.0
const BEE_DELAY_MIN := 6.5
const BEE_DELAY_MAX := 9.5

var _screen_size := Vector2(1280, 720)

var _ground_top := 646.0
## Zusätzliche Höhe über 720 (z. B. auf 4:3-Tablets): Röhrenlücken und Bienen
## rücken um diesen Betrag nach unten, damit sie zum Boden gleich stehen.
var _offset_y := 0.0
var _speed := 160.0
var _pipes: Array[Pipe] = []
var _bees: Array[Bee] = []
var _active := false
var _time := 0.0
var _spawn_timer := 0.0
var _spawn_count := 0
var _bee_timer := BEE_FIRST_DELAY
var _score := 0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()


func setup(screen_size: Vector2, ground_top: float) -> void:
	_screen_size = screen_size
	_ground_top = ground_top
	_offset_y = maxf(0.0, screen_size.y - 720.0)


func reset() -> void:
	for pipe in _pipes:
		if is_instance_valid(pipe):
			pipe.queue_free()
	_pipes.clear()
	for bee in _bees:
		if is_instance_valid(bee):
			bee.queue_free()
	_bees.clear()
	_time = 0.0
	_spawn_timer = 0.6
	_spawn_count = 0
	_bee_timer = BEE_FIRST_DELAY
	_score = 0
	_speed = 160.0
	_active = true


func stop() -> void:
	_active = false


func get_score() -> int:
	return _score


## Aktuelle Fluggeschwindigkeit (für Boden und Papier), 0 wenn gestoppt.
func current_speed() -> float:
	return _speed if _active else 0.0


func update_game(delta: float, player_rect: Rect2) -> bool:
	if not _active:
		return false
	_time += delta
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_pipe()
		_spawn_timer = maxf(1.9, 2.55 - float(_score) * 0.028)
	var speed := minf(260.0, 160.0 + float(_score) * 3.0)
	_speed = speed
	_bee_timer -= delta
	if _bee_timer <= 0.0:
		# Bienen zwischen zwei Röhren starten, damit nie Röhre + Biene
		# gleichzeitig denselben engen Durchgang blockieren.
		if _spawn_x_clear(_screen_size.x + BEE_SPAWN_X_OFFSET, 170.0):
			_spawn_bee()
			_bee_timer = _rng.randf_range(BEE_DELAY_MIN, BEE_DELAY_MAX)
		else:
			_bee_timer = 0.25
	for index in range(_bees.size() - 1, -1, -1):
		var bee := _bees[index]
		if not is_instance_valid(bee):
			_bees.remove_at(index)
			continue
		bee.fly_time += delta
		bee.position.x -= speed * delta
		bee.position.y = bee.base_y + sin(bee.fly_time * bee.bob_speed + bee.phase) * bee.bob_amplitude
		bee.rotation = sin(bee.fly_time * bee.bob_speed + bee.phase) * 0.07
		if player_rect.intersects(bee.get_collision_rect()):
			return true
		if bee.position.x < -120.0:
			bee.queue_free()
			_bees.remove_at(index)
	for index in range(_pipes.size() - 1, -1, -1):
		var pipe := _pipes[index]
		if not is_instance_valid(pipe):
			_pipes.remove_at(index)
			continue
		pipe.position.x -= speed * delta
		if pipe.moving:
			# Jede bewegte Röhre schwingt mit eigener Phase und fester
			# Frequenz weiter. Frühere Score-abhängige Frequenz-/Amplituden-
			# wechsel ließen die Röhre beim Passieren springen.
			pipe.move_time += delta
			pipe.position.y = sin(pipe.move_time * pipe.move_speed + pipe.phase) * pipe.move_amplitude
		else:
			pipe.position.y = 0.0
		for collision_rect in pipe.get_collision_rects():
			if player_rect.intersects(collision_rect):
				return true
		if pipe.lemon != null and is_instance_valid(pipe.lemon):
			pipe.lemon.rotation += delta * float(pipe.lemon.get_meta("spin", 2.0))
			var base_y := float(pipe.lemon.get_meta("base_y", 0.0))
			pipe.lemon.position.y = base_y + sin(_time * 4.0 + pipe.phase) * 6.0
			var bonus_center := pipe.global_position + pipe.lemon.position
			if player_rect.intersects(Rect2(bonus_center - LEMON_HITBOX * 0.5, LEMON_HITBOX)):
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


func _spawn_x_clear(x: float, clearance: float) -> bool:
	for pipe in _pipes:
		if is_instance_valid(pipe) and absf(pipe.position.x - x) < clearance:
			return false
	return true


func _spawn_bee() -> void:
	var bee := Bee.new()
	bee.base_y = _offset_y + _rng.randf_range(150.0, 500.0)
	bee.fly_time = 0.0
	bee.bob_amplitude = _rng.randf_range(18.0, 30.0)
	bee.bob_speed = _rng.randf_range(1.4, 2.0)
	bee.phase = _rng.randf_range(0.0, TAU)
	bee.position = Vector2(_screen_size.x + BEE_SPAWN_X_OFFSET, bee.base_y)
	add_child(bee)
	_bees.append(bee)


func _spawn_pipe() -> void:
	_spawn_count += 1
	var pipe := Pipe.new()
	var gap_height := maxf(178.0, 245.0 - float(_score) * 4.5)
	var gap_center := _offset_y + _rng.randf_range(270.0, 410.0)
	pipe.gap_height = gap_height
	pipe.gap_center = gap_center
	pipe.phase = _rng.randf_range(0.0, TAU)
	pipe.moving = _spawn_count % MOVING_PIPE_INTERVAL == 0
	pipe.move_amplitude = _rng.randf_range(38.0, 52.0) if pipe.moving else 0.0
	pipe.move_speed = _rng.randf_range(1.1, 1.45) if pipe.moving else 1.0
	pipe.ground_top = _ground_top
	pipe.screen_height = _screen_size.y
	pipe.position = Vector2(_screen_size.x + 60.0, 0.0)
	add_child(pipe)
	if _rng.randf() < 0.55:
		var lemon := Sprite2D.new()
		lemon.texture = LEMON_TEXTURE
		lemon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		lemon.scale = Vector2(LEMON_SCALE, LEMON_SCALE)
		lemon.position = Vector2(PIPE_WIDTH * 0.5, gap_center + _rng.randf_range(-gap_height * 0.22, gap_height * 0.22))
		lemon.set_meta("base_y", lemon.position.y)
		lemon.set_meta("spin", _rng.randf_range(1.2, 2.4))
		pipe.add_child(lemon)
		pipe.lemon = lemon
	_pipes.append(pipe)


class Pipe:
	extends Node2D

	const BODY_TEXTURE := preload("res://assets/ui/minigames/sprites/pipe_body.png")
	const CAP_TEXTURE := preload("res://assets/ui/minigames/sprites/pipe_cap.png")
	const BODY_WIDTH := 88.0
	const CAP_W := 104.0
	const CAP_H := 56.0
	# Die Laufzeit-Texturen haben einen transparenten Rand; der Schaft muss
	# deutlich hinter der Kappe liegen, damit oben kein Spalt sichtbar bleibt.
	const CAP_OVERLAP := 20.0

	var gap_center := 340.0
	var gap_height := 220.0
	var phase := 0.0
	var scored := false
	var moving := false
	var move_time := 0.0
	var move_amplitude := 0.0
	var move_speed := 1.0
	var lemon: Sprite2D = null
	var screen_height := 720.0
	var ground_top := 646.0


	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


	func _draw() -> void:
		var top_bottom := gap_center - gap_height * 0.5
		var bottom_top := gap_center + gap_height * 0.5
		var cap_x := -(CAP_W - BODY_WIDTH) * 0.5
		var top_start := -screen_height - 200.0
		var bottom_end := screen_height + 200.0
		# Handgezeichnete Röhren-Assets: der Schaft wird hinter der Kappe
		# versteckt und reicht unten bewusst bis unter den Bildschirmrand,
		# damit die Röhre beim Schwingen nie über dem Boden schwebt.
		# Obere Röhre: Schaft um 180° gedreht, Kappe passend gedreht am
		# unteren Ende des Schafts (öffnet zum Durchgang hin).
		var top_body_end := top_bottom - CAP_H + CAP_OVERLAP
		_draw_texture_rect_rotated(
			BODY_TEXTURE,
			Rect2(0.0, top_start, BODY_WIDTH, top_body_end - top_start)
		)
		_draw_texture_rect_rotated(CAP_TEXTURE, Rect2(cap_x, top_bottom - CAP_H, CAP_W, CAP_H))
		# Untere Röhre: aufrecht, Kappe am oberen Ende des Schafts.
		var bottom_body_start := bottom_top + CAP_H - CAP_OVERLAP
		draw_texture_rect(
			BODY_TEXTURE,
			Rect2(0.0, bottom_body_start, BODY_WIDTH, bottom_end - bottom_body_start),
			false
		)
		draw_texture_rect(CAP_TEXTURE, Rect2(cap_x, bottom_top, CAP_W, CAP_H), false)


	func _draw_texture_rect_rotated(texture: Texture2D, rect: Rect2) -> void:
		draw_set_transform(rect.position + rect.size * 0.5, PI, Vector2.ONE)
		draw_texture_rect(texture, Rect2(-rect.size * 0.5, rect.size), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


	func get_collision_rects() -> Array[Rect2]:
		var rects: Array[Rect2] = []
		var top_bottom := global_position.y + gap_center - gap_height * 0.5
		var bottom_top := global_position.y + gap_center + gap_height * 0.5
		var top_start := -screen_height - 200.0
		var bottom_end := screen_height + 200.0
		rects.append(Rect2(global_position.x, top_start, BODY_WIDTH, top_bottom - top_start))
		rects.append(Rect2(global_position.x, bottom_top, BODY_WIDTH, bottom_end - bottom_top))
		return rects


class Bee:
	extends Node2D

	const TEXTURE := preload("res://assets/ui/minigames/sprites/bee.png")
	const SIZE := Vector2(60.0, 44.0)
	const HITBOX := Vector2(40.0, 28.0)

	var base_y := 260.0
	var fly_time := 0.0
	var bob_amplitude := 24.0
	var bob_speed := 1.7
	var phase := 0.0


	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


	func _draw() -> void:
		draw_texture_rect(
			TEXTURE,
			Rect2(-SIZE * 0.5, SIZE),
			false
		)


	func get_collision_rect() -> Rect2:
		# Etwas schmalere Trefferfläche als die Zeichnung, damit die Begegnung
		# fair wirkt; die Biene fliegt nach links (Gesicht zeigt nach links).
		return Rect2(global_position - HITBOX * 0.5, HITBOX)
