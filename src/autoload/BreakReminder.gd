extends Node

## Sanfte Pausen-Erinnerung: zählt die fokussierte Nutzungszeit und zeigt nach
## der im Elternbereich gewählten Zeit einen nicht-blockierenden Hinweis.

var _active_seconds := 0.0
var _banner: Control
var _banner_timer: Timer


func _ready() -> void:
	set_process(true)


func _process(delta: float) -> void:
	var minutes := SaveManager.get_break_reminder_minutes()
	if minutes <= 0:
		_active_seconds = 0.0
		return
	if DisplayServer.get_name() == "headless" or not DisplayServer.window_is_focused():
		return
	_active_seconds += delta
	if _active_seconds >= float(minutes) * 60.0:
		_active_seconds = 0.0
		_show_reminder()


func reset_timer() -> void:
	_active_seconds = 0.0


func _show_reminder() -> void:
	if is_instance_valid(_banner):
		return
	SFXManager.play_pop()
	var layer := CanvasLayer.new()
	layer.layer = 40
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	center.offset_top = 18
	center.offset_bottom = 150
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)

	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", FillTheme.rounded_style(FillTheme.TEAL_DEEP, 22, 22, 14))
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	center.add_child(card)

	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	card.add_child(box)

	var text_box := VBoxContainer.new()
	text_box.add_theme_constant_override("separation", 2)
	text_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	box.add_child(text_box)

	var title := Label.new()
	title.text = "Zeit für eine Pause"
	FillTheme.style_title(title, 22, FillTheme.YELLOW)
	text_box.add_child(title)

	var hint := Label.new()
	hint.text = "Trink etwas, schau in die Ferne und streck dich kurz."
	FillTheme.style_label(hint, 16, FillTheme.WHITE, false)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_box.add_child(hint)

	var close := Button.new()
	close.text = "Weiter"
	close.custom_minimum_size = Vector2(130, 52)
	close.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	close.focus_mode = Control.FOCUS_ALL
	close.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	FillTheme.apply_button_skin(close, FillTheme.YELLOW, FillTheme.INK, 20)
	FillTheme.style_button_text(close, 18, FillTheme.INK)
	box.add_child(close)

	_banner = root
	_banner_timer = Timer.new()
	_banner_timer.one_shot = true
	_banner_timer.wait_time = 20.0
	_banner_timer.timeout.connect(_hide_reminder)
	add_child(_banner_timer)
	_banner_timer.start()
	close.pressed.connect(_hide_reminder)


func _hide_reminder() -> void:
	if is_instance_valid(_banner_timer):
		_banner_timer.queue_free()
	_banner_timer = null
	if is_instance_valid(_banner):
		var layer := _banner.get_parent()
		_banner.queue_free()
		if layer != null:
			layer.queue_free()
	_banner = null
