class_name AdultMathReset
extends Control

signal verified
signal cancelled

const CORRECT_ANSWER := 68
const KEY_LABELS := ["1", "2", "3", "4", "5", "6", "7", "8", "9", "←", "0", "✓"]

var _input := ""
var _buttons: Array[Button] = []

@onready var answer_panel: PanelContainer = $Center/Card/VBox/AnswerPanel
@onready var answer_label: Label = $Center/Card/VBox/AnswerPanel/AnswerLabel
@onready var keypad: VBoxContainer = $Center/Card/VBox/Keypad
@onready var error_label: Label = $Center/Card/VBox/ErrorLabel
@onready var cancel_button: Button = $Center/Card/VBox/Footer/CancelButton


func _ready() -> void:
	theme = FillTheme.get_theme()
	FillTheme.style_label(error_label, 16, FillTheme.ERROR, false)
	answer_panel.add_theme_stylebox_override("panel", FillTheme.rounded_style(Color("#E6F8F8"), 20, 24, 8))
	FillTheme.apply_button_skin(cancel_button, Color("#E4E9EC"), FillTheme.INK, 22)
	cancel_button.pressed.connect(_on_cancel_pressed)
	_build_keypad()
	_update_answer()


func _build_keypad() -> void:
	var grid_wrap := CenterContainer.new()
	keypad.add_child(grid_wrap)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid_wrap.add_child(grid)
	for label in KEY_LABELS:
		var button := Button.new()
		button.custom_minimum_size = Vector2(82, 54)
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.add_theme_font_override("font", FillTheme.bold_font())
		button.add_theme_font_size_override("font_size", 24)
		if label == "✓":
			button.text = label
			FillTheme.apply_button_skin(button, FillTheme.SUCCESS, FillTheme.WHITE, 16)
			button.pressed.connect(_submit)
		elif label == "←":
			button.text = label
			button.add_theme_font_size_override("font_size", 26)
			FillTheme.apply_button_skin(button, Color("#E4E9EC"), FillTheme.INK, 16)
			button.pressed.connect(_backspace)
		else:
			button.text = label
			FillTheme.apply_button_skin(button, FillTheme.WHITE, FillTheme.INK, 16)
			_add_border(button, Color("#D3DDE2"), 2)
			button.pressed.connect(_append_digit.bind(label))
		grid.add_child(button)
		_buttons.append(button)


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
	if _input.length() >= 3:
		return
	SFXManager.play_click()
	_input += digit
	error_label.text = ""
	_update_answer()


func _backspace() -> void:
	if _input.is_empty():
		return
	SFXManager.play_click()
	_input = _input.substr(0, _input.length() - 1)
	_update_answer()


func _submit() -> void:
	if _input.is_empty():
		error_label.text = "Bitte gib eine Zahl ein."
		return
	if int(_input) == CORRECT_ANSWER:
		SFXManager.play_success()
		error_label.add_theme_color_override("font_color", FillTheme.SUCCESS)
		error_label.text = "Richtig! Du darfst eine neue PIN festlegen."
		for button in _buttons:
			button.disabled = true
		await get_tree().create_timer(0.4).timeout
		verified.emit()
		return
	SFXManager.play_error()
	error_label.add_theme_color_override("font_color", FillTheme.ERROR)
	error_label.text = "Das war leider nicht richtig. Versuch es noch einmal."
	_input = ""
	_update_answer()
	_shake_answer()


func _update_answer() -> void:
	if _input.is_empty():
		answer_label.text = "?"
		answer_label.add_theme_color_override("font_color", FillTheme.MUTED)
	else:
		answer_label.text = _input
		answer_label.add_theme_color_override("font_color", FillTheme.TEAL_DEEP)


func _shake_answer() -> void:
	answer_panel.pivot_offset = answer_panel.size * 0.5
	var tween := create_tween()
	tween.tween_property(answer_panel, "rotation_degrees", 1.8, 0.05)
	tween.tween_property(answer_panel, "rotation_degrees", -1.8, 0.08)
	tween.tween_property(answer_panel, "rotation_degrees", 0.0, 0.06)


func _on_cancel_pressed() -> void:
	SFXManager.play_click()
	cancelled.emit()


func _add_border(button: Button, color: Color, width: int) -> void:
	for state in ["normal", "hover", "pressed"]:
		var style := button.get_theme_stylebox(state) as StyleBoxFlat
		if style != null:
			style.border_color = color
			style.border_width_left = width
			style.border_width_right = width
			style.border_width_top = width
			style.border_width_bottom = width
