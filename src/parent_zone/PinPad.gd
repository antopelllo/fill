class_name PinPad
extends Control

signal pin_submitted(pin: String)
signal incomplete

const MAX_DIGITS := 4
const KEY_LABELS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "←", "0", "✓"]

var _pin := ""
var _dots: Array[Panel] = []
var _buttons: Array[Button] = []
var _empty_dot_style: StyleBoxFlat
var _filled_dot_style: StyleBoxFlat


func _ready() -> void:
	theme = FillTheme.get_theme()
	_empty_dot_style = FillTheme.rounded_style(Color(1, 1, 1, 0), 11, 0, 0)
	_empty_dot_style.border_color = FillTheme.TEAL
	_empty_dot_style.border_width_left = 2
	_empty_dot_style.border_width_right = 2
	_empty_dot_style.border_width_top = 2
	_empty_dot_style.border_width_bottom = 2
	_filled_dot_style = FillTheme.rounded_style(FillTheme.TEAL_DEEP, 11, 0, 0)
	_build()


func _build() -> void:
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", 14)
	add_child(layout)

	var dots_wrap := CenterContainer.new()
	layout.add_child(dots_wrap)
	var dots_row := HBoxContainer.new()
	dots_row.add_theme_constant_override("separation", 18)
	dots_wrap.add_child(dots_row)
	for index in MAX_DIGITS:
		var dot := Panel.new()
		dot.custom_minimum_size = Vector2(22, 22)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		dots_row.add_child(dot)
		_dots.append(dot)

	var grid_wrap := CenterContainer.new()
	layout.add_child(grid_wrap)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid_wrap.add_child(grid)

	for label in KEY_LABELS:
		var button := Button.new()
		button.custom_minimum_size = Vector2(86, 62)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_override("font", FillTheme.bold_font())
		button.add_theme_font_size_override("font_size", 26)
		if label == "✓":
			button.text = label
			FillTheme.apply_button_skin(button, FillTheme.SUCCESS, FillTheme.WHITE, 18)
			button.pressed.connect(_submit)
		elif label == "←":
			button.text = label
			button.add_theme_font_size_override("font_size", 28)
			FillTheme.apply_button_skin(button, Color("#E4E9EC"), FillTheme.INK, 18)
			button.pressed.connect(_backspace)
		else:
			button.text = label
			FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 18)
			_add_border(button, Color("#D3DDE2"), 2)
			button.pressed.connect(_append_digit.bind(label))
		grid.add_child(button)
		_buttons.append(button)
	_update_dots()


func clear() -> void:
	_pin = ""
	_update_dots()


func get_pin() -> String:
	return _pin


func set_pad_enabled(enabled: bool) -> void:
	for button in _buttons:
		button.disabled = not enabled


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var digit := -1
	if key.keycode >= KEY_0 and key.keycode <= KEY_9:
		digit = key.keycode - KEY_0
	elif key.keycode >= KEY_KP_0 and key.keycode <= KEY_KP_9:
		digit = key.keycode - KEY_KP_0
	if digit >= 0:
		_append_digit(str(digit))
		get_viewport().set_input_as_handled()
	elif key.keycode == KEY_BACKSPACE:
		_backspace()
		get_viewport().set_input_as_handled()
	elif key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		_submit()
		get_viewport().set_input_as_handled()


func _append_digit(digit: String) -> void:
	if _pin.length() >= MAX_DIGITS:
		return
	SFXManager.play_click()
	_pin += digit
	_update_dots()


func _backspace() -> void:
	if _pin.is_empty():
		return
	SFXManager.play_click()
	_pin = _pin.substr(0, _pin.length() - 1)
	_update_dots()


func _submit() -> void:
	if _pin.length() < MAX_DIGITS:
		SFXManager.play_error()
		incomplete.emit()
		return
	SFXManager.play_pop()
	pin_submitted.emit(_pin)


func _update_dots() -> void:
	for index in _dots.size():
		var style := _filled_dot_style if index < _pin.length() else _empty_dot_style
		_dots[index].add_theme_stylebox_override("panel", style)


func _add_border(button: Button, color: Color, width: int) -> void:
	for state in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = color
			style.border_width_left = width
			style.border_width_right = width
			style.border_width_top = width
			style.border_width_bottom = width
