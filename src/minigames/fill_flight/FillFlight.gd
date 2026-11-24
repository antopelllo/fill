extends Control

enum State { MENU, COUNTDOWN, PLAYING, GAME_OVER }

const MAIN_SCENE := "res://main.tscn"
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const HIGHSCORE_ID := "fill_flight"
const FILL_TEXTURE := preload("res://assets/mascot/fill_wave.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")

var _state := State.MENU
var _overlay_mode := "start"
var _score := 0
var _last_flap_ms := -1000
var _clouds: Array[CloudPuff] = []
var _pause_layer: Control
var _trail: CPUParticles2D
var _new_best := false

@onready var player: PlayerFill = $Player
@onready var spawner: FlightObstacleSpawner = $Pipes
@onready var clouds: Control = $Clouds
@onready var score_label: Label = $HUD/ScoreLabel
@onready var coin_pill: PanelContainer = $HUD/CoinPill
@onready var coin_label: Label = $HUD/CoinPill/CoinRow/CoinLabel
@onready var back_button: Button = $HUD/BackButton
@onready var overlay: Control = $Overlay
@onready var overlay_title: Label = $Overlay/Center/Card/VBox/Title
@onready var overlay_fill: TextureRect = $Overlay/Center/Card/VBox/FillImage
@onready var overlay_message: Label = $Overlay/Center/Card/VBox/Message
@onready var overlay_score: Label = $Overlay/Center/Card/VBox/Score
@onready var overlay_highscore: Label = $Overlay/Center/Card/VBox/Highscore
@onready var primary_button: Button = $Overlay/Center/Card/VBox/Buttons/PrimaryButton
@onready var menu_button: Button = $Overlay/Center/Card/VBox/Buttons/MenuButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	back_button.add_theme_font_override("font", FillTheme.bold_font())
	back_button.add_theme_font_size_override("font_size", 28)
	FillTheme.style_title(score_label, 52, FillTheme.WHITE)
	score_label.add_theme_constant_override("outline_size", 12)
	score_label.add_theme_color_override("font_outline_color", FillTheme.TEAL_DEEP)
	FillTheme.style_title(overlay_title, 34, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_message, 18, FillTheme.INK, false)
	FillTheme.style_title(overlay_score, 30, FillTheme.TEAL_DEEP)
	FillTheme.style_label(overlay_highscore, 17, FillTheme.MUTED, false)
	back_button.pressed.connect(_on_back_pressed)
	primary_button.pressed.connect(_on_primary_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	CoinManager.coins_changed.connect(_on_coins_changed)
	spawner.setup(size, _ground_top())
	spawner.scored.connect(_on_scored)
	spawner.bonus_collected.connect(_on_bonus_collected)
	overlay.z_index = 100
	_pause_layer = GameFx.build_pause_overlay(self, _resume_game, _on_menu_pressed)
	var pause_button := GameFx.build_pause_button($HUD, _pause_game)
	_setup_trail()
	_create_backdrop()
	player.reset(_player_start(), _ground_top() - 36.0)
	_create_clouds()
	_apply_safe_area(pause_button)
	_on_coins_changed(CoinManager.get_coins())
	overlay_fill.texture = FILL_TEXTURE
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
	else:
		_show_overlay("start")


func _process(delta: float) -> void:
	_update_clouds(delta)
	if _state != State.PLAYING:
		return
	var floor_hit := player.update_player(delta)
	var pipe_hit := spawner.update_game(delta, player.get_collision_rect())
	if floor_hit or pipe_hit:
		_die()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var pause_key := event as InputEventKey
		if pause_key.pressed and not pause_key.echo and (pause_key.keycode == KEY_ESCAPE or pause_key.keycode == KEY_P):
			if _state == State.PLAYING:
				_pause_game()
				get_viewport().set_input_as_handled()
				return
	if _state != State.PLAYING:
		return
	var pressed := false
	if event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		pressed = mouse.button_index == MOUSE_BUTTON_LEFT and mouse.pressed
	elif event is InputEventKey:
		var key := event as InputEventKey
		pressed = key.pressed and not key.echo and (key.keycode == KEY_SPACE or key.keycode == KEY_UP)
	if not pressed:
		return
	var now := Time.get_ticks_msec()
	if now - _last_flap_ms < 80:
		return
	_last_flap_ms = now
	player.flap()
	GameFx.burst(self, player.position + Vector2(0.0, 20.0), Color(1, 1, 1, 0.8), 5, 110.0, 2.5)
	get_viewport().set_input_as_handled()


func _start_game() -> void:
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
		return
	if not CoinManager.spend_coins(1):
		_show_overlay("start")
		return
	SFXManager.play_click()
	get_tree().paused = false
	if _pause_layer != null:
		_pause_layer.visible = false
	_state = State.COUNTDOWN
	_score = 0
	_new_best = false
	score_label.text = "0"
	overlay.visible = false
	player.reset(_player_start(), _ground_top() - 36.0)
	spawner.setup(size, _ground_top())
	spawner.reset()
	_last_flap_ms = 0
	_trail.emitting = false
	GameFx.countdown(self, _begin_play)


func _begin_play() -> void:
	if _state != State.COUNTDOWN:
		return
	_state = State.PLAYING
	_trail.emitting = true
	SFXManager.play("pop")
	GameKit.show_touch_hint($HUD, "Tippe immer wieder!", "tap", 128.0)


func _die() -> void:
	if _state != State.PLAYING:
		return
	_state = State.GAME_OVER
	spawner.stop()
	_trail.emitting = false
	var previous := SaveManager.get_highscore(HIGHSCORE_ID)
	_new_best = _score > previous
	SFXManager.play("hit")
	GameFx.shake($Pipes, 10.0, 0.3)
	GameFx.shake($Ground, 10.0, 0.3)
	GameFx.shake($Grass, 10.0, 0.3)
	GameFx.shake($Clouds, 6.0, 0.3)
	GameFx.flash($HUD, Color(1.0, 0.2, 0.2, 0.35), 0.3)
	GameFx.burst(self, player.position, Color("#FF6B6B"), 22, 280.0, 5.0)
	SaveManager.submit_highscore(HIGHSCORE_ID, _score)
	_show_overlay("game_over")


func _on_scored(points: int) -> void:
	_score = points
	score_label.text = str(points)
	GameFx.pulse(score_label, Vector2(1.1, 1.1), 0.1)
	SFXManager.play("point")


func _on_bonus_collected(at_position: Vector2) -> void:
	SFXManager.play("coin")
	GameFx.burst(self, at_position, FillTheme.YELLOW, 10, 170.0, 4.0)
	GameFx.floating_text($HUD, at_position, "+1", FillTheme.YELLOW, 24)
	GameFx.pulse(score_label, Vector2(1.12, 1.12), 0.12)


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
	overlay_fill.texture = FILL_TEXTURE
	overlay_highscore.text = "Bestwert: %d" % highscore
	overlay_highscore.visible = true
	overlay_score.visible = false
	primary_button.visible = true
	primary_button.disabled = false
	match mode:
		"game_over":
			var medal := GameFx.medal_for(_score, 5, 15, 30)
			overlay_title.text = "Vorbei!"
			overlay_fill.texture = FILL_SAD
			overlay_message.text = "Dein Ergebnis" if medal.is_empty() else "Dein Ergebnis · %s" % medal
			overlay_score.text = "Punkte: %d" % _score
			overlay_score.visible = true
			overlay_highscore.text = "Neuer Bestwert!" if _new_best else "Bestwert: %d" % highscore
			var medal_row := GameKit.make_medal_row(medal)
			if medal_row != null:
				vbox.add_child(medal_row)
				vbox.move_child(medal_row, overlay_highscore.get_index())
			var result_text := "Vorbei! Du hast %d Punkte." % _score
			if _new_best:
				result_text += " Das ist ein neuer Bestwert!"
			elif highscore > 0:
				result_text += " Dein Bestwert ist %d Punkte." % highscore
			if coins > 0:
				primary_button.text = "Nochmal (eine Münze)"
				result_text += " Nochmal spielen kostet eine Münze."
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
			primary_button.visible = false
		_:
			overlay_title.text = "Fill Flight"
			if coins > 0:
				overlay_message.text = "Tippe immer wieder auf den Bildschirm, damit Fill fliegt. Weiche den Röhren aus und sammle Zitronen."
				primary_button.text = "Spielen (eine Münze)"
			else:
				overlay_message.text = "Du brauchst eine Münze für einen Versuch. Verdiene sie in einer Lektion."
				primary_button.text = "Eine Münze nötig"
				primary_button.disabled = true
			if coins > 0:
				GameKit.add_tutorial(
					vbox,
					"tap",
					["Tippe immer wieder", "Lücke suchen", "Zitronen sammeln"],
					"Tippe immer wieder auf den Bildschirm, damit Fill fliegt. Weiche den Röhren aus und sammle Zitronen. Eine Münze pro Versuch.",
					overlay_highscore
				)
	_fill_primary_style()
	FillTheme.apply_button_skin(menu_button, Color("#E4E9EC"), FillTheme.INK, 22)
	FillTheme.style_button_text(menu_button, 20, FillTheme.INK)


func _clear_overlay_extras() -> void:
	var vbox := overlay.get_node_or_null("Center/Card/VBox")
	if vbox == null:
		return
	for child in vbox.get_children():
		if child.name in ["Tutorial", "MedalRow", "ResultSpeakerRow"]:
			vbox.remove_child(child)
			child.queue_free()


func _fill_primary_style() -> void:
	var background := FillTheme.YELLOW if not primary_button.disabled else Color("#E4E9EC")
	var text_color := FillTheme.TEAL_DEEP if not primary_button.disabled else FillTheme.MUTED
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
	get_tree().change_scene_to_file(MAIN_SCENE)


func _on_back_pressed() -> void:
	SFXManager.play_click()
	GameKit.stop_voice()
	get_tree().paused = false
	get_tree().change_scene_to_file(HUB_SCENE)


func _pause_game() -> void:
	if _state != State.PLAYING:
		return
	get_tree().paused = true
	_pause_layer.visible = true


func _resume_game() -> void:
	get_tree().paused = false
	if _pause_layer != null:
		_pause_layer.visible = false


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
	GameKit.stop_voice()
	if get_tree() != null:
		get_tree().paused = false


func _apply_safe_area(pause_button: Button) -> void:
	var safe := GameKit.safe_insets(size)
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


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	if overlay.visible:
		_configure_overlay_content(_overlay_mode)


func _create_clouds() -> void:
	for index in 6:
		var cloud := CloudPuff.new()
		cloud.tint = Color(1, 1, 1, 0.7)
		var height := randf_range(42.0, 68.0)
		cloud.custom_minimum_size = Vector2(randf_range(120.0, 220.0), height)
		cloud.size = cloud.custom_minimum_size
		cloud.position = Vector2(randf_range(-100.0, size.x), randf_range(80.0, 420.0))
		clouds.add_child(cloud)
		_clouds.append(cloud)


func _update_clouds(delta: float) -> void:
	for index in _clouds.size():
		var cloud := _clouds[index]
		cloud.position.x -= (10.0 + float(index) * 2.0) * delta
		if cloud.position.x + cloud.size.x < 0.0:
			cloud.position.x = size.x + randf_range(40.0, 200.0)
			cloud.position.y = randf_range(80.0, 420.0)


func _player_start() -> Vector2:
	return Vector2(size.x * 0.24, size.y * 0.45)


func _ground_top() -> float:
	return size.y - 74.0


func _setup_trail() -> void:
	_trail = CPUParticles2D.new()
	_trail.texture = GameFx.dot_texture()
	_trail.amount = 20
	_trail.lifetime = 0.4
	_trail.emitting = false
	_trail.local_coords = false
	_trail.direction = Vector2(-1, 0.2)
	_trail.spread = 25.0
	_trail.gravity = Vector2(0, 60)
	_trail.initial_velocity_min = 30.0
	_trail.initial_velocity_max = 70.0
	_trail.scale_amount_min = 1.0
	_trail.scale_amount_max = 2.5
	_trail.color = Color(1.0, 0.9, 0.35, 0.55)
	_trail.position = Vector2(-22, 8)
	player.add_child(_trail)


func _create_backdrop() -> void:
	var sun := GameSun.new()
	sun.size = Vector2(150, 150)
	sun.position = Vector2(size.x - 395.0, 36.0)
	sun.modulate = Color(1, 1, 1, 0.9)
	$Background.add_child(sun)

	var decor := FlightDecor.new()
	decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	$Background.add_child(decor)

	var back := Polygon2D.new()
	back.color = Color("#9AD9CE")
	back.polygon = PackedVector2Array([
		Vector2(-20, 660), Vector2(-20, 560), Vector2(140, 500), Vector2(300, 565),
		Vector2(460, 495), Vector2(640, 570), Vector2(800, 500), Vector2(980, 565),
		Vector2(1140, 505), Vector2(1300, 555), Vector2(1300, 660)
	])
	add_child(back)
	move_child(back, 1)

	var front := Polygon2D.new()
	front.color = Color("#5FC9B8")
	front.polygon = PackedVector2Array([
		Vector2(-20, 660), Vector2(-20, 610), Vector2(170, 560), Vector2(340, 615),
		Vector2(520, 555), Vector2(700, 620), Vector2(880, 560), Vector2(1060, 615),
		Vector2(1230, 565), Vector2(1300, 605), Vector2(1300, 660)
	])
	add_child(front)
	move_child(front, 2)
