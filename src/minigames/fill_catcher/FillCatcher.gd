class_name FillCatcher
extends Control

enum State { MENU, COUNTDOWN, PLAYING, GAME_OVER }

const MAIN_SCENE := "res://main.tscn"
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const HIGHSCORE_ID := "fill_catcher"
const GAME_DURATION := 30.0
const TIME_BONUS := 2.0
const RARE_TIME_BONUS := 10.0
const MAX_LIVES := 3
const PLAYER_SIZE := Vector2(100, 100)
const PLAYER_SPEED := 660.0
const SPAWN_START := 0.75
const SPAWN_MIN := 0.42
const FALL_SPEED_START := 230.0
const FALL_SPEED_MAX := 430.0
const TILT_DEADZONE := 0.03
const TILT_MAX := 0.34
const TILT_SMOOTHING := 14.0
const TILT_CALIBRATION_TIME := 0.35
const TILT_SENSOR_TIMEOUT := 1.2
const TILT_GRAVITY_FILTER := 14.0
const TILT_ACCEL_FILTER := 7.0
## Breite der Spielfläche. Breitere Bildschirme zeigen links und rechts nur
## Papier, damit die Laufwege überall gleich lang sind.
const PLAY_WIDTH := 1280.0
## Höhe der Theke am unteren Rand, auf der Fill steht.
const COUNTER_HEIGHT := 46.0
## Am Rundenende ist es Nacht (0.75 = Nacht, siehe PaperSky).
const ROUND_DAY := 0.78

const FILL_CATCH := preload("res://assets/mascot/fill_catch.png")
const FILL_CHEER := preload("res://assets/mascot/fill_cheer.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")

var _state := State.MENU
var _overlay_mode := "start"
var _score := 0
var _lives := MAX_LIVES
var _time_left := GAME_DURATION
var _elapsed := 0.0
var _spawn_timer := 0.0
var _pointer_target := -1.0
var _touch_left := false
var _touch_right := false
var _end_time_up := false
var _items: Array[FallingItem] = []
var _rng := RandomNumberGenerator.new()
var _player_tween: Tween
var _combo := 0
var _best_combo := 0
var _combo_timer := 0.0
var _fever_left := 0.0
var _fever_cooldown := 0.0
var _combo_label: Label
var _pause_layer: Control
var _new_best := false
var _fever_tint: ColorRect
var _time_bar: ProgressBar
var _time_fill_style: StyleBoxFlat
var _hearts: Array[HeartArt] = []
var _player_base_y := 0.0
var _player_shadow: Polygon2D
var _tilt_supported := false
var _tilt_active := false
var _tilt_zero := 0.0
var _tilt_axis := 0.0
var _tilt_calibration_left := 0.0
var _tilt_calibration_sum := 0.0
var _tilt_calibration_count := 0
var _tilt_missing_time := 0.0
var _tilt_filtered := Vector3.ZERO

@onready var game_area: Control = $GameArea
@onready var sky: PaperSky = $Background
@onready var counter: PaperGround = $Counter
@onready var player: TextureRect = $GameArea/Player
@onready var back_button: Button = $HUD/BackButton
@onready var stats_row: HBoxContainer = $HUD/StatsRow
@onready var time_label: Label = $HUD/StatsRow/TimePill/TimeLabel
@onready var score_label: Label = $HUD/StatsRow/ScorePill/ScoreLabel
@onready var lives_pill: PanelContainer = $HUD/StatsRow/LivesPill
@onready var lives_label: Label = $HUD/StatsRow/LivesPill/LivesLabel
@onready var coin_pill: PanelContainer = $HUD/CoinPill
@onready var coin_label: Label = $HUD/CoinPill/CoinRow/CoinLabel
@onready var left_button: Button = $HUD/LeftButton
@onready var right_button: Button = $HUD/RightButton
@onready var hint_label: Label = $HUD/HintLabel
@onready var overlay: Control = $Overlay
@onready var overlay_title: Label = $Overlay/Center/Card/VBox/Title
@onready var overlay_fill: TextureRect = $Overlay/Center/Card/VBox/FillImage
@onready var overlay_message: Label = $Overlay/Center/Card/VBox/Message
@onready var overlay_score: Label = $Overlay/Center/Card/VBox/Score
@onready var overlay_highscore: Label = $Overlay/Center/Card/VBox/Highscore
@onready var primary_button: Button = $Overlay/Center/Card/VBox/Buttons/PrimaryButton
@onready var menu_button: Button = $Overlay/Center/Card/VBox/Buttons/MenuButton


func _ready() -> void:
	MusicManager.play_track("catcher")
	_rng.randomize()
	_tilt_supported = OS.get_name() == "Android"
	_tilt_active = _tilt_supported
	theme = FillTheme.get_theme()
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
	_layout_play_area()
	resized.connect(_layout_play_area)
	_create_player_shadow()
	_create_fever_tint()
	_create_combo_label()
	_create_time_bar()
	_create_hearts()
	overlay.z_index = 100
	GameCard.dress_overlay(overlay, Color("#F28B6B"), 7)
	_pause_layer = GameFx.build_pause_overlay(self, _resume_game, _on_menu_pressed)
	var pause_button := GameFx.build_pause_button($HUD, _pause_game)
	_reset_game()
	_apply_safe_area(pause_button)
	overlay_fill.texture = FILL_CHEER
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
	else:
		_show_overlay("start")


func _style_ui() -> void:
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	GameKit.add_home_icon(back_button)
	FillTheme.style_title(overlay_title, 34, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_message, 18, FillTheme.INK, false)
	FillTheme.style_title(overlay_score, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_highscore, 17, FillTheme.MUTED, false)
	FillTheme.style_label(time_label, 20, FillTheme.TEAL_DEEP, true)
	FillTheme.style_label(score_label, 20, FillTheme.TEAL_DEEP, true)
	FillTheme.style_label(lives_label, 20, FillTheme.ERROR, true)
	FillTheme.style_label(hint_label, 16, FillTheme.WHITE, true)
	if _tilt_supported:
		hint_label.text = "Ziehe Fill, tippe oder neige dein Gerät"
	else:
		hint_label.text = "Ziehe Fill oder tippe auf das Ziel"
	hint_label.add_theme_constant_override("outline_size", 6)
	hint_label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(left_button, Color(1, 1, 1, 0.97), FillTheme.TEAL_DEEP, 30)
	FillTheme.style_button_text(left_button, 34, FillTheme.TEAL_DEEP)
	FillTheme.apply_button_skin(right_button, Color(1, 1, 1, 0.97), FillTheme.TEAL_DEEP, 30)
	FillTheme.style_button_text(right_button, 34, FillTheme.TEAL_DEEP)


func _process(delta: float) -> void:
	_update_tilt(delta)
	_update_daylight()
	if _state != State.PLAYING:
		return
	_elapsed += delta
	_time_left = maxf(0.0, _time_left - delta)
	if _time_left <= 0.0:
		_end_game(true, true)
		return
	_update_hud()
	_update_combo(delta)
	_update_player(delta)
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_item()
		_spawn_timer = maxf(SPAWN_MIN, SPAWN_START - _elapsed * 0.012)
	_update_items(delta)


func _reset_game() -> void:
	for item in _items:
		if is_instance_valid(item):
			game_area.remove_child(item)
			item.queue_free()
	_items.clear()
	for child in game_area.get_children():
		if child != player and child != _fever_tint and child != _player_shadow:
			game_area.remove_child(child)
			child.queue_free()
	_score = 0
	_lives = MAX_LIVES
	_time_left = GAME_DURATION
	if _time_bar != null:
		_time_bar.max_value = GAME_DURATION
	_elapsed = 0.0
	_combo = 0
	_best_combo = 0
	_combo_timer = 0.0
	_fever_left = 0.0
	_fever_cooldown = 0.0
	_new_best = false
	_spawn_timer = 0.55
	_pointer_target = -1.0
	_touch_left = false
	_touch_right = false
	_tilt_axis = 0.0
	if sky != null:
		sky.snap_to(0.0)
	var view := _view_size()
	player.size = PLAYER_SIZE
	_player_base_y = view.y - PLAYER_SIZE.y - 28.0
	player.position = Vector2((view.x - PLAYER_SIZE.x) * 0.5, _player_base_y)
	player.pivot_offset = PLAYER_SIZE * 0.5
	if _player_shadow != null:
		_player_shadow.position = Vector2(player.position.x + PLAYER_SIZE.x * 0.5, _player_base_y + PLAYER_SIZE.y - 4.0)
	player.rotation = 0.0
	player.texture = FILL_CATCH
	player.modulate = Color.WHITE
	_combo_label.visible = false
	_fever_tint.color.a = 0.0
	get_tree().paused = false
	if _pause_layer != null:
		_pause_layer.visible = false
	_update_hud()
	_update_combo_label()


func _start_game() -> void:
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
		return
	if not CoinManager.spend_coins(1):
		_show_overlay("start")
		return
	SFXManager.play_click()
	_reset_game()
	_state = State.COUNTDOWN
	overlay.visible = false
	GameFx.countdown(self, _begin_play)


func _update_player(delta: float) -> void:
	var axis := Input.get_axis("ui_left", "ui_right")
	if Input.is_physical_key_pressed(KEY_A):
		axis = -1.0
	if Input.is_physical_key_pressed(KEY_D):
		axis = 1.0
	if _touch_left:
		axis -= 1.0
	if _touch_right:
		axis += 1.0
	axis += _tilt_axis
	axis = clampf(axis, -1.0, 1.0)
	if _pointer_target >= 0.0:
		var player_center := player.position.x + player.size.x * 0.5
		axis = clampf((_pointer_target - player_center) / 70.0, -1.0, 1.0)
	var view := _view_size()
	var min_x := 10.0
	var max_x := maxf(min_x, view.x - player.size.x - 10.0)
	player.position.x = clampf(player.position.x + axis * PLAYER_SPEED * delta, min_x, max_x)
	player.rotation = clampf(axis, -1.0, 1.0) * 0.08
	player.position.y = _player_base_y + sin(_elapsed * 4.2) * 2.2
	if _player_shadow != null:
		_player_shadow.position = Vector2(player.position.x + PLAYER_SIZE.x * 0.5, _player_base_y + PLAYER_SIZE.y - 4.0)
		_player_shadow.scale = Vector2(1.0 + absf(axis) * 0.06, 1.0 + sin(_elapsed * 4.2) * 0.05)


func _spawn_item() -> void:
	var roll := _rng.randf()
	var kind := FallingItem.Kind.LEMON
	if roll < 0.31:
		kind = FallingItem.Kind.LEMON
	elif roll < 0.49:
		kind = FallingItem.Kind.STAR
	elif roll < 0.60:
		kind = FallingItem.Kind.COIN
	elif roll < 0.72:
		kind = FallingItem.Kind.CLOCK if _elapsed > 1.5 else FallingItem.Kind.LEMON
	elif roll < 0.75:
		kind = FallingItem.Kind.RARE_CLOCK if _elapsed > 5.0 else FallingItem.Kind.LEMON
	elif roll < 0.80:
		kind = FallingItem.Kind.GOLDEN if _elapsed > 6.0 else FallingItem.Kind.LEMON
	else:
		kind = FallingItem.Kind.OBSTACLE
	if _elapsed < 2.0 and kind == FallingItem.Kind.OBSTACLE:
		kind = FallingItem.Kind.LEMON
	var item_radius := 24.0
	match kind:
		FallingItem.Kind.STAR:
			item_radius = 26.0
		FallingItem.Kind.COIN:
			item_radius = 22.0
		FallingItem.Kind.GOLDEN:
			item_radius = 27.0
		FallingItem.Kind.CLOCK:
			item_radius = 26.0
		FallingItem.Kind.RARE_CLOCK:
			item_radius = 27.0
		FallingItem.Kind.OBSTACLE:
			item_radius = 28.0
	var item := FallingItem.new()
	item.setup(kind, item_radius)
	item.fall_speed = lerpf(FALL_SPEED_START, FALL_SPEED_MAX, clampf(_elapsed / GAME_DURATION, 0.0, 1.0)) * _rng.randf_range(0.9, 1.12)
	var view := _view_size()
	# Höhere Bildschirme (4:3): gleiche Fallzeit wie auf 16:9.
	item.fall_speed *= view.y / 720.0
	var center_x := _rng.randf_range(item_radius + 20.0, view.x - item_radius - 20.0)
	item.position = Vector2(center_x - item_radius, -item_radius * 2.0 - 10.0)
	game_area.add_child(item)
	_items.append(item)


func _update_items(delta: float) -> void:
	var player_rect := Rect2(player.position, player.size)
	for index in range(_items.size() - 1, -1, -1):
		var item := _items[index]
		if not is_instance_valid(item):
			_items.remove_at(index)
			continue
		item.position.y += item.fall_speed * delta
		if item.position.y > _view_size().y + 60.0:
			_items.remove_at(index)
			item.queue_free()
			continue
		if player_rect.intersects(Rect2(item.position, item.size)):
			_items.remove_at(index)
			_handle_catch(item)
			item.queue_free()
			if _state != State.PLAYING:
				return


func _handle_catch(item: FallingItem) -> void:
	var center := item.position + item.size * 0.5
	if item.kind == FallingItem.Kind.OBSTACLE:
		_lives = maxi(0, _lives - 1)
		_reset_combo()
		if _fever_left > 0.0:
			_end_fever()
		_update_hud()
		SFXManager.play("mg_hit")
		GameFx.shake(game_area, 10.0, 0.3)
		GameFx.flash(self, Color(1.0, 0.2, 0.2, 0.3), 0.3)
		GameFx.burst(game_area, center, Color("#E53935"), 16, 220.0, 5.0)
		_flash_player()
		if _lives <= 0:
			SFXManager.play("mg_error")
			_end_game(false, false)
		return
	_combo += 1
	_best_combo = maxi(_best_combo, _combo)
	_combo_timer = 4.0
	var multiplier := _multiplier()
	var points := item.points * multiplier
	if _fever_left > 0.0:
		points *= 2
	if _combo >= 12 and _fever_left <= 0.0 and _fever_cooldown <= 0.0:
		_start_fever()
	_score += points
	_update_hud()
	_pop_score_label()
	_update_combo_label()
	var burst_color := FillTheme.YELLOW
	match item.kind:
		FallingItem.Kind.STAR:
			burst_color = Color("#FFD54F")
		FallingItem.Kind.COIN:
			burst_color = Color("#FFC928")
		FallingItem.Kind.GOLDEN:
			burst_color = Color("#FFD700")
		FallingItem.Kind.CLOCK:
			burst_color = Color("#FFE7A3")
		FallingItem.Kind.RARE_CLOCK:
			burst_color = Color("#D8B4FE")
	var burst_count := 20 if item.kind == FallingItem.Kind.RARE_CLOCK else 12
	GameFx.burst(game_area, center, burst_color, burst_count, 180.0, 4.0)
	if item.kind == FallingItem.Kind.COIN:
		SFXManager.play("mg_coin")
	elif item.kind == FallingItem.Kind.GOLDEN:
		SFXManager.play("mg_golden")
	elif item.kind == FallingItem.Kind.CLOCK or item.kind == FallingItem.Kind.RARE_CLOCK:
		SFXManager.play("mg_time")
	elif item.kind == FallingItem.Kind.STAR:
		SFXManager.play("mg_catch_star")
	else:
		SFXManager.play("mg_catch_lemon")
	_spawn_floating_points(center, points)
	if item.kind == FallingItem.Kind.CLOCK or item.kind == FallingItem.Kind.RARE_CLOCK:
		var rare_clock := item.kind == FallingItem.Kind.RARE_CLOCK
		var time_bonus := RARE_TIME_BONUS if rare_clock else TIME_BONUS
		_time_left += time_bonus
		if _time_bar != null:
			_time_bar.max_value = maxf(GAME_DURATION, _time_left)
		_update_hud()
		GameFx.floating_text(game_area, center + Vector2(0, -30), "Zeit +%d" % int(time_bonus), FillTheme.SUCCESS, 20)
		if rare_clock:
			GameFx.floating_text(game_area, center + Vector2(0, -58), "Seltene Uhr!", Color("#B388FF"), 18)
		GameFx.pulse(time_label, Vector2(1.18, 1.18), 0.1)
	if item.kind == FallingItem.Kind.GOLDEN:
		if _lives < MAX_LIVES:
			_lives += 1
			_update_hud()
			GameFx.floating_text(game_area, center + Vector2(0, -30), "Leben +1", FillTheme.SUCCESS, 20)
		else:
			GameFx.floating_text(game_area, center + Vector2(0, -30), "Leben voll", FillTheme.SUCCESS, 18)


func _pop_score_label() -> void:
	if score_label == null:
		return
	var tween := create_tween()
	score_label.pivot_offset = score_label.size * 0.5
	tween.tween_property(score_label, "scale", Vector2(1.16, 1.16), 0.08)
	tween.tween_property(score_label, "scale", Vector2.ONE, 0.14)


func _spawn_floating_points(at_position: Vector2, points: int) -> void:
	var label := Label.new()
	label.text = "+%d" % points
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(label, 26, FillTheme.TEAL_DEEP)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", FillTheme.WHITE)
	label.position = at_position - Vector2(28.0, 34.0)
	game_area.add_child(label)
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - 64.0, 0.55)
	tween.tween_property(label, "modulate:a", 0.0, 0.55)
	tween.chain().tween_callback(label.queue_free)


func _flash_player() -> void:
	if _player_tween != null and _player_tween.is_valid():
		_player_tween.kill()
	player.modulate = Color(1.0, 0.42, 0.42)
	_player_tween = create_tween()
	_player_tween.tween_property(player, "modulate", Color.WHITE, 0.35)


func _end_game(time_up: bool, play_fanfare: bool) -> void:
	if _state != State.PLAYING:
		return
	_state = State.GAME_OVER
	_pointer_target = -1.0
	_end_time_up = time_up
	player.texture = FILL_CHEER if time_up else FILL_SAD
	if play_fanfare:
		SFXManager.play("mg_fanfare")
	_fever_left = 0.0
	if _fever_tint != null:
		var fever_tween := create_tween()
		fever_tween.tween_property(_fever_tint, "color:a", 0.0, 0.25)
	if _combo_label != null:
		_combo_label.visible = false
	var previous := SaveManager.get_highscore(HIGHSCORE_ID)
	_new_best = _score > previous
	GameFx.shake(game_area, 10.0, 0.35)
	GameFx.flash(self, Color(1.0, 0.25, 0.2, 0.3), 0.3)
	GameFx.burst(game_area, player.position + player.size * 0.5, Color("#FF6B6B"), 18, 240.0, 5.0)
	SaveManager.submit_highscore(HIGHSCORE_ID, _score)
	_show_overlay("game_over")


func _show_overlay(mode: String) -> void:
	GameKit.clear_touch_hint($HUD)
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
			var medal := GameFx.medal_for(_score, 30, 70, 120)
			overlay_title.text = "Zeit um!" if _end_time_up else "Vorbei!"
			overlay_message.text = "Dein Ergebnis" if medal.is_empty() else "Dein Ergebnis · %s" % medal
			overlay_score.text = "Punkte: %d" % _score
			if _best_combo >= 2:
				overlay_score.text += " · Serie %d" % _best_combo
			overlay_score.visible = true
			overlay_fill.texture = FILL_CHEER if _end_time_up else FILL_SAD
			overlay_highscore.text = "Neuer Bestwert!" if _new_best else "Bestwert: %d" % highscore
			var medal_row := GameKit.make_medal_row(medal)
			if medal_row != null:
				vbox.add_child(medal_row)
				vbox.move_child(medal_row, overlay_highscore.get_index())
			var result_text := "Zeit um! Du hast %d Punkte gefangen." % _score if _end_time_up else "Vorbei! Du hast %d Punkte gefangen." % _score
			if _best_combo >= 2:
				result_text += " Deine beste Serie war %d." % _best_combo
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
			overlay_title.text = "Fill Catcher"
			var use_tilt := _tilt_supported and _tilt_active
			if coins > 0:
				if use_tilt:
					overlay_message.text = "Ziehe Fill, nutze die Pfeile oder neige dein Gerät nach links und rechts. Fange Zitronen, Sterne, Münzen und Uhren für Extrazeit (seltene Uhr: +10 s) und weiche den Bomben aus! 30 Sekunden oder 3 Leben."
				else:
					overlay_message.text = "Ziehe Fill mit dem Finger nach links und rechts. Fange Zitronen, Sterne, Münzen und Uhren für Extrazeit (seltene Uhr: +10 s) und weiche den Bomben aus! 30 Sekunden oder 3 Leben."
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
						["Gerät neigen", "Uhr gibt Extrazeit", "Bomben meiden"],
						"Neige dein Gerät nach links und rechts, um Fill zu bewegen. Du kannst Fill auch mit dem Finger ziehen oder die Pfeile nutzen. Fange Zitronen, Sterne, Münzen und Uhren für mehr Zeit – die seltene Uhr gibt +10 Sekunden – und weiche den Bomben aus. Eine Münze pro Versuch.",
						overlay_highscore,
						"catcher"
					)
				else:
					GameKit.add_tutorial(
						vbox,
						"drag",
						["Finger ziehen", "Uhr gibt Extrazeit", "Bomben meiden"],
						"Ziehe Fill mit dem Finger nach links und rechts. Fange Zitronen, Sterne, Münzen und Uhren für mehr Zeit – die seltene Uhr gibt +10 Sekunden – und weiche den Bomben aus. Du hast 30 Sekunden oder drei Leben. Eine Münze pro Versuch.",
						overlay_highscore,
						"catcher"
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


func _update_hud() -> void:
	time_label.text = "Zeit: %d" % int(ceil(_time_left))
	score_label.text = "Punkte: %d" % _score
	lives_label.text = "Leben: %d" % _lives
	if _time_bar != null:
		_time_bar.value = _time_left
		if _time_fill_style != null:
			_time_fill_style.bg_color = Color("#E54B5F") if _time_left <= 10.0 else Color("#F6B74B")
	for index in _hearts.size():
		_hearts[index].filled = index < _lives
		_hearts[index].queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.pressed and not key.echo and (key.keycode == KEY_ESCAPE or key.keycode == KEY_P):
			if _state == State.PLAYING:
				_pause_game()
				get_viewport().set_input_as_handled()
			return
	if _state != State.PLAYING:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		_pointer_target = touch.position.x - game_area.position.x if touch.pressed else -1.0
	elif event is InputEventScreenDrag:
		_pointer_target = (event as InputEventScreenDrag).position.x - game_area.position.x
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			_pointer_target = mouse.position.x - game_area.position.x if mouse.pressed else -1.0
	elif event is InputEventMouseMotion:
		var motion := event as InputEventMouseMotion
		if (motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_pointer_target = motion.position.x - game_area.position.x


## Größe der Spielfläche (GameArea): höchstens PLAY_WIDTH breit, volle Höhe.
func _view_size() -> Vector2:
	var view := game_area.size if game_area != null else size
	if view.x <= 1.0 or view.y <= 1.0:
		view = get_viewport_rect().size
		view.x = minf(view.x, PLAY_WIDTH)
	return view


## Spielfläche mittig, Theke über die ganze Breite.
func _layout_play_area() -> void:
	var full := size
	if full.x <= 1.0 or full.y <= 1.0:
		full = get_viewport_rect().size
	var width := minf(full.x, PLAY_WIDTH)
	game_area.set_anchors_preset(Control.PRESET_TOP_LEFT)
	game_area.position = Vector2((full.x - width) * 0.5, 0.0)
	game_area.size = Vector2(width, full.y)
	counter.position = Vector2(0.0, full.y - COUNTER_HEIGHT)
	counter.size = Vector2(full.x, COUNTER_HEIGHT)


## Ein Tag pro Runde: Morgen beim Start, Nacht, wenn die Zeit abläuft.
## Gesammelte Uhren schieben den Abend etwas hinaus.
func _update_daylight() -> void:
	var total := _elapsed + _time_left
	var progress := clampf(_elapsed / total, 0.0, 1.0) if total > 0.0 else 0.0
	sky.day = progress * ROUND_DAY
	counter.modulate = sky.decor_tint().lerp(Color.WHITE, 0.3)


func _on_touch_left(pressed: bool) -> void:
	_touch_left = pressed


func _on_touch_right(pressed: bool) -> void:
	_touch_right = pressed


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
	var safe := GameKit.safe_insets(size)
	if safe == Vector4.ZERO:
		return
	back_button.position += Vector2(safe.x, safe.y)
	pause_button.position += Vector2(safe.x, safe.y)
	stats_row.offset_top += safe.y
	stats_row.offset_bottom += safe.y
	coin_pill.offset_left -= safe.z
	coin_pill.offset_right -= safe.z
	coin_pill.offset_top += safe.y
	coin_pill.offset_bottom += safe.y
	hint_label.offset_top += safe.y
	hint_label.offset_bottom += safe.y
	if _combo_label != null:
		_combo_label.offset_top += safe.y
		_combo_label.offset_bottom += safe.y
	if _time_bar != null:
		_time_bar.offset_top += safe.y
		_time_bar.offset_bottom += safe.y
	left_button.offset_left += safe.x
	left_button.offset_right += safe.x
	left_button.offset_top -= safe.w
	left_button.offset_bottom -= safe.w
	right_button.offset_left -= safe.z
	right_button.offset_right -= safe.z
	right_button.offset_top -= safe.w
	right_button.offset_bottom -= safe.w


## Same screen-relative gravity mapping as Lemon Jump. Godot remaps the
## Android sensor axes to the screen, so gravity.x is left/right in landscape.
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
	if is_instance_valid(overlay) and overlay.visible:
		_configure_overlay_content(_overlay_mode)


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


func _begin_play() -> void:
	if _state != State.COUNTDOWN:
		return
	_state = State.PLAYING
	_start_tilt_calibration()
	if _tilt_supported and _tilt_active:
		GameKit.show_touch_hint($HUD, "Neige dein Gerät oder ziehe Fill!", "tilt", 230.0, "catcher")
	else:
		GameKit.show_touch_hint($HUD, "Ziehe Fill mit dem Finger!", "drag", 230.0, "catcher")


func _multiplier() -> int:
	return 1 + mini(int(float(_combo) / 6.0), 4)


func _update_combo(delta: float) -> void:
	if _fever_cooldown > 0.0:
		_fever_cooldown = maxf(0.0, _fever_cooldown - delta)
	if _fever_left > 0.0:
		_fever_left = maxf(0.0, _fever_left - delta)
		if _fever_left <= 0.0:
			_end_fever()
	if _combo > 0:
		_combo_timer = maxf(0.0, _combo_timer - delta)
		if _combo_timer <= 0.0:
			_reset_combo()
	_update_combo_label()


func _reset_combo() -> void:
	_combo = 0
	_combo_timer = 0.0
	_update_combo_label()


func _start_fever() -> void:
	_fever_left = 6.0
	_fever_cooldown = 8.0
	SFXManager.play("mg_fever")
	GameFx.flash(self, Color(1.0, 0.85, 0.2, 0.25), 0.3)
	GameFx.burst(game_area, player.position + player.size * 0.5, FillTheme.YELLOW, 20, 260.0, 5.0)
	var tween := create_tween()
	tween.tween_property(_fever_tint, "color:a", 0.12, 0.2)
	_update_combo_label()


func _end_fever() -> void:
	_fever_left = 0.0
	if _fever_tint != null:
		var tween := create_tween()
		tween.tween_property(_fever_tint, "color:a", 0.0, 0.3)
	_update_combo_label()


func _update_combo_label() -> void:
	if _combo_label == null:
		return
	if _fever_left > 0.0:
		_combo_label.text = "FIEBER! ×2"
		_combo_label.modulate = Color("#FFB300")
		_combo_label.visible = true
	elif _combo >= 2:
		_combo_label.text = "Serie %d · ×%d" % [_combo, _multiplier()]
		_combo_label.modulate = FillTheme.YELLOW
		_combo_label.visible = true
	else:
		_combo_label.visible = false


func _create_combo_label() -> void:
	_combo_label = Label.new()
	_combo_label.visible = false
	_combo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_label.anchor_left = 0.5
	_combo_label.anchor_right = 0.5
	_combo_label.offset_left = -220.0
	_combo_label.offset_right = 220.0
	_combo_label.offset_top = 118.0
	_combo_label.offset_bottom = 154.0
	FillTheme.style_title(_combo_label, 24, FillTheme.YELLOW)
	_combo_label.add_theme_constant_override("outline_size", 8)
	_combo_label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	$HUD.add_child(_combo_label)


func _create_fever_tint() -> void:
	_fever_tint = ColorRect.new()
	_fever_tint.color = Color(1.0, 0.8, 0.2, 0.0)
	_fever_tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game_area.add_child(_fever_tint)
	_fever_tint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _create_player_shadow() -> void:
	var points := PackedVector2Array()
	for index in 24:
		var angle := TAU * float(index) / 24.0
		points.append(Vector2(cos(angle) * 44.0, sin(angle) * 10.0))
	_player_shadow = Polygon2D.new()
	_player_shadow.name = "PlayerShadow"
	_player_shadow.polygon = points
	_player_shadow.color = Color(0.16, 0.08, 0.04, 0.18)
	_player_shadow.z_index = -1
	game_area.add_child(_player_shadow)
	game_area.move_child(_player_shadow, 0)


func _create_time_bar() -> void:
	_time_bar = ProgressBar.new()
	_time_bar.name = "TimeBar"
	_time_bar.show_percentage = false
	_time_bar.max_value = GAME_DURATION
	_time_bar.value = GAME_DURATION
	_time_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_time_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_time_bar.offset_left = 22.0
	_time_bar.offset_right = -22.0
	_time_bar.offset_top = 6.0
	_time_bar.offset_bottom = 12.0
	_time_bar.add_theme_stylebox_override("background", FillTheme.rounded_style(Color(1, 1, 1, 0.45), 4, 0, 0))
	_time_fill_style = FillTheme.rounded_style(Color("#F6B74B"), 4, 0, 0)
	_time_bar.add_theme_stylebox_override("fill", _time_fill_style)
	$HUD.add_child(_time_bar)


func _create_hearts() -> void:
	lives_label.visible = false
	var row := HBoxContainer.new()
	row.name = "HeartRow"
	row.add_theme_constant_override("separation", 3)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	var caption := Label.new()
	caption.text = "Leben"
	FillTheme.style_label(caption, 15, FillTheme.ERROR, true)
	row.add_child(caption)
	for _index in MAX_LIVES:
		var heart := HeartArt.new()
		heart.custom_minimum_size = Vector2(18, 18)
		heart.filled = true
		row.add_child(heart)
		_hearts.append(heart)
	lives_pill.add_child(row)
