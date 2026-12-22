class_name CodeTutorial
extends Control

## Vorführung neuer Konzepte: Eine Hand zeigt Schritt für Schritt, wie es geht.
##
## Das Overlay dunkelt alles ab außer dem gerade wichtigen Bereich („Scheinwerfer“),
## bewegt die Hand dorthin, führt die Aktion wirklich aus (über Callables, die der
## Runner mitgibt) und zeigt Fills Erklärung. Am Ende bleibt nichts verändert: der
## Runner stellt Programm und Spielfeld wieder her.
##
## Ein Schritt ist ein Dictionary:
##   target: Control        – Bereich, der hervorgehoben wird (Pflicht)
##   from:   Control        – optional: Hand startet dort und „zieht“ zum Ziel
##   say:    String         – Erklärung in Fills Sprechblase
##   action: Callable       – optional: wird beim Ankommen der Hand ausgeführt (darf `await`)
##   hold:   float          – optional: Mindest-Wartezeit nach dem Schritt (Sekunden)
##
## Tempo: Standard ist „Selbst weiter“ – nach jedem Schritt wartet die Vorführung auf
## „Weiter“, damit auch langsame Leser Zeit haben. Mit „Automatisch: An“ geht es von
## selbst weiter (Wartezeit wächst mit der Textlänge). „Vorlesen“ liest den Satz
## jederzeit vor; ist die Vorlese-Automatik an, wird er zusätzlich von selbst gelesen.

signal finished(skipped: bool)

const HAND_TEXTURE := "res://assets/ui/code/hand_point.png"
const DIM_COLOR := Color(0.04, 0.10, 0.12, 0.62)
const SPOT_PAD := 10.0

var spot := Rect2():
	set(value):
		spot = value
		queue_redraw()

var _motion := true
var _cancelled := false
var _done := false
var _running := false
var _hand: Control
var _hand_texture: Texture2D
var _bubble: PanelContainer
var _say_label: Label
var _skip_button: Button
var _done_button: Button
var _next_button: Button
var _read_button: Button
var _auto_button: Button
var _next_pressed := false
var _status_label: Label
var _status_token := 0
var _bubble_rect := Rect2()


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 120
	visible = false
	_hand = Control.new()
	_hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hand.custom_minimum_size = Vector2(72, 72)
	_hand.size = Vector2(72, 72)
	_hand.draw.connect(_draw_hand)
	add_child(_hand)
	_bubble = PanelContainer.new()
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bubble.add_theme_stylebox_override("panel", CodeProgramBar.paper_style(24, 18, 12))
	add_child(_bubble)
	_say_label = Label.new()
	_say_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_say_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	FillTheme.style_title(_say_label, 22, FillTheme.INK)
	_bubble.add_child(_say_label)
	_skip_button = Button.new()
	_skip_button.text = "Überspringen"
	_skip_button.custom_minimum_size = Vector2(170, 50)
	_skip_button.focus_mode = Control.FOCUS_ALL
	_skip_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(_skip_button, FillTheme.WHITE, FillTheme.TEAL_DEEP, 18)
	FillTheme.style_button_text(_skip_button, 18, FillTheme.TEAL_DEEP)
	_skip_button.pressed.connect(_on_skip_pressed)
	add_child(_skip_button)
	_done_button = Button.new()
	_done_button.text = "Los geht's!"
	_done_button.custom_minimum_size = Vector2(240, 62)
	_done_button.focus_mode = Control.FOCUS_ALL
	_done_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_done_button.visible = false
	FillTheme.apply_button_skin(_done_button, FillTheme.SUCCESS, FillTheme.WHITE, 22)
	FillTheme.style_button_text(_done_button, 24, FillTheme.WHITE)
	_done_button.pressed.connect(_on_done_pressed)
	add_child(_done_button)
	_next_button = _make_button("Weiter", FillTheme.SUCCESS, FillTheme.WHITE, Vector2(170, 56), 22)
	_next_button.pressed.connect(_on_next_pressed)
	add_child(_next_button)
	_read_button = _make_button("Vorlesen", FillTheme.WHITE, FillTheme.TEAL_DEEP, Vector2(150, 56), 18)
	_read_button.pressed.connect(_on_read_pressed)
	add_child(_read_button)
	_auto_button = _make_button("", FillTheme.WHITE, FillTheme.TEAL_DEEP, Vector2(210, 56), 17)
	_auto_button.pressed.connect(_on_auto_pressed)
	add_child(_auto_button)
	_refresh_auto_button()
	_status_label = Label.new()
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_status_label.visible = false
	FillTheme.style_label(_status_label, 18, FillTheme.WHITE, true)
	_status_label.add_theme_stylebox_override("normal", FillTheme.rounded_style(Color(0.04, 0.15, 0.18, 0.88), 14, 14, 6))
	add_child(_status_label)
	TTSManager.speak_unavailable.connect(_on_tts_unavailable)
	TTSManager.speak_loading.connect(_on_tts_loading)
	TTSManager.speak_started.connect(_on_tts_started)
	TTSManager.speak_finished.connect(_on_tts_finished)
	if ResourceLoader.exists(HAND_TEXTURE):
		_hand_texture = load(HAND_TEXTURE) as Texture2D
		_hand.custom_minimum_size = Vector2(96, 96)
		_hand.size = Vector2(96, 96)


func _make_button(text: String, color: Color, text_color: Color, button_size: Vector2, font_size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = button_size
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(button, color, text_color, 18)
	FillTheme.style_button_text(button, font_size, text_color)
	return button


func is_running() -> bool:
	return _running


## Ist die Vorführung im Modus „Automatisch“?
func is_auto() -> bool:
	return SaveManager.is_code_tutorial_auto()


## „Weiter“ von außen drücken (Tests, Tastatur).
func advance() -> void:
	_next_pressed = true


## Platziert die Sprechblase (globales Rechteck, meist Fills Aufgaben-Blase).
func set_bubble_rect(global_rect: Rect2) -> void:
	_bubble_rect = global_rect


## Spielt die Schritte ab und meldet am Ende `finished`.
func play(steps: Array, motion: bool) -> void:
	if _running:
		return
	_running = true
	_motion = motion
	_cancelled = false
	_done = false
	visible = true
	_layout_fixed()
	_done_button.visible = false
	_set_step_controls(true)
	_refresh_auto_button()
	for step_value in steps:
		if _cancelled or not is_inside_tree():
			break
		await _run_step(step_value as Dictionary)
	if not _cancelled and is_inside_tree():
		spot = Rect2()
		_hand.visible = false
		_set_step_controls(false)
		_say_label.text = "Jetzt bist du dran!"
		_speak(_say_label.text)
		_done_button.visible = true
		_done_button.grab_focus()
		while not _done and not _cancelled and is_inside_tree():
			await get_tree().process_frame
	_running = false
	visible = false
	finished.emit(_cancelled)


func cancel() -> void:
	_cancelled = true
	_done = true


func _on_skip_pressed() -> void:
	cancel()


func _on_done_pressed() -> void:
	_done = true


func _on_next_pressed() -> void:
	_next_pressed = true


func _on_read_pressed() -> void:
	if _say_label.text.is_empty():
		return
	# Zweites Tippen beim Lesen beendet das Vorlesen.
	if TTSManager.is_speaking():
		TTSManager.stop()
		_show_status("Vorlesen beendet.", 1.5)
		return
	_show_status("Wird vorgelesen …", 4.0)
	TTSManager.speak(_say_label.text, "de")


func _show_status(text: String, seconds: float) -> void:
	if _status_label == null:
		return
	_status_token += 1
	var token := _status_token
	_status_label.text = text
	_status_label.visible = true
	_place_status()
	await get_tree().create_timer(seconds).timeout
	if token == _status_token and is_instance_valid(_status_label):
		_status_label.visible = false


func _place_status() -> void:
	var width := minf(size.x - 40.0, 700.0)
	_status_label.size = Vector2(width, 44.0)
	_status_label.position = Vector2((size.x - width) * 0.5, 78.0)


func _on_tts_unavailable(reason: String) -> void:
	if not visible:
		return
	match reason:
		"tts_disabled":
			_show_status("Vorlesen ist ausgeschaltet. Die Eltern können es in den Einstellungen einschalten.", 5.0)
		"web_speech_unsupported":
			_show_status("Dieser Browser kann nicht vorlesen.", 5.0)
		_:
			_show_status("Auf diesem Gerät gibt es keine Vorlese-Stimme.", 5.0)


func _on_tts_loading() -> void:
	if visible:
		_show_status("Die Stimme wird geladen …", 5.0)


func _on_tts_started(_text: String) -> void:
	if visible:
		_show_status("Wird vorgelesen …", 6.0)


func _on_tts_finished() -> void:
	if visible and _status_label != null and _status_label.text.begins_with("Wird vorgelesen"):
		_status_token += 1
		_status_label.visible = false


func _on_auto_pressed() -> void:
	SaveManager.set_code_tutorial_auto(not SaveManager.is_code_tutorial_auto())
	_refresh_auto_button()


func _refresh_auto_button() -> void:
	if _auto_button != null:
		_auto_button.text = "Automatisch: An" if SaveManager.is_code_tutorial_auto() else "Automatisch: Aus"


func _set_step_controls(shown: bool) -> void:
	for button in [_next_button, _read_button, _auto_button]:
		if button != null:
			button.visible = shown


func _layout_fixed() -> void:
	var overlay_size := size
	# Obere Reihe (der Rest der Oberfläche ist abgedunkelt): Vorlesen · Weiter · Überspringen · Automatisch
	var row: Array = [_read_button, _next_button, _skip_button, _auto_button]
	var gap := 8.0
	var row_width := gap * float(row.size() - 1)
	for button in row:
		row_width += (button as Button).custom_minimum_size.x
	var cursor_x := maxf(8.0, (overlay_size.x - row_width) * 0.5)
	for button in row:
		var control := button as Button
		control.size = control.custom_minimum_size
		control.position = Vector2(cursor_x, 10.0)
		cursor_x += control.size.x + gap
	_done_button.size = _done_button.custom_minimum_size
	_done_button.position = Vector2((overlay_size.x - _done_button.size.x) * 0.5, overlay_size.y - _done_button.size.y - 34.0)
	var bubble_local := Rect2(_bubble_rect.position - global_position, _bubble_rect.size)
	if bubble_local.size.x < 200.0:
		bubble_local = Rect2(Vector2(150, 88), Vector2(450, 120))
	# Die Blase passt sich dem Text an (nie höher als der Platz), egal wie groß das Sprechfeld des Runners gerade ist.
	_bubble.position = Vector2(clampf(bubble_local.position.x, 8.0, maxf(8.0, overlay_size.x - 300.0)), clampf(bubble_local.position.y, 80.0, 200.0))
	_bubble.custom_minimum_size = Vector2(clampf(bubble_local.size.x, 300.0, 520.0), 0)
	_bubble.size = Vector2(_bubble.custom_minimum_size.x, 0.0)


func _rect_of(control: Control) -> Rect2:
	var rect := control.get_global_rect()
	return Rect2(rect.position - global_position, rect.size)


func _wait(seconds: float) -> void:
	if not is_inside_tree():
		return
	await get_tree().create_timer(seconds if _motion else minf(seconds, 0.35)).timeout


func _speak(text: String) -> void:
	if SaveManager.is_tts_autoplay():
		TTSManager.speak(text, "de")


func _run_step(step: Dictionary) -> void:
	var target := _resolve(step.get("target"))
	if target == null or not target.is_visible_in_tree():
		return
	var say := str(step.get("say", ""))
	_next_pressed = false
	_say_label.text = say
	_speak(say)
	var target_rect := _rect_of(target).grow(SPOT_PAD)
	var origin := _resolve(step.get("from"))
	var hand_target := _rect_of(target).get_center()
	_hand.visible = true
	if origin != null and is_instance_valid(origin) and origin.is_visible_in_tree():
		var origin_rect := _rect_of(origin).grow(SPOT_PAD)
		await _move_spot(origin_rect)
		await _move_hand(_rect_of(origin).get_center() - _hand_tip())
		await _tap_effect()
		await _move_spot(origin_rect.merge(target_rect))
	else:
		await _move_spot(target_rect)
		if _hand.position == Vector2.ZERO:
			_hand.position = hand_target - _hand_tip() + Vector2(60, 70)
	if _cancelled or not is_inside_tree():
		return
	await _move_hand(hand_target - _hand_tip())
	if _cancelled or not is_inside_tree():
		return
	await _tap_effect()
	var action: Variant = step.get("action")
	if action is Callable and (action as Callable).is_valid():
		await (action as Callable).call()
	if _cancelled or not is_inside_tree():
		return
	await _wait_for_next(float(step.get("hold", 1.0)), say)


## Wartet nach einem Schritt: im Modus „Selbst weiter“ bis „Weiter“ gedrückt wird, im Modus
## „Automatisch“ so lange, wie man den Satz in Ruhe lesen kann (oder bis „Weiter“).
func _wait_for_next(hold: float, say: String) -> void:
	if not is_inside_tree():
		return
	if not SaveManager.is_code_tutorial_auto():
		while not _next_pressed and not _cancelled and is_inside_tree() and not SaveManager.is_code_tutorial_auto():
			await get_tree().process_frame
		_next_pressed = false
		return
	var seconds := maxf(hold, 0.9 + float(say.length()) * 0.045)
	if not _motion:
		seconds = minf(seconds, 0.35)
	var waited := 0.0
	while waited < seconds and not _next_pressed and not _cancelled and is_inside_tree():
		await get_tree().process_frame
		waited += get_process_delta_time()
	_next_pressed = false


## Ziele dürfen ein Control oder ein Callable sein, das erst beim Abspielen eines
## Schritts das Control liefert (etwa ein Block, der vorher erst angelegt wird).
func _resolve(value: Variant) -> Control:
	var control: Variant = value
	if value is Callable:
		if not (value as Callable).is_valid():
			return null
		control = (value as Callable).call()
	if control == null or not is_instance_valid(control):
		return null
	return control as Control


func _hand_tip() -> Vector2:
	if _hand_texture != null:
		return Vector2(0.47, 0.02) * _hand.size
	return Vector2(22, 8)


func _move_spot(target_rect: Rect2) -> void:
	if not _motion or not is_inside_tree():
		spot = target_rect
		await _wait(0.1)
		return
	var tween := create_tween()
	tween.tween_property(self, "spot", target_rect, 0.35).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _move_hand(target_position: Vector2) -> void:
	if not _motion or not is_inside_tree():
		_hand.position = target_position
		await _wait(0.1)
		return
	var tween := create_tween()
	tween.tween_property(_hand, "position", target_position, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await tween.finished


func _tap_effect() -> void:
	if not _motion or not is_inside_tree():
		await _wait(0.1)
		return
	_hand.pivot_offset = _hand_tip()
	var tween := create_tween()
	tween.tween_property(_hand, "scale", Vector2(0.82, 0.82), 0.12)
	tween.tween_property(_hand, "scale", Vector2.ONE, 0.16)
	await tween.finished


func _draw() -> void:
	var overlay := Rect2(Vector2.ZERO, size)
	if spot.size.x <= 1.0 or spot.size.y <= 1.0:
		draw_rect(overlay, DIM_COLOR)
		return
	var clipped := spot.intersection(overlay)
	draw_rect(Rect2(0, 0, overlay.size.x, clipped.position.y), DIM_COLOR)
	draw_rect(Rect2(0, clipped.end.y, overlay.size.x, overlay.size.y - clipped.end.y), DIM_COLOR)
	draw_rect(Rect2(0, clipped.position.y, clipped.position.x, clipped.size.y), DIM_COLOR)
	draw_rect(Rect2(clipped.end.x, clipped.position.y, overlay.size.x - clipped.end.x, clipped.size.y), DIM_COLOR)
	draw_rect(clipped, Color("#F2A900"), false, 4.0, true)


func _draw_hand() -> void:
	var box := Rect2(Vector2.ZERO, _hand.size)
	if _hand_texture != null:
		_hand.draw_texture_rect(_hand_texture, box, false)
		return
	# Ersatz: gezeichnete Hand mit ausgestrecktem Zeigefinger.
	var skin := Color("#FFD9B0")
	var edge := Color("#A8693A")
	_hand.draw_rect(Rect2(14, 6, 16, 34), skin)
	_hand.draw_circle(Vector2(22, 8), 8.0, skin)
	_hand.draw_rect(Rect2(10, 34, 46, 32), skin)
	_hand.draw_circle(Vector2(33, 66), 22.0, skin)
	_hand.draw_arc(Vector2(22, 8), 8.0, PI, TAU, 12, edge, 2.5, true)
	_hand.draw_line(Vector2(14, 8), Vector2(14, 40), edge, 2.5, true)
	_hand.draw_line(Vector2(30, 8), Vector2(30, 40), edge, 2.5, true)
	for index in 3:
		var x := 36.0 + index * 6.0
		_hand.draw_line(Vector2(x, 44), Vector2(x, 58), edge, 2.0, true)
