class_name FullKeyboardUI
extends Control

signal text_changed(text: String)
signal submitted(text: String)

const MAX_LENGTH := 24
const SHIFT_DOUBLE_TAP_MS := 400
const LETTERS := "abcdefghijklmnopqrstuvwxyzäöüß"
const ALLOWED_CHARACTERS := "abcdefghijklmnopqrstuvwxyzäöüß .,?-'ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÜẞ"
const ROWS := [
	["q", "w", "e", "r", "t", "z", "u", "i", "o", "p", "ü"],
	["a", "s", "d", "f", "g", "h", "j", "k", "l", "ö", "ä"],
	["y", "x", "c", "v", "b", "n", "m", "ß", ",", ".", "?"]
]

enum ShiftMode { OFF, ONCE, LOCKED }

var _text := ""
var _buttons: Array[Button] = []
var _letter_buttons: Array[Button] = []
var _shift_button: Button
var _shift_mode := ShiftMode.OFF
var _last_shift_press_ms := -10000
var _layout := "de"
var _max_length := MAX_LENGTH
var _key_size := 52
var _row_sep := 6
var _layout_sep := 6
var _shift_size := Vector2(86, 52)
var _space_size := Vector2(210, 52)
var _key_font_size := 20


func _ready() -> void:
	theme = FillTheme.get_theme()
	_build()


func configure(layout_name: String, max_length: int = MAX_LENGTH, key_size: int = 0) -> void:
	_layout = "en" if layout_name.to_lower().begins_with("en") else "de"
	_max_length = clampi(max_length, 1, 120)
	_key_size = key_size if key_size > 0 else 52
	_row_sep = 3 if _key_size <= 44 else 4
	_layout_sep = 4 if _key_size <= 44 else 6
	_shift_size = Vector2(roundi(_key_size * 1.65), _key_size)
	_space_size = Vector2(roundi(_key_size * 4.0), _key_size)
	_key_font_size = clampi(roundi(_key_size * 0.38), 15, 22)


func preferred_width() -> int:
	var widest := 0
	for row in _rows():
		var width: int = len(row) * _key_size + (len(row) - 1) * _row_sep
		widest = maxi(widest, width)
	var bottom_width: int = _shift_size.x * 2 + _space_size.x + 2 * (_row_sep + 2)
	return maxi(widest, bottom_width)


func _rows() -> Array:
	if _layout == "en":
		return [
			["q", "w", "e", "r", "t", "y", "u", "i", "o", "p"],
			["a", "s", "d", "f", "g", "h", "j", "k", "l"],
			["z", "x", "c", "v", "b", "n", "m", "'", ",", ".", "?"]
		]
	return ROWS


func _build() -> void:
	var key_size := Vector2(_key_size, _key_size)
	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", _layout_sep)
	add_child(layout)
	for row in _rows():
		var row_box := HBoxContainer.new()
		row_box.alignment = BoxContainer.ALIGNMENT_CENTER
		row_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row_box.add_theme_constant_override("separation", _row_sep)
		layout.add_child(row_box)
		for character in row:
			var character_text := str(character)
			var key := _make_key(character_text, key_size)
			if _is_letter(character_text):
				key.set_meta("lower", character_text)
				key.set_meta("upper", _upper_character(character_text))
				key.pressed.connect(_on_letter_key_pressed.bind(key))
				_letter_buttons.append(key)
			else:
				key.pressed.connect(_append_character.bind(character_text))
			row_box.add_child(key)
	var bottom := HBoxContainer.new()
	bottom.alignment = BoxContainer.ALIGNMENT_CENTER
	bottom.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_theme_constant_override("separation", _row_sep + 2)
	layout.add_child(bottom)
	var shift := _make_key("⇧", _shift_size)
	shift.tooltip_text = "Einmal groß, zweimal feststellen"
	shift.add_theme_font_size_override("font_size", clampi(roundi(_key_size * 0.5), 16, 26))
	FillTheme.apply_button_skin(shift, Color("#E4E9EC"), FillTheme.INK, 16)
	_set_key_margins(shift)
	shift.pressed.connect(_on_shift_pressed)
	bottom.add_child(shift)
	_shift_button = shift
	var space := _make_key("Leertaste", _space_size)
	space.pressed.connect(_append_character.bind(" "))
	bottom.add_child(space)
	var backspace := _make_key("←", _shift_size)
	FillTheme.apply_button_skin(backspace, Color("#E4E9EC"), FillTheme.INK, 16)
	_set_key_margins(backspace)
	backspace.pressed.connect(_backspace)
	bottom.add_child(backspace)
	_update_letter_case()


func _set_key_margins(button: Button) -> void:
	var vertical := 2 if _key_size <= 38 else 4
	var horizontal := 4 if _key_size <= 38 else 8
	for state in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style == null:
			continue
		style.content_margin_left = horizontal
		style.content_margin_right = horizontal
		style.content_margin_top = vertical
		style.content_margin_bottom = vertical


func _make_key(label: String, minimum_size: Vector2) -> Button:
	var key := Button.new()
	key.text = label
	key.custom_minimum_size = minimum_size
	key.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	key.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	key.focus_mode = Control.FOCUS_ALL
	key.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	key.add_theme_font_override("font", FillTheme.bold_font())
	key.add_theme_font_size_override("font_size", _key_font_size)
	FillTheme.apply_button_skin(key, FillTheme.WHITE, FillTheme.INK, 14)
	_set_key_margins(key)
	for state in ["normal", "hover", "pressed"]:
		var style := key.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = Color("#D3DDE2")
			style.border_width_left = 2
			style.border_width_right = 2
			style.border_width_top = 2
			style.border_width_bottom = 2
	_buttons.append(key)
	return key


func _is_letter(character: String) -> bool:
	return character.length() == 1 and LETTERS.contains(character)


func _upper_character(character: String) -> String:
	if character == "ß":
		return "ẞ"
	return character.to_upper()


func _on_letter_key_pressed(button: Button) -> void:
	if _text.length() >= _max_length:
		return
	var uppercase := _shift_mode != ShiftMode.OFF
	var meta_key := "upper" if uppercase else "lower"
	if not button.has_meta(meta_key):
		return
	var character := str(button.get_meta(meta_key))
	if character.is_empty():
		return
	_append_character(character)
	if _shift_mode == ShiftMode.ONCE:
		_shift_mode = ShiftMode.OFF
		_update_letter_case()


func _on_shift_pressed() -> void:
	var now := Time.get_ticks_msec()
	if _shift_mode == ShiftMode.LOCKED:
		_shift_mode = ShiftMode.OFF
	elif _shift_mode == ShiftMode.ONCE and now - _last_shift_press_ms <= SHIFT_DOUBLE_TAP_MS:
		_shift_mode = ShiftMode.LOCKED
	else:
		_shift_mode = ShiftMode.ONCE
	_last_shift_press_ms = now
	SFXManager.play_click()
	_update_letter_case()


func _update_letter_case() -> void:
	var uppercase := _shift_mode != ShiftMode.OFF
	for button in _letter_buttons:
		var lower := str(button.get_meta("lower", ""))
		var upper := str(button.get_meta("upper", lower))
		button.text = upper if uppercase else lower
	if _shift_button == null:
		return
	var active := _shift_mode != ShiftMode.OFF
	var background := FillTheme.YELLOW if active else Color("#E4E9EC")
	FillTheme.apply_button_skin(_shift_button, background, FillTheme.INK, 16)
	_set_key_margins(_shift_button)
	_shift_button.add_theme_font_size_override("font_size", clampi(roundi(_key_size * 0.5), 16, 26))
	_shift_button.text = "⇧"
	if _shift_mode == ShiftMode.LOCKED:
		_shift_button.tooltip_text = "Festgestellt: nochmal tippen zum Ausschalten"
	else:
		_shift_button.tooltip_text = "Einmal groß, zweimal feststellen"


func _unhandled_key_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_BACKSPACE:
		_backspace()
		get_viewport().set_input_as_handled()
		return
	if key.keycode == KEY_ENTER or key.keycode == KEY_KP_ENTER:
		_submit()
		get_viewport().set_input_as_handled()
		return
	if key.unicode <= 0:
		return
	var character := char(key.unicode)
	if character.length() == 1 and ALLOWED_CHARACTERS.contains(character):
		_append_character(character)
		get_viewport().set_input_as_handled()


func clear() -> void:
	_text = ""
	_shift_mode = ShiftMode.OFF
	_last_shift_press_ms = -10000
	_update_letter_case()
	text_changed.emit(_text)


func get_text() -> String:
	return _text


func set_enabled_state(enabled: bool) -> void:
	for button in _buttons:
		button.disabled = not enabled


func _append_character(character: String) -> void:
	if _text.length() >= _max_length:
		return
	SFXManager.play_click()
	_text += character
	text_changed.emit(_text)


func _backspace() -> void:
	if _text.is_empty():
		return
	SFXManager.play_click()
	_text = _text.substr(0, _text.length() - 1)
	text_changed.emit(_text)


func submit() -> void:
	_submit()


func _submit() -> void:
	if _text.strip_edges().is_empty():
		SFXManager.play_error()
		return
	SFXManager.play_pop()
	submitted.emit(_text)
