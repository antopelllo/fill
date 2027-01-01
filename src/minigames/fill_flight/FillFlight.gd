extends Control

enum State { MENU, COUNTDOWN, PLAYING, GAME_OVER }

const MAIN_SCENE := "res://main.tscn"
const HUB_SCENE := "res://src/core_ui/MinigameHubScreen.tscn"
const HIGHSCORE_ID := "fill_flight"
const FILL_TEXTURE := preload("res://assets/mascot/fill_wave.png")
const FILL_SAD := preload("res://assets/mascot/fill_sad.png")
const CLOUD_1 := preload("res://assets/ui/minigames/sprites/cloud_1.png")
const CLOUD_2 := preload("res://assets/ui/minigames/sprites/cloud_2.png")
## Höhe des Bodens über dem unteren Rand; hier prallt Fill auf.
const GROUND_HEIGHT := 74.0
## Punkte pro Tag: alle 10 Punkte eine neue Tageszeit, nach der Nacht wieder Morgen.
const POINTS_PER_DAY := 40.0
## Das Karopapier wandert langsamer als die Röhren (wirkt weiter weg).
const PAPER_PARALLAX := 0.35

var _state := State.MENU
var _overlay_mode := "start"
var _score := 0
var _last_flap_ms := -1000
var _pause_layer: Control
var _new_best := false
var _cloud_nodes: Array[TextureRect] = []
var _cloud_speeds: Array[float] = []

@onready var player: PlayerFill = $Player
@onready var spawner: FlightObstacleSpawner = $Pipes
@onready var clouds: Control = $Clouds
@onready var sky: PaperSky = $Background
@onready var ground: PaperGround = $Ground
@onready var decor: Control = $FlightDecor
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
	MusicManager.play_track("flight")
	theme = FillTheme.get_theme()
	FillTheme.apply_button_skin(back_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 27)
	GameKit.add_home_icon(back_button)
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
	_layout_ground()
	resized.connect(_layout_ground)
	_setup_clouds()
	spawner.scored.connect(_on_scored)
	spawner.bonus_collected.connect(_on_bonus_collected)
	overlay.z_index = 100
	GameCard.dress_overlay(overlay, Color("#6FC3DF"), 3)
	_pause_layer = GameFx.build_pause_overlay(self, _resume_game, _on_menu_pressed)
	var pause_button := GameFx.build_pause_button($HUD, _pause_game)
	player.reset(_player_start(), _ground_top() - 36.0)
	_apply_safe_area(pause_button)
	_on_coins_changed(CoinManager.get_coins())
	overlay_fill.texture = FILL_TEXTURE
	if not SaveManager.is_minigames_enabled():
		_show_overlay("disabled")
	else:
		_show_overlay("start")


func _process(delta: float) -> void:
	_update_clouds(delta)
	_update_daylight()
	if _state != State.PLAYING:
		return
	var speed := spawner.current_speed()
	ground.set_scroll(ground.scroll + speed * delta)
	sky.scroll.x += speed * PAPER_PARALLAX * delta
	var floor_hit := player.update_player(delta)
	var pipe_hit := spawner.update_game(delta, player.get_collision_rect())
	if floor_hit or pipe_hit:
		_die()


## Boden an die Unterkante legen; Grashalme ragen `surface` Pixel darüber.
func _layout_ground() -> void:
	if ground == null:
		return
	var top := _ground_top() - ground.surface
	ground.position = Vector2(0.0, top)
	ground.size = Vector2(size.x, size.y - top)


## Tageszeit nach Punkten; Wolken, Ballon und Boden werden mitgetönt.
func _update_daylight() -> void:
	sky.day = float(_score) / POINTS_PER_DAY
	var tint := sky.decor_tint()
	clouds.modulate = tint
	decor.modulate = tint
	ground.modulate = tint.lerp(Color.WHITE, 0.25)


func _setup_clouds() -> void:
	if clouds == null or not _cloud_nodes.is_empty():
		return
	var view := size
	if view.x < 40.0 or view.y < 40.0:
		view = Vector2(1280.0, 720.0)
	var specs := [
		{"texture": CLOUD_1, "pos": Vector2(0.40, 0.29), "size": Vector2(150, 82), "speed": 9.0, "alpha": 0.84},
		{"texture": CLOUD_2, "pos": Vector2(0.62, 0.14), "size": Vector2(200, 112), "speed": 6.5, "alpha": 0.8},
	]
	for spec in specs:
		var cloud := TextureRect.new()
		cloud.name = "DriftCloud%d" % _cloud_nodes.size()
		cloud.texture = spec["texture"] as Texture2D
		cloud.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cloud.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cloud.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		cloud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cloud.size = spec["size"] as Vector2
		var at: Vector2 = spec["pos"] as Vector2
		cloud.position = Vector2(view.x * at.x, view.y * at.y)
		cloud.modulate = Color(1.0, 1.0, 1.0, float(spec["alpha"]))
		clouds.add_child(cloud)
		_cloud_nodes.append(cloud)
		_cloud_speeds.append(float(spec["speed"]))


func _update_clouds(delta: float) -> void:
	if clouds == null:
		return
	var view_width := size.x
	if view_width < 40.0:
		view_width = 1280.0
	for index in _cloud_nodes.size():
		var cloud := _cloud_nodes[index]
		if not is_instance_valid(cloud):
			continue
		cloud.position.x -= _cloud_speeds[index] * delta
		if cloud.position.x + cloud.size.x < -24.0:
			cloud.position.x = view_width + 24.0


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
	_layout_ground()
	sky.snap_to(0.0)
	_last_flap_ms = 0
	GameFx.countdown(self, _begin_play)


func _begin_play() -> void:
	if _state != State.COUNTDOWN:
		return
	_state = State.PLAYING
	GameKit.show_touch_hint($HUD, "Tippe immer wieder!", "tap", 128.0, "flight")


func _die() -> void:
	if _state != State.PLAYING:
		return
	_state = State.GAME_OVER
	spawner.stop()
	player.stop_fx()
	var previous := SaveManager.get_highscore(HIGHSCORE_ID)
	_new_best = _score > previous
	SFXManager.play("mg_hit")
	GameFx.shake($Pipes, 10.0, 0.3)
	GameFx.flash($HUD, Color(1.0, 0.2, 0.2, 0.35), 0.3)
	GameFx.burst(self, player.position, Color("#FF6B6B"), 22, 280.0, 5.0)
	SaveManager.submit_highscore(HIGHSCORE_ID, _score)
	_show_overlay("game_over")


func _on_scored(points: int) -> void:
	_score = points
	score_label.text = str(points)
	GameFx.pulse(score_label, Vector2(1.1, 1.1), 0.1)
	SFXManager.play("mg_pipe")


func _on_bonus_collected(at_position: Vector2) -> void:
	SFXManager.play("mg_lemon")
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
					overlay_highscore,
					"flight"
				)
	_fill_primary_style()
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
	score_label.offset_top += safe.y
	score_label.offset_bottom += safe.y
	coin_pill.offset_left -= safe.z
	coin_pill.offset_right -= safe.z
	coin_pill.offset_top += safe.y
	coin_pill.offset_bottom += safe.y


func _on_coins_changed(coins: int) -> void:
	coin_label.text = str(coins)
	coin_pill.visible = SaveManager.is_minigames_enabled()
	if overlay.visible:
		_configure_overlay_content(_overlay_mode)


func _player_start() -> Vector2:
	# Bei höheren Bildschirmen (4:3) liegt der Zusatzplatz oben im Himmel;
	# Röhren, Boden und Fill bleiben wie auf 16:9 zueinander.
	return Vector2(size.x * 0.24, _extra_height() + 324.0)


func _ground_top() -> float:
	return size.y - GROUND_HEIGHT


func _extra_height() -> float:
	return maxf(0.0, size.y - 720.0)
