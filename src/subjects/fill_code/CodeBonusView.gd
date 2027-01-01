class_name CodeBonusView
extends Control

## Feier-Bildschirm für den Münz-Bonus: 10 perfekte Level (im ersten Versuch mit
## 3 Sternen) bringen 3 Münzen. Fill jubelt, zehn goldene Sterne fliegen in eine
## Reihe, drei Münzen springen in die Münz-Anzeige.

signal continue_requested

const FILL_CHEER := preload("res://assets/mascot/hd/fill_cheer.png")
const COIN_ICON := preload("res://assets/ui/icon_coin.png")
const STAR_COUNT := 10

var _coins := 3
var _motion := true
var _title: Label
var _message: Label
var _button: Button
var _stars_row: Control
var _stars: Array[Control] = []
var _coin_nodes: Array[TextureRect] = []
var _target_position := Vector2.ZERO
var _finished := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 140
	visible = false


## `coins`: wie viele Münzen es gibt. `coin_target`: globale Position der Münz-Anzeige.
func show_bonus(coins: int, perfect_total: int, coin_target: Vector2, motion: bool) -> void:
	_coins = coins
	_motion = motion
	_finished = false
	_target_position = coin_target
	for child in get_children():
		child.queue_free()
	_stars.clear()
	_coin_nodes.clear()
	var dim := ColorRect.new()
	dim.color = Color(0.17, 0.12, 0.07, 0.55)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(720, 0)
	card.add_theme_stylebox_override("panel", CodeProgramBar.paper_style(34, 28, 22, Color("#FFFBEF")))
	CodeStyle.tape(card, CodeStyle.TAPE_YELLOW, 41)
	center.add_child(card)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 10)
	card.add_child(box)
	var fill := TextureRect.new()
	fill.texture = FILL_CHEER
	fill.custom_minimum_size = Vector2(200, 200)
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fill.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(fill)
	_title = Label.new()
	_title.text = "%d perfekte Level!" % perfect_total
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_title, 38, FillTheme.TEAL_DEEP)
	box.add_child(_title)
	_stars_row = Control.new()
	_stars_row.custom_minimum_size = Vector2(0, 54)
	_stars_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_stars_row)
	_message = Label.new()
	_message.text = "Du bekommst %d Münzen!" % coins
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	FillTheme.style_title(_message, 28, Color("#B87800"))
	box.add_child(_message)
	_button = Button.new()
	_button.text = "Weiter"
	_button.custom_minimum_size = Vector2(260, 62)
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.focus_mode = Control.FOCUS_ALL
	_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_button.disabled = true
	CodeStyle.button(_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(_button, 24, FillTheme.WHITE)
	_button.pressed.connect(_on_continue_pressed)
	box.add_child(_button)
	visible = true
	SFXManager.play_code("code_bonus", "success")
	_speak("%d perfekte Level! Du bekommst %d Münzen!" % [perfect_total, coins])
	await get_tree().process_frame
	await _play_sequence()


func is_finished() -> bool:
	return _finished


func _speak(text: String) -> void:
	if SaveManager.is_tts_autoplay():
		TTSManager.speak(text, "de")


func _wait(seconds: float) -> void:
	if is_inside_tree():
		await get_tree().create_timer(seconds if _motion else minf(seconds, 0.2)).timeout


func _play_sequence() -> void:
	# Zehn Sterne erscheinen nacheinander in einer Reihe.
	var row_width := _stars_row.size.x if _stars_row.size.x > 100.0 else 600.0
	for index in STAR_COUNT:
		if not is_inside_tree():
			return
		var star := _make_star()
		_stars_row.add_child(star)
		_stars.append(star)
		var target := Vector2(row_width * (float(index) + 0.5) / float(STAR_COUNT) - 21.0, 6.0)
		if _motion:
			star.position = Vector2(row_width * 0.5 - 21.0, 120.0)
			star.scale = Vector2(0.2, 0.2)
			star.pivot_offset = Vector2(21, 21)
			var tween := create_tween().set_parallel(true)
			tween.tween_property(star, "position", target, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tween.tween_property(star, "scale", Vector2.ONE, 0.28)
			SFXManager.play("point", -10.0 + index * 0.6)
			await _wait(0.1)
		else:
			star.position = target
	await _wait(0.4)
	# Drei Münzen springen zur Münz-Anzeige.
	for index in _coins:
		if not is_inside_tree():
			return
		var coin := TextureRect.new()
		coin.texture = COIN_ICON
		coin.custom_minimum_size = Vector2(56, 56)
		coin.size = Vector2(56, 56)
		coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
		coin.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(coin)
		var start := size * 0.5 + Vector2((index - (_coins - 1) * 0.5) * 70.0, 30.0) - coin.size * 0.5
		coin.position = start
		_coin_nodes.append(coin)
		if _motion:
			var tween := create_tween()
			tween.tween_property(coin, "position", start + Vector2(0, -60), 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tween.tween_property(coin, "position", _target_position - coin.size * 0.5, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tween.parallel().tween_property(coin, "scale", Vector2(0.5, 0.5), 0.5)
			SFXManager.play_coin()
			await _wait(0.3)
		else:
			coin.position = start
	await _wait(0.7)
	_finished = true
	_button.disabled = false
	_button.grab_focus()


func _make_star() -> Control:
	var star := CodeStarRow.new()
	star.total = 1
	star.filled = 1
	star.custom_minimum_size = Vector2(42, 42)
	star.size = Vector2(42, 42)
	return star


func _on_continue_pressed() -> void:
	if not _finished:
		return
	SFXManager.play_click()
	visible = false
	continue_requested.emit()
