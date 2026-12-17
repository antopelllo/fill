class_name NumpadUI
extends Control

signal text_changed(text: String)
signal submitted(text: String)

const MAX_LENGTH := 6
const ROWS := [
	["1", "2", "3", "4", "5"],
	["6", "7", "8", "9", "0", "⌫"]
]

var _text := ""
var _buttons: Array[Button] = []
var _scale_factor := 1.0
var _built := false


func _ready() -> void:
	theme = FillTheme.get_theme()
	custom_minimum_size = Vector2(0, 132)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_build()


func apply_fit(max_height: float) -> void:
	# Tippziele nicht unter 56 px verkleinern (Vorgabe in ARCHITECTURE.md).
	var factor := clampf(max_height / 230.0, 0.97, 1.0)
	if absf(factor - _scale_factor) < 0.01:
		return
	_scale_factor = factor
	if _built:
		_build()


func submit() -> void:
	_submit()


func _build() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()
	_buttons.clear()
	_built = true
	var key_height := roundf(58.0 * _scale_factor)
	var font_size := int(roundf(27.0 * _scale_factor))
	var row_gap := 4 if _scale_factor < 0.99 else 8
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.add_theme_constant_override("separation", row_gap)
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layout)
	for row_values in ROWS:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layout.add_child(row)
		for label in row_values:
			var key := Button.new()
			key.text = label
			key.custom_minimum_size = Vector2(0, key_height)
			key.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			key.focus_mode = Control.FOCUS_ALL
			key.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			key.add_theme_font_override("font", FillTheme.bold_font())
			key.add_theme_font_size_override("font_size", font_size)
			if label == "⌫":
				FillTheme.apply_button_skin(key, Color("#DDE8EB"), FillTheme.TEAL_DEEP, 14)
				FillTheme.style_button_text(key, int(roundf(24.0 * _scale_factor)), FillTheme.TEAL_DEEP)
				key.pressed.connect(_backspace)
			else:
				FillTheme.apply_button_skin(key, FillTheme.TEAL_STRONG, FillTheme.WHITE, 14)
				FillTheme.style_button_text(key, font_size, FillTheme.WHITE)
				key.pressed.connect(_append_digit.bind(label))
			_compact_style(key)
			row.add_child(key)
			_buttons.append(key)
	custom_minimum_size = Vector2(0, key_height * float(ROWS.size()) + float(row_gap) * float(ROWS.size() - 1))


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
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


func clear() -> void:
	_text = ""
	text_changed.emit(_text)


func get_text() -> String:
	return _text


func set_enabled_state(enabled: bool) -> void:
	for button in _buttons:
		button.disabled = not enabled


func _append_digit(digit: String) -> void:
	if _text.length() >= MAX_LENGTH:
		return
	SFXManager.play_click()
	_text += digit
	text_changed.emit(_text)


func _backspace() -> void:
	if _text.is_empty():
		return
	SFXManager.play_click()
	_text = _text.substr(0, _text.length() - 1)
	text_changed.emit(_text)


func _submit() -> void:
	if _text.is_empty():
		SFXManager.play_error()
		return
	SFXManager.play_pop()
	submitted.emit(_text)


func _compact_style(button: Button) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.content_margin_left = 6
			style.content_margin_right = 6
			style.content_margin_top = 4
			style.content_margin_bottom = 4
