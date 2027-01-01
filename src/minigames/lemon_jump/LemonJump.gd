class_name LemonJump
extends Node2D

enum State { MENU, COUNTDOWN, PLAYING, GAME_OVER }

const MAIN_SCENE := "res://main.tscn"
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const HIGHSCORE_ID := "lemon_jump"
const VIEW_WIDTH := 1280.0
const START_Y := 600.0
const GRAVITY := 1850.0
const JUMP_VELOCITY := -980.0
const SPRING_VELOCITY := -1420.0
const MAX_FALL_SPEED := 1150.0
const MOVE_SPEED := 540.0
const MOVE_ACCEL := 2400.0
const CAMERA_LEAD := 200.0
## Höhenpunkte pro Tag: alle 250 Punkte eine neue Tageszeit, nach der Nacht
## wieder Morgen (passend zu den Meilensteinen).
const POINTS_PER_DAY := 1000.0
## Das Karopapier wandert halb so schnell wie die Plattformen (Tiefenwirkung).
const PAPER_PARALLAX := 0.5
# Android-Neigung: gravity.x ist durch Godots Sensor-Remapping immer die
# Bildschirm-X-Achse, egal ob das Gerät links oder rechts im Querformat liegt.
const TILT_DEADZONE := 0.03
const TILT_MAX := 0.34
const TILT_SMOOTHING := 14.0
const TILT_CALIBRATION_TIME := 0.35
const TILT_SENSOR_TIMEOUT := 1.2
const TILT_GRAVITY_FILTER := 14.0
const TILT_ACCEL_FILTER := 7.0
const PLATFORM_WIDTH := 168.0
const PLATFORM_HEIGHT := 24.0
const PLATFORM_GAP_MIN := 96.0
const PLATFORM_GAP_MAX := 132.0
const JUMP_REACH_SAFETY := 0.72
const ENGINE_JUMP_EFFICIENCY := 0.95
# 256-px-Textur; 0.2625 ergibt dieselbe sichtbare Größe wie zuvor 96 px × 0.7.
const BASE_SPRITE_SCALE := Vector2(0.29, 0.29)

const FILL_RUN := preload("res://assets/mascot/fill_run_side.png")
const FILL_JUMP := preload("res://assets/mascot/fill_jump_side.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")

var _state := State.MENU
var _overlay_mode := "start"
var _score := 0
var _height_points := 0
var _start_y := START_Y
var _highest_y := START_Y
var _highest_x := 0.0
var _last_type := "static"
var _touch_axis := 0.0
var _is_touching_left := false
var _is_touching_right := false
var _platform_list: Array[JumpPlatform] = []
var _rng := RandomNumberGenerator.new()
var _squash_tween: Tween
var _bonus_points := 0
var _stars: Array[PickupStar] = []
var _lemons: Array[PickupLemon] = []
var _next_milestone := 250
var _pause_layer: Control
var _new_best := false
var _last_camera_y := 360.0
var _view_width := VIEW_WIDTH
## Sichtbare Höhe; auf 4:3-Tablets größer als 720 (MinigameCabinet).
var _view_height := 720.0
var _tilt_supported := false
var _tilt_active := false
var _tilt_zero := 0.0
var _tilt_axis := 0.0
var _tilt_calibration_left := 0.0
var _tilt_calibration_sum := 0.0
var _tilt_calibration_count := 0
var _tilt_missing_time := 0.0
var _tilt_filtered := Vector3.ZERO

@onready var clouds: Control = $Background/Clouds
@onready var sky: PaperSky = $Background/Sky
@onready var butterflies: Control = $Background/Butterflies
@onready var platforms: Node2D = $Platforms
@onready var player: CharacterBody2D = $Player
@onready var sprite: Sprite2D = $Player/Sprite
@onready var camera: Camera2D = $Camera2D
@onready var hud_root: Control = $HUD/HUDRoot
@onready var back_button: Button = $HUD/HUDRoot/BackButton
@onready var score_label: Label = $HUD/HUDRoot/ScoreLabel
@onready var coin_pill: PanelContainer = $HUD/HUDRoot/CoinPill
@onready var coin_label: Label = $HUD/HUDRoot/CoinPill/CoinRow/CoinLabel
@onready var left_button: Button = $HUD/HUDRoot/LeftButton
@onready var right_button: Button = $HUD/HUDRoot/RightButton
@onready var overlay: Control = $HUD/HUDRoot/Overlay
@onready var overlay_title: Label = $HUD/HUDRoot/Overlay/Center/Card/VBox/Title
@onready var overlay_fill: TextureRect = $HUD/HUDRoot/Overlay/Center/Card/VBox/FillImage
@onready var overlay_message: Label = $HUD/HUDRoot/Overlay/Center/Card/VBox/Message
@onready var overlay_score: Label = $HUD/HUDRoot/Overlay/Center/Card/VBox/Score
@onready var overlay_highscore: Label = $HUD/HUDRoot/Overlay/Center/Card/VBox/Highscore
@onready var primary_button: Button = $HUD/HUDRoot/Overlay/Center/Card/VBox/Buttons/PrimaryButton
@onready var menu_button: Button = $HUD/HUDRoot/Overlay/Center/Card/VBox/Buttons/MenuButton


func _ready() -> void:
	MusicManager.play_track("jump")
	_rng.randomize()
	_view_width = get_viewport_rect().size.x
	_view_height = maxf(720.0, get_viewport_rect().size.y)
	_tilt_supported = OS.get_name() == "Android"
	_tilt_active = _tilt_supported
	hud_root.theme = FillTheme.get_theme()
	_style_ui()
	back_button.pressed.connect(_on_back_pressed)
	primary_button.pressed.connect(_on_primary_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	left_button.button_down.connect(_on_touch_left.bind(true))
	left_button.button_up.connect(_on_touch_left.bind(false))
	right_button.button_down.connect(_on_touch_right.bind(true))
	right_button.button_up.connect(_on_touch_right.bind(false))
	CoinManager.coins_changed.connect(_on_coins_changed)
	_on_coins_changed(CoinManager.get_coins())
	overlay.z_index = 100
	GameCard.dress_overlay(overlay, Color("#7CC08A"), 5)
	_pause_layer = GameFx.build_pause_overlay(hud_root, _resume_game, _on_menu_pressed)
	var pause_button := GameFx.build_pause_button(hud_root, _pause_game)
	_create_player_shadow()
	_reset_world()
	_apply_safe_area(pause_button)
	_refresh_control_visibility()
	overlay_fill.texture = FILL_CHEER
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
	else:
		_show_overlay("start")


func _style_ui() -> void:
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	GameKit.add_home_icon(back_button)
	FillTheme.style_title(score_label, 52, FillTheme.WHITE)
	score_label.add_theme_constant_override("outline_size", 12)
	score_label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	FillTheme.style_title(overlay_title, 34, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_message, 18, FillTheme.INK, false)
	FillTheme.style_title(overlay_score, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_highscore, 17, FillTheme.MUTED, false)
	FillTheme.apply_button_skin(left_button, Color(1, 1, 1, 0.97), FillTheme.TEAL_DEEP, 30)
	FillTheme.style_button_text(left_button, 34, FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(right_button, Color(1, 1, 1, 0.97), FillTheme.TEAL_DEEP, 30)
	FillTheme.style_button_text(right_button, 34, FillTheme.TEAL_DEEP)
	overlay.visible = true


func _process(_delta: float) -> void:
	# Tageszeit nach Höhe; das Papier wandert mit der Kamera.
	sky.day = float(_height_points) / POINTS_PER_DAY
	sky.scroll.y = (camera.position.y - _camera_start_y()) * PAPER_PARALLAX
	var tint := sky.decor_tint()
	clouds.modulate = tint
	butterflies.modulate = tint


func _physics_process(delta: float) -> void:
	_update_tilt(delta)
	if _state != State.PLAYING:
		return
	var axis := Input.get_axis("ui_left", "ui_right")
	if Input.is_physical_key_pressed(KEY_A):
		axis = -1.0
	if Input.is_physical_key_pressed(KEY_D):
		axis = 1.0
	axis += _touch_axis + _tilt_axis
	axis = clampf(axis, -1.0, 1.0)
	player.velocity.x = move_toward(player.velocity.x, axis * MOVE_SPEED, MOVE_ACCEL * delta)
	player.velocity.y = minf(player.velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	var was_falling := player.velocity.y > 0.0
	player.move_and_slide()
	if player.is_on_floor() and was_falling:
		_bounce()
	if player.position.x < -50.0:
		player.position.x = _view_width + 50.0
	elif player.position.x > _view_width + 50.0:
		player.position.x = -50.0
	var run_weight := 0.0
	if player.is_on_floor():
		run_weight = clampf(absf(player.velocity.x) / MOVE_SPEED, 0.0, 1.0)
	if absf(player.velocity.x) > 8.0:
		sprite.flip_h = player.velocity.x < 0.0
	var wanted_texture := FILL_RUN if player.is_on_floor() else FILL_JUMP
	if sprite.texture != wanted_texture:
		sprite.texture = wanted_texture
	_sync_player_shadow()
	var air_tilt := clampf(player.velocity.y / MAX_FALL_SPEED, -1.0, 1.0) * 0.10
	sprite.rotation = clampf(player.velocity.x / MOVE_SPEED, -1.0, 1.0) * 0.16 + air_tilt
	sprite.position.y = sin(Time.get_ticks_msec() * 0.018) * 2.2 * run_weight if run_weight > 0.02 else 0.0
	if player.position.y < camera.position.y - CAMERA_LEAD:
		camera.position.y = player.position.y + CAMERA_LEAD
	_height_points = maxi(_height_points, int(maxf(0.0, _start_y - player.position.y) / 8.0))
	_set_score(_height_points + _bonus_points)
	_update_stars()
	_update_lemons()
	_check_milestones()
	if player.position.y > camera.position.y + _view_height * 0.5 + 70.0:
		_die()
		return
	_generate_platforms()
	_cleanup_platforms()


func _reset_world() -> void:
	for platform in _platform_list:
		if is_instance_valid(platform):
			platform.queue_free()
	_platform_list.clear()
	for child in platforms.get_children():
		child.queue_free()
	player.position = Vector2(_view_width * 0.5, START_Y - 140.0)
	player.velocity = Vector2.ZERO
	sprite.scale = BASE_SPRITE_SCALE
	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	sprite.flip_h = false
	sprite.texture = FILL_RUN
	_sync_player_shadow()
	camera.position = Vector2(_view_width * 0.5, _camera_start_y())
	_last_camera_y = camera.position.y
	if sky != null:
		sky.snap_to(0.0)
	get_tree().paused = false
	if _pause_layer != null:
		_pause_layer.visible = false
	_start_y = START_Y
	_highest_y = START_Y
	_highest_x = _view_width * 0.5
	_last_type = "static"
	_score = 0
	_height_points = 0
	_bonus_points = 0
	_next_milestone = 250
	_new_best = false
	_stars.clear()
	_lemons.clear()
	score_label.text = "0"
	_touch_axis = 0.0
	_is_touching_left = false
	_is_touching_right = false
	_tilt_axis = 0.0
	_create_platform(Vector2(_highest_x, START_Y), "static")
	for _index in 6:
		_spawn_next_platform()


func _start_game() -> void:
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
		return
	if not CoinManager.spend_coins(1):
		_show_overlay("start")
		return
	SFXManager.play_click()
	_reset_world()
	_state = State.COUNTDOWN
	overlay.visible = false
	GameFx.countdown(hud_root, _begin_play)


func _begin_play() -> void:
	if _state != State.COUNTDOWN:
		return
	_state = State.PLAYING
	_start_tilt_calibration()
	if _tilt_active:
		GameKit.show_touch_hint(hud_root, "Neige dein Gerät!", "tilt", 136.0, "jump")
	else:
		GameKit.show_touch_hint(hud_root, "Halte links oder rechts!", "hold", 136.0, "jump")


func _die() -> void:
	if _state != State.PLAYING:
		return
	_state = State.GAME_OVER
	player.velocity = Vector2.ZERO
	sprite.texture = FILL_SAD
	_sync_player_shadow()
	var previous := SaveManager.get_highscore(HIGHSCORE_ID)
	_new_best = _score > previous
	SFXManager.play("mg_fall")
	GameFx.shake_camera(camera, 12.0, 0.35)
	GameFx.flash(hud_root, Color(1.0, 0.25, 0.2, 0.3), 0.3)
	GameFx.burst(self, player.position, Color("#FF6B6B"), 20, 260.0, 5.0)
	SaveManager.submit_highscore(HIGHSCORE_ID, _score)
	_show_overlay("game_over")


func _bounce() -> void:
	var platform := _landed_platform()
	var spring := platform != null and platform.platform_type == "spring"
	player.velocity.y = SPRING_VELOCITY if spring else JUMP_VELOCITY
	var perfect := false
	if platform != null:
		perfect = absf(player.position.x - platform.position.x) < PLATFORM_WIDTH * 0.18
		platform.on_player_landed()
	GameFx.burst(self, player.position + Vector2(0, 26), Color("#E7D6B4"), 8, 120.0, 2.6)
	if spring:
		SFXManager.play("mg_spring")
		GameFx.burst(self, player.position + Vector2(0, 18), Color("#FF8A65"), 14, 230.0, 4.0)
		GameFx.floating_text(self, player.position + Vector2(0, -64), "Boing!", Color("#FF8A65"), 24)
	else:
		SFXManager.play("mg_jump")
	if perfect:
		_bonus_points += 2
		_set_score(_height_points + _bonus_points)
		SFXManager.play("mg_perfect")
		GameFx.burst(self, player.position + Vector2(0, 18), FillTheme.YELLOW, 10, 170.0, 4.0)
		GameFx.floating_text(self, player.position + Vector2(0, -54), "Perfekt!", FillTheme.YELLOW, 22)
	if _squash_tween != null and _squash_tween.is_valid():
		_squash_tween.kill()
	if spring:
		sprite.scale = Vector2(BASE_SPRITE_SCALE.x * 1.28, BASE_SPRITE_SCALE.y * 0.68)
	else:
		sprite.scale = Vector2(BASE_SPRITE_SCALE.x * 1.16, BASE_SPRITE_SCALE.y * 0.78)
	_squash_tween = create_tween()
	_squash_tween.tween_property(sprite, "scale", BASE_SPRITE_SCALE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _landed_platform() -> JumpPlatform:
	for index in player.get_slide_collision_count():
		var collision := player.get_slide_collision(index)
		if collision == null:
			continue
		var collider := collision.get_collider()
		if collider is JumpPlatform:
			return collider as JumpPlatform
	return null


func _create_player_shadow() -> void:
	var shadow := Sprite2D.new()
	shadow.name = "DropShadow"
	shadow.texture = FILL_RUN
	shadow.centered = true
	shadow.position = Vector2(8, 10)
	shadow.modulate = Color(0.10, 0.05, 0.02, 0.20)
	shadow.z_index = 0
	shadow.show_behind_parent = true
	sprite.add_child(shadow)


func _sync_player_shadow() -> void:
	var shadow := sprite.get_node_or_null("DropShadow") as Sprite2D
	if shadow == null:
		return
	shadow.texture = sprite.texture
	shadow.flip_h = sprite.flip_h
	shadow.position = Vector2(-8.0 if sprite.flip_h else 8.0, 10.0)


func _create_platform(at_position: Vector2, type_name: String) -> void:
	var platform := JumpPlatform.new()
	platform.setup(type_name, PLATFORM_WIDTH, PLATFORM_HEIGHT, _rng)
	platform.position = at_position
	_register_platform(platform)


func _register_platform(platform: JumpPlatform) -> void:
	platforms.add_child(platform)
	_platform_list.append(platform)
	_last_type = platform.platform_type
	if platform.platform_type != "breakable":
		var pickup_roll := _rng.randf()
		if pickup_roll < 0.58:
			var star := PickupStar.new()
			star.position = Vector2(_rng.randf_range(-38.0, 38.0), -58.0)
			platform.add_child(star)
			_stars.append(star)
		elif pickup_roll < 0.72:
			var lemon := PickupLemon.new()
			lemon.position = Vector2(_rng.randf_range(-34.0, 34.0), -64.0)
			platform.add_child(lemon)
			_lemons.append(lemon)


func _spawn_next_platform() -> void:
	var gap := _rng.randf_range(PLATFORM_GAP_MIN, PLATFORM_GAP_MAX)
	_highest_y -= gap
	var type_name := _pick_platform_type()
	var platform := JumpPlatform.new()
	platform.setup(type_name, PLATFORM_WIDTH, PLATFORM_HEIGHT, _rng)
	var prev_move_range := 0.0
	if not _platform_list.is_empty():
		prev_move_range = _platform_list[_platform_list.size() - 1].get_move_range()
	var max_offset := _max_platform_offset(gap, prev_move_range, platform.get_move_range())
	var margin := PLATFORM_WIDTH * 0.5 + 150.0
	var min_x := maxf(margin, _highest_x - max_offset)
	var max_x := minf(_view_width - margin, _highest_x + max_offset)
	var x := _rng.randf_range(min_x, max_x)
	platform.position = Vector2(x, _highest_y)
	_highest_x = x
	_register_platform(platform)


## Kamera so, dass die Startplattform wie auf 16:9 über dem unteren Rand steht;
## höhere Bildschirme zeigen mehr Himmel darüber.
func _camera_start_y() -> float:
	return 720.0 - _view_height * 0.5


func _max_platform_offset(gap: float, prev_move_range: float, next_move_range: float) -> float:
	# Waagerechter Abstand, den Fill bei diesem Höhenunterschied mit einem
	# normalen Sprung sicher erreichen kann (inkl. etwas Puffer für Reaktion
	# und Beschleunigung). Bewegliche Plattformen schwingen um ihre Startposition;
	# ihre Hubweite wird vorher abgezogen, damit der Sprung immer klappt.
	var jump_speed := absf(JUMP_VELOCITY) * ENGINE_JUMP_EFFICIENCY
	var discriminant := jump_speed * jump_speed - 2.0 * GRAVITY * gap
	if discriminant <= 0.0:
		return PLATFORM_WIDTH * 0.5
	var air_time := (jump_speed + sqrt(discriminant)) / GRAVITY
	var reach := MOVE_SPEED * air_time * JUMP_REACH_SAFETY + PLATFORM_WIDTH * 0.5
	reach -= prev_move_range + next_move_range
	return maxf(reach, PLATFORM_WIDTH * 0.5)


func _pick_platform_type() -> String:
	var difficulty := clampf(float(_score) / 700.0, 0.0, 1.0)
	var roll := _rng.randf()
	if _score > 140 and roll < 0.1 + difficulty * 0.08:
		return "spring"
	if roll < 0.22 + difficulty * 0.18 and _last_type != "breakable":
		return "breakable"
	if roll < 0.42 + difficulty * 0.2:
		return "moving"
	return "static"


func _generate_platforms() -> void:
	var guard := 0
	while _highest_y > camera.position.y - _view_height * 0.5 - 340.0 and guard < 20:
		_spawn_next_platform()
		guard += 1


func _cleanup_platforms() -> void:
	for index in range(_platform_list.size() - 1, -1, -1):
		var platform := _platform_list[index]
		if not is_instance_valid(platform):
			_platform_list.remove_at(index)
			continue
		if platform.position.y > camera.position.y + _view_height * 0.5 + 160.0:
			platform.queue_free()
			_platform_list.remove_at(index)


func _show_overlay(mode: String) -> void:
	GameKit.clear_touch_hint(hud_root)
	_overlay_mode = mode
	overlay.visible = true
	overlay.modulate.a = 0.0
	_configure_overlay_content(mode)
	var tween := create_tween()
	tween.tween_property(overlay, "modulate:a", 1.0, 0.16)


func _configure_overlay_content(mode: String) -> void:
	_clear_overlay_extras()
	var coins := CoinManager.get_coins()
	var highscore := SaveManager.get_highscore(HIGHSCORE_ID)
	var vbox := overlay.get_node("Center/Card/VBox") as VBoxContainer
	overlay_highscore.text = "Bestwert: %d" % highscore
	overlay_highscore.visible = true
	overlay_score.visible = false
	overlay_fill.texture = FILL_CHEER
	primary_button.visible = true
	primary_button.disabled = false
	match mode:
		"game_over":
			var medal := GameFx.medal_for(_score, 80, 200, 400)
			overlay_title.text = "Vorbei!"
			overlay_message.text = "Dein Ergebnis" if medal.is_empty() else "Dein Ergebnis · %s" % medal
			overlay_score.text = "Punkte: %d" % _score
			overlay_score.visible = true
			overlay_fill.texture = FILL_SAD
			overlay_highscore.text = "Neuer Bestwert!" if _new_best else "Bestwert: %d" % highscore
			var medal_row := GameKit.make_medal_row(medal)
			if medal_row != null:
				vbox.add_child(medal_row)
				vbox.move_child(medal_row, overlay_highscore.get_index())
			var result_text := "Vorbei! Du hast %d Punkte gesammelt." % _score
			if _new_best:
				result_text += " Das ist ein neuer Bestwert!"
			if medal.is_empty():
				result_text += " Sammle noch ein paar Punkte für eine Medaille."
			else:
				result_text += " Du hast %s erreicht." % medal
			if coins > 0:
				primary_button.text = "Nochmal (eine Münze)"
			else:
				primary_button.text = "Keine Münze übrig"
				primary_button.disabled = true
				overlay_message.text = "Du brauchst eine Münze für einen neuen Versuch."
				result_text += " Du brauchst eine Münze für einen neuen Versuch."
			GameKit.add_result_speaker(vbox, result_text, vbox.get_node("Buttons"))
		"disabled":
			overlay_title.text = "Spiele gesperrt"
			overlay_message.text = "Ein Erwachsener kann Mini-Games im Elternbereich erlauben."
			overlay_highscore.visible = false
			overlay_fill.texture = FILL_SAD
			primary_button.visible = false
		_:
			overlay_title.text = "Lemon Jump"
			var use_tilt := _tilt_supported and _tilt_active
			if coins > 0:
				if use_tilt:
					overlay_message.text = "Fill springt automatisch. Neige dein Gerät nach links oder rechts und sammle Sterne. Eine Münze pro Versuch."
				else:
					overlay_message.text = "Fill springt automatisch. Halte links oder rechts und sammle Sterne. Eine Münze pro Versuch."
				primary_button.text = "Spielen (eine Münze)"
			else:
				overlay_message.text = "Du brauchst eine Münze für einen Versuch. Verdiene sie in einer Lektion."
				primary_button.text = "Eine Münze nötig"
				primary_button.disabled = true
			if coins > 0:
				if use_tilt:
					GameKit.add_tutorial(
						vbox,
						"tilt",
						["Gerät neigen", "Automatisch springen", "Sterne sammeln"],
						"Fill springt automatisch. Neige dein Gerät nach links oder rechts, um zu steuern. Sammle Sterne und lande in der Mitte der Plattform. Eine Münze pro Versuch.",
						overlay_highscore,
						"jump"
					)
				else:
					GameKit.add_tutorial(
						vbox,
						"hold",
						["Pfeile halten", "Automatisch springen", "Sterne sammeln"],
						"Fill springt automatisch. Halte links oder rechts, um zu steuern. Sammle Sterne und lande in der Mitte der Plattform. Eine Münze pro Versuch.",
						overlay_highscore,
						"jump"
					)
	_fill_primary_style(coins)
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 20, FillTheme.INK)
	GameCard.refresh(overlay)


func _clear_overlay_extras() -> void:
	var vbox := overlay.get_node_or_null("Center/Card/VBox")
	if vbox == null:
		return
	for child in vbox.get_children():
		if child.name in ["Tutorial", "MedalRow", "ResultSpeakerRow"]:
			vbox.remove_child(child)
			child.queue_free()


func _fill_primary_style(coins: int) -> void:
	var enabled := coins > 0 and _overlay_mode != "disabled"
	var background := FillTheme.YELLOW if enabled else Color("#E4E9EC")
	var text_color := FillTheme.TEAL_DEEP if enabled else FillTheme.MUTED
	FillTheme.apply_button_skin(primary_button, background, text_color, 24)
	FillTheme.style_button_text(primary_button, 22, text_color)
	primary_button.add_theme_color_override("font_disabled_color", FillTheme.MUTED)


func _on_primary_pressed() -> void:
	if primary_button.disabled:
		return
	_start_game()


func _on_menu_pressed() -> void:
	SFXManager.play_click()
	GameKit.stop_voice()
	get_tree().paused = false
	SceneTransition.change_scene(MAIN_SCENE)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	GameKit.stop_voice()
	get_tree().paused = false
	SceneTransition.change_scene(HUB_SCENE)


func _pause_game() -> void:
	if _state != State.PLAYING:
		return
	get_tree().paused = true
	_pause_layer.visible = true


func _resume_game() -> void:
	get_tree().paused = false
	if _pause_layer != null:
		_pause_layer.visible = false
	_start_tilt_calibration()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and (key.keycode == KEY_ESCAPE or key.keycode == KEY_P):
			if _state == State.PLAYING:
				_pause_game()
				get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _state == State.PLAYING:
			_pause_game()
		elif _state != State.COUNTDOWN:
			_on_back_pressed()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if _state == State.PLAYING:
			_pause_game()


func _exit_tree() -> void:
	MusicManager.play_track("study")
	GameKit.stop_voice()
	if get_tree() != null:
		get_tree().paused = false


func _apply_safe_area(pause_button: Button) -> void:
	var safe := GameKit.safe_insets(get_viewport_rect().size)
	if safe == Vector4.ZERO:
		return
	back_button.position += Vector2(safe.x, safe.y)
	pause_button.position += Vector2(safe.x, safe.y)
	score_label.offset_top += safe.y
	score_label.offset_bottom += safe.y
	coin_pill.offset_left -= safe.z
	coin_pill.offset_right -= safe.z
	coin_pill.offset_top += safe.y
	coin_pill.offset_bottom += safe.y
	left_button.offset_left += safe.x
	left_button.offset_right += safe.x
	left_button.offset_top -= safe.w
	left_button.offset_bottom -= safe.w
	right_button.offset_left -= safe.z
	right_button.offset_right -= safe.z
	right_button.offset_top -= safe.w
	right_button.offset_bottom -= safe.w


func _on_touch_left(pressed: bool) -> void:
	_is_touching_left = pressed
	_refresh_touch_axis()


func _on_touch_right(pressed: bool) -> void:
	_is_touching_right = pressed
	_refresh_touch_axis()


func _refresh_touch_axis() -> void:
	_touch_axis = 0.0
	if _is_touching_left:
		_touch_axis -= 1.0
	if _is_touching_right:
		_touch_axis += 1.0


## Wandelt den Schwerkraftvektor in eine horizontale Steuerachse um.
## Godot remappt die Android-Sensorachsen bereits auf den Bildschirm, daher
## ist gravity.x im Querformat immer die Links-rechts-Achse.
static func tilt_axis_from_gravity(gravity: Vector3, zero_roll: float = 0.0) -> float:
	if gravity.length_squared() < 0.0001:
		return 0.0
	var roll := gravity.x / gravity.length()
	var delta := roll - zero_roll
	var magnitude := absf(delta)
	if magnitude <= TILT_DEADZONE:
		return 0.0
	var strength := clampf(
		(magnitude - TILT_DEADZONE) / maxf(TILT_MAX - TILT_DEADZONE, 0.0001),
		0.0,
		1.0
	)
	return strength if delta > 0.0 else -strength


func _read_tilt_vector(delta: float) -> Vector3:
	# Primär der Gravitationssensor; auf Geräten ohne TYPE_GRAVITY (oder wenn
	# er 0 liefert) fallback auf den fast überall vorhandenen Beschleunigungs-
	# sensor mit Tiefpass, damit die Neigung auch dort funktioniert.
	var gravity := Input.get_gravity()
	if gravity.length_squared() >= 0.01:
		if _tilt_filtered.length_squared() < 0.01:
			_tilt_filtered = gravity
		else:
			_tilt_filtered = _tilt_filtered.lerp(gravity, clampf(delta * TILT_GRAVITY_FILTER, 0.0, 1.0))
		return _tilt_filtered
	var accel := Input.get_accelerometer()
	if accel.length_squared() >= 0.01:
		if _tilt_filtered.length_squared() < 0.01:
			_tilt_filtered = accel
		else:
			_tilt_filtered = _tilt_filtered.lerp(accel, clampf(delta * TILT_ACCEL_FILTER, 0.0, 1.0))
		return _tilt_filtered
	_tilt_filtered = Vector3.ZERO
	return Vector3.ZERO


func _update_tilt(delta: float) -> void:
	if not _tilt_supported:
		return
	var gravity := _read_tilt_vector(delta)
	if gravity.length_squared() < 0.01:
		_tilt_missing_time += delta
		if _tilt_missing_time >= TILT_SENSOR_TIMEOUT:
			_set_tilt_active(false)
		_tilt_axis = move_toward(_tilt_axis, 0.0, TILT_SMOOTHING * delta)
		return
	_tilt_missing_time = 0.0
	_set_tilt_active(true)
	if _state != State.PLAYING:
		_tilt_axis = move_toward(_tilt_axis, 0.0, TILT_SMOOTHING * delta)
		return
	if _tilt_calibration_left > 0.0:
		_tilt_calibration_left -= delta
		_tilt_calibration_sum += gravity.x / gravity.length()
		_tilt_calibration_count += 1
		if _tilt_calibration_left <= 0.0:
			_tilt_zero = _tilt_calibration_sum / float(maxi(1, _tilt_calibration_count))
		_tilt_axis = 0.0
		return
	var target := tilt_axis_from_gravity(gravity, _tilt_zero)
	_tilt_axis = move_toward(_tilt_axis, target, TILT_SMOOTHING * delta)


func _start_tilt_calibration() -> void:
	_tilt_calibration_left = TILT_CALIBRATION_TIME
	_tilt_calibration_sum = 0.0
	_tilt_calibration_count = 0
	_tilt_axis = 0.0
	var gravity := _read_tilt_vector(1.0)
	if gravity.length_squared() > 0.01:
		_tilt_zero = gravity.x / gravity.length()


func _set_tilt_active(active: bool) -> void:
	if _tilt_active == active:
		return
	_tilt_active = active
	_refresh_control_visibility()
	if is_instance_valid(overlay) and overlay.visible:
		_configure_overlay_content(_overlay_mode)


func _refresh_control_visibility() -> void:
	var show_buttons := not (_tilt_supported and _tilt_active)
	if is_instance_valid(left_button):
		left_button.visible = show_buttons
	if is_instance_valid(right_button):
		right_button.visible = show_buttons


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	coin_pill.visible = SaveManager.is_minigames_enabled()
	if overlay.visible:
		_configure_overlay_content(_overlay_mode)
	if coin_pill == null or not coin_pill.visible:
		return
	coin_pill.pivot_offset = coin_pill.size * 0.5
	var tween := create_tween()
	tween.tween_property(coin_pill, "scale", Vector2(1.07, 1.07), 0.09)
	tween.tween_property(coin_pill, "scale", Vector2.ONE, 0.16)


func _set_score(value: int) -> void:
	if value <= _score:
		return
	_score = value
	score_label.text = str(_score)


func _update_stars() -> void:
	for index in range(_stars.size() - 1, -1, -1):
		var star := _stars[index]
		if not is_instance_valid(star):
			_stars.remove_at(index)
			continue
		if player.position.distance_to(star.global_position) < 42.0:
			var at_position := star.global_position
			_stars.remove_at(index)
			star.queue_free()
			_bonus_points += 2
			_set_score(_height_points + _bonus_points)
			SFXManager.play("mg_star")
			GameFx.burst(self, at_position, Color("#FFD54F"), 12, 180.0, 4.0)
			GameFx.floating_text(self, at_position + Vector2(0, -42), "+2", Color("#FFD54F"), 22)


func _update_lemons() -> void:
	for index in range(_lemons.size() - 1, -1, -1):
		var lemon := _lemons[index]
		if not is_instance_valid(lemon):
			_lemons.remove_at(index)
			continue
		if player.position.distance_to(lemon.global_position) < 44.0:
			var at_position := lemon.global_position
			_lemons.remove_at(index)
			lemon.queue_free()
			_bonus_points += 4
			_set_score(_height_points + _bonus_points)
			SFXManager.play("mg_lemon")
			GameFx.burst(self, at_position, FillTheme.YELLOW, 14, 190.0, 4.0)
			GameFx.floating_text(self, at_position + Vector2(0, -42), "+4", FillTheme.YELLOW, 22)


func _check_milestones() -> void:
	if _height_points < _next_milestone:
		return
	_next_milestone += 250
	SFXManager.play("mg_milestone")
	GameFx.burst(self, player.position, FillTheme.YELLOW, 14, 200.0, 4.0)
	GameFx.floating_text(self, player.position + Vector2(0, -64), "Super!", FillTheme.YELLOW, 24)
	GameFx.pulse(score_label, Vector2(1.12, 1.12), 0.14)
